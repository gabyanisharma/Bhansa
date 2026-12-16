require('dotenv').config();
const crypto = require('crypto');
const express = require('express');
const { rateLimit } = require('express-rate-limit');
const { initializeApp, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');

// ---------- Config check ----------
const { BREVO_API_KEY, SENDER_EMAIL, OTP_SECRET } = process.env;
if (!BREVO_API_KEY || !SENDER_EMAIL || !OTP_SECRET) {
  console.error('Missing BREVO_API_KEY, SENDER_EMAIL or OTP_SECRET');
  process.exit(1);
}

// ---------- Firebase Admin ----------
// Hosted: key comes from the FIREBASE_SERVICE_ACCOUNT environment variable.
// Local: falls back to the serviceAccountKey.json file.
const serviceAccount = process.env.FIREBASE_SERVICE_ACCOUNT
  ? JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT)
  : require('./serviceAccountKey.json');
initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

// ---------- Email (Brevo HTTPS API) ----------
async function sendEmail(to, subject, text) {
  const res = await fetch('https://api.brevo.com/v3/smtp/email', {
    method: 'POST',
    headers: {
      'api-key': BREVO_API_KEY,
      'content-type': 'application/json',
      accept: 'application/json',
    },
    body: JSON.stringify({
      sender: { name: 'Bhansa', email: SENDER_EMAIL },
      to: [{ email: to }],
      subject,
      textContent: text,
    }),
  });
  if (!res.ok) {
    const detail = await res.text();
    throw new Error(`Brevo ${res.status}: ${detail}`);
  }
}

// ---------- Settings ----------
const OTP_EXPIRY_MS = 10 * 60 * 1000;     // code valid for 10 minutes
const RESEND_COOLDOWN_MS = 60 * 1000;     // 1 minute between codes
const EMAIL_REGEX = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

// Same reply whether or not the email has an account,
// so nobody can find out which emails are registered.
const GENERIC_OK = {
  message: 'If an account exists for this email, a code has been sent.',
};

// Hash the OTP with a server secret. The plain code is never stored.
function hashOtp(uid, otp) {
  return crypto.createHmac('sha256', OTP_SECRET).update(`${uid}:${otp}`).digest('hex');
}

// ---------- Server ----------
const app = express();
app.set('trust proxy', 1);
app.use(express.json());

// Max 5 requests per IP every 15 minutes
const sendOtpLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 5,
  standardHeaders: true,
  legacyHeaders: false,
  message: { message: 'Too many attempts. Please wait a moment and try again.' },
});

app.post('/send-otp', sendOtpLimiter, async (req, res) => {
  const email = String(req.body?.email ?? '').trim().toLowerCase();
  if (!EMAIL_REGEX.test(email)) {
    return res.status(400).json({ message: 'Enter a valid email address.' });
  }

  try {
    // 1. Find the user. No account => same generic reply, no email sent.
    let user;
    try {
      user = await getAuth().getUserByEmail(email);
    } catch (e) {
      if (e.code === 'auth/user-not-found') return res.json(GENERIC_OK);
      throw e;
    }

    // 2. Resend cooldown
    const ref = db.collection('passwordResets').doc(user.uid);
    const snap = await ref.get();
    if (snap.exists) {
      const lastSent = snap.data().lastSentAt?.toMillis() ?? 0;
      if (Date.now() - lastSent < RESEND_COOLDOWN_MS) return res.json(GENERIC_OK);
    }

    // 3. Create and store the OTP (hashed). Replaces any earlier code.
    const otp = String(crypto.randomInt(100000, 1000000)); // 6 digits
    const now = Date.now();
    await ref.set({
      email,
      otpHash: hashOtp(user.uid, otp),
      expiresAt: Timestamp.fromMillis(now + OTP_EXPIRY_MS),
      lastSentAt: Timestamp.fromMillis(now),
      attempts: 0,
      verified: false,
    });

    // 4. Email the code
    try {
      await sendEmail(
        email,
        'Your Bhansa password reset code',
        `Your Bhansa password reset code is: ${otp}\n\n` +
          `It expires in 10 minutes. If you didn't ask to reset your password, ` +
          `you can ignore this email.`
      );
    } catch (mailError) {
      console.error('Email failed:', mailError.message);
      await ref.delete(); // don't keep a code the user never received
      return res.status(500).json({ message: 'Could not send the code. Please try again.' });
    }

    return res.json(GENERIC_OK);
  } catch (e) {
    console.error('send-otp error:', e);
    return res.status(500).json({ message: 'Something went wrong. Please try again.' });
  }
});

// Max 10 code checks per IP every 15 minutes
const verifyOtpLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 10,
  standardHeaders: true,
  legacyHeaders: false,
  message: { message: 'Too many attempts. Please wait a moment and try again.' },
});

const MAX_ATTEMPTS = 5;
const RESET_TOKEN_EXPIRY_MS = 10 * 60 * 1000; // token valid 10 minutes after verification
const INVALID_CODE = { message: 'Invalid or expired code.' };

// Compare two hashes without leaking timing information.
function safeEqual(a, b) {
  const bufA = Buffer.from(a);
  const bufB = Buffer.from(b);
  return bufA.length === bufB.length && crypto.timingSafeEqual(bufA, bufB);
}

app.post('/verify-otp', verifyOtpLimiter, async (req, res) => {
  const email = String(req.body?.email ?? '').trim().toLowerCase();
  const otp = String(req.body?.otp ?? '').trim();

  if (!EMAIL_REGEX.test(email) || !/^\d{6}$/.test(otp)) {
    return res.status(400).json(INVALID_CODE);
  }

  try {
    // 1. Find the user. Unknown email => same generic error.
    let user;
    try {
      user = await getAuth().getUserByEmail(email);
    } catch (e) {
      if (e.code === 'auth/user-not-found') return res.status(400).json(INVALID_CODE);
      throw e;
    }

    // 2. Load the stored code
    const ref = db.collection('passwordResets').doc(user.uid);
    const snap = await ref.get();
    if (!snap.exists) return res.status(400).json(INVALID_CODE);
    const data = snap.data();

    // 3. Expired, already used, or too many wrong attempts
    if (data.verified === true) return res.status(400).json(INVALID_CODE);
    if (data.expiresAt.toMillis() < Date.now()) {
      await ref.delete();
      return res.status(400).json(INVALID_CODE);
    }
    if (data.attempts >= MAX_ATTEMPTS) {
      await ref.delete(); // locked: user must request a new code
      return res.status(429).json({
        message: 'Too many wrong attempts. Please request a new code.',
      });
    }

    // 4. Check the code
    if (!safeEqual(hashOtp(user.uid, otp), data.otpHash)) {
      await ref.update({ attempts: data.attempts + 1 });
      return res.status(400).json(INVALID_CODE);
    }

    // 5. Correct: mark verified and issue a one-time reset token
    const resetToken = crypto.randomBytes(32).toString('hex');
    await ref.update({
      verified: true,
      resetTokenHash: crypto.createHash('sha256').update(resetToken).digest('hex'),
      resetTokenExpiresAt: Timestamp.fromMillis(Date.now() + RESET_TOKEN_EXPIRY_MS),
    });

    return res.json({ message: 'Code verified.', resetToken });
  } catch (e) {
    console.error('verify-otp error:', e);
    return res.status(500).json({ message: 'Something went wrong. Please try again.' });
  }
});

// Max 10 password resets per IP every 15 minutes
const resetPasswordLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 10,
  standardHeaders: true,
  legacyHeaders: false,
  message: { message: 'Too many attempts. Please wait a moment and try again.' },
});

const INVALID_SESSION = {
  message: 'This reset session is invalid or has expired. Please start again.',
};

app.post('/reset-password', resetPasswordLimiter, async (req, res) => {
  const email = String(req.body?.email ?? '').trim().toLowerCase();
  const resetToken = String(req.body?.resetToken ?? '');
  const newPassword = String(req.body?.newPassword ?? '');

  if (!EMAIL_REGEX.test(email) || resetToken.length === 0) {
    return res.status(400).json(INVALID_SESSION);
  }
  if (newPassword.length < 8) {
    return res.status(400).json({ message: 'Password must be at least 8 characters.' });
  }

  try {
    // 1. Find the user
    let user;
    try {
      user = await getAuth().getUserByEmail(email);
    } catch (e) {
      if (e.code === 'auth/user-not-found') return res.status(400).json(INVALID_SESSION);
      throw e;
    }

    // 2. Load the record and check it was verified
    const ref = db.collection('passwordResets').doc(user.uid);
    const snap = await ref.get();
    if (!snap.exists) return res.status(400).json(INVALID_SESSION);
    const data = snap.data();

    if (data.verified !== true || !data.resetTokenHash || !data.resetTokenExpiresAt) {
      return res.status(400).json(INVALID_SESSION);
    }
    if (data.resetTokenExpiresAt.toMillis() < Date.now()) {
      await ref.delete();
      return res.status(400).json(INVALID_SESSION);
    }

    // 3. Check the token
    const tokenHash = crypto.createHash('sha256').update(resetToken).digest('hex');
    if (!safeEqual(tokenHash, data.resetTokenHash)) {
      return res.status(400).json(INVALID_SESSION);
    }

    // 4. Change the password, end old sessions, and use up the token
    await getAuth().updateUser(user.uid, { password: newPassword });
    await getAuth().revokeRefreshTokens(user.uid);
    await ref.delete();

    return res.json({ message: 'Password updated. You can now sign in.' });
  } catch (e) {
    console.error('reset-password error:', e);
    return res.status(500).json({ message: 'Something went wrong. Please try again.' });
  }
});

const port = process.env.PORT || 3000;
app.listen(port, () => console.log(`Bhansa backend running on port ${port}`));