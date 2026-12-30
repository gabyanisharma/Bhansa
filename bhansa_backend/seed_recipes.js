require('dotenv').config();
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

const recipes = require('./recipes.json');

// Same key loading as index.js
const serviceAccount = process.env.FIREBASE_SERVICE_ACCOUNT
  ? JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT)
  : require('./serviceAccountKey.json');
initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

const hasText = (v) => typeof v === 'string' && v.trim().length > 0;

// A recipe needs a name, ingredients with quantities, and steps.
function findProblems(r) {
  const problems = [];
  if (!hasText(r.title)) problems.push('missing title');

  if (!Array.isArray(r.ingredients) || r.ingredients.length === 0) {
    problems.push('no ingredients');
  } else {
    for (const name of r.ingredients) {
      if (!hasText(r.amounts?.[name])) problems.push(`no quantity for "${name}"`);
    }
  }

  if (!Array.isArray(r.steps) || r.steps.length === 0 || !r.steps.every(hasText)) {
    problems.push('missing or blank steps');
  }
  return problems;
}

// "Creamy Masoor Dal" -> "creamy-masoor-dal"
// A fixed ID means running this again updates recipes instead of duplicating them.
const toId = (title) =>
  title.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');

async function seed() {
  const batch = db.batch();
  let count = 0;

  for (const recipe of recipes) {
    const problems = findProblems(recipe);
    if (problems.length > 0) {
      console.warn(`Skipped "${recipe.title}": ${problems.join(', ')}`);
      continue;
    }
    batch.set(db.collection('recipes').doc(toId(recipe.title)), {
      ...recipe,
      updatedAt: FieldValue.serverTimestamp(),
    });
    count++;
  }

  await batch.commit();
  console.log(`Uploaded ${count} of ${recipes.length} recipes.`);
}

seed().catch((e) => {
  console.error('Seeding failed:', e.message);
  process.exit(1);
});