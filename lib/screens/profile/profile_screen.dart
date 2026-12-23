import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../core/app_settings.dart';
import '../../core/profile_options.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import 'dietary_preferences_screen.dart';
import 'allergy_settings_screen.dart';
import 'privacy_security_screen.dart';
import 'help_support_screen.dart';
import 'about_bhansa_screen.dart';

/// TODO wording: team to confirm (all banner text below)
class _T {
  static const bannerTitle = 'Complete your profile'; // named in the plan
  static const bannerLevel =
      'Add your cooking level to get better recipe suggestions.';
  static const bannerDiet =
      'Add your dietary preferences to get better recipe suggestions.';
  static const bannerAllergy =
      'Add your allergies so we can flag recipes that may contain them.';
  static const bannerSeveral =
      'Finish your cooking profile to get better recipe suggestions.';
  static const loadFailed = 'Could not load your profile.';
  static const retry = 'Try again';
  static const saveFailed = 'Could not save. Please try again.';
}

enum _Item { level, diet, allergies }

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // The logged-in user comes from AuthService (Firebase Auth).
  final _authService = AuthService();

  bool _dark = false;
  bool _loaded = false; // true once the saved answers were read successfully
  bool _loadFailed = false;

  static const Color _impactBg = Color(0xFFEEE6DA);
  static const Color _impactDivider = Color(0xFFD9CDB8);
  static const Color _logoutRed = Color(0xFF9B4A3C);
  static const Color _logoutBg = Color(0xFFFEF7F4);
  static const Color _logoutBorder = Color(0xFFEBD3CC);

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Reads the saved answers (same data the onboarding screens write).
  Future<void> _load() async {
    setState(() => _loadFailed = false);
    try {
      await AppSettings.reloadProfile().timeout(const Duration(seconds: 10));
      if (!mounted) return;
      setState(() => _loaded = true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadFailed = true);
    }
  }

  /// Name to show. Falls back so the screen never shows a blank name.
  String _nameFor(User? user) {
    final name = user?.displayName?.trim() ?? '';
    if (name.isNotEmpty) return name;

    final email = user?.email ?? '';
    if (email.contains('@')) return email.split('@').first;

    return 'Bhansa user';
  }

  /// "Aarya Shrestha" -> "AS", "Aarya" -> "A".
  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  void _comingSoon(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label is coming soon')));
  }

  Future<void> _pickSkill() async {
    final messenger = ScaffoldMessenger.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) =>
          _SkillSheet(current: AppSettings.profile.value.cookingLevel),
    );
    if (picked == null) return;
    try {
      await ProfileService()
          .saveCookingLevel(picked)
          .timeout(const Duration(seconds: 10));
      await AppSettings.reloadProfile();
    } on ProfileException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text(_T.saveFailed)));
    }
  }

  Future<void> _openDietary() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DietaryPreferencesScreen()),
    );
  }

  Future<void> _openAllergies() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AllergySettingsScreen()),
    );
  }

  void _openItem(_Item item) {
    switch (item) {
      case _Item.level:
        _pickSkill();
      case _Item.diet:
        _openDietary();
      case _Item.allergies:
        _openAllergies();
    }
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Log out?',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: AppColors.forest,
          ),
        ),
        content: Text(
          'You will need to sign in again to see your saved recipes.',
          style: GoogleFonts.inter(color: AppColors.textBody),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: GoogleFonts.inter(color: AppColors.textBody)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Log out',
                style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700, color: _logoutRed)),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _authService.logout();
        AppSettings.reset(); // forget this user's answers in memory
        if (!mounted) return;
        // AuthGate listens to the login state and shows the Login screen.
        Navigator.of(context).popUntil((route) => route.isFirst);
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
                content: Text('Could not log out. Please try again.')),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitleRow(),
              const SizedBox(height: 22),
              _buildUserBlock(),
              const SizedBox(height: 22),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 18),
              _buildImpactCard(),
              const SizedBox(height: 26),
              ValueListenableBuilder<UserProfile>(
                valueListenable: AppSettings.profile,
                builder: (context, profile, _) => _buildCookingProfile(profile),
              ),
              const SizedBox(height: 26),
              const _SectionLabel('APP PREFERENCES'),
              _SettingsGroup(children: [
                _SettingsRow(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  value: 'On',
                  onTap: () => _comingSoon('Notifications'),
                ),
                _SettingsRow(
                  icon: Icons.dark_mode_outlined,
                  label: 'Appearance',
                  value: _dark ? 'Dark' : 'Light',
                  trailing: Switch(
                    value: _dark,
                    onChanged: (v) => setState(() => _dark = v),
                    thumbColor: const WidgetStatePropertyAll(Colors.white),
                    trackColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                          ? AppColors.forest
                          : const Color(0xFFC9D0CC),
                    ),
                    trackOutlineColor:
                    const WidgetStatePropertyAll(Colors.transparent),
                  ),
                ),
              ]),
              const SizedBox(height: 26),
              const _SectionLabel('SUPPORT & SECURITY'),
              _SettingsGroup(children: [
                _SettingsRow(
                  icon: Icons.lock_outline_rounded,
                  label: 'Privacy & security',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PrivacySecurityScreen()),
                  ),
                ),
                _SettingsRow(
                  icon: Icons.help_outline_rounded,
                  label: 'Help & support',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const HelpSupportScreen()),
                  ),
                ),
                _SettingsRow(
                  icon: Icons.info_outline_rounded,
                  label: 'About Bhansa',
                  value: 'Version 1.0',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AboutBhansaScreen()),
                  ),
                ),
              ]),
              const SizedBox(height: 26),
              _buildLogoutButton(),
              const SizedBox(height: 28),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  /// "Complete your profile" banner + the three cooking profile rows.
  Widget _buildCookingProfile(UserProfile profile) {
    // Only skipped items (not "None") count as missing.
    final missing = <_Item>[
      if (profile.cookingLevel == null) _Item.level,
      if (profile.dietaryPreferences == null) _Item.diet,
      if (profile.allergies == null) _Item.allergies,
    ];

    String bannerText() {
      if (missing.length > 1) return _T.bannerSeveral;
      switch (missing.first) {
        case _Item.level:
          return _T.bannerLevel;
        case _Item.diet:
          return _T.bannerDiet;
        case _Item.allergies:
          return _T.bannerAllergy;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_loadFailed)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _T.loadFailed,
                    style: GoogleFonts.inter(
                        fontSize: 13, color: AppColors.textBody),
                  ),
                ),
                TextButton(
                  onPressed: _load,
                  child: Text(
                    _T.retry,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (_loaded && missing.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: _CompleteBanner(
              title: _T.bannerTitle,
              text: bannerText(),
              onTap: () => _openItem(missing.first),
            ),
          ),
        const _SectionLabel('COOKING PROFILE'),
        _SettingsGroup(children: [
          _SettingsRow(
            icon: Icons.soup_kitchen_outlined,
            label: 'Cooking skill',
            value: AppSettings.cookingLevelSummary,
            onTap: _pickSkill,
          ),
          _SettingsRow(
            icon: Icons.eco_outlined,
            label: 'Dietary preferences',
            value: AppSettings.dietarySummary,
            onTap: _openDietary,
          ),
          _SettingsRow(
            icon: Icons.gpp_good_outlined,
            label: 'Allergies',
            value: AppSettings.allergySummary,
            onTap: _openAllergies,
          ),
        ]),
      ],
    );
  }

  Widget _buildTitleRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR BHANSA',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Profile',
                style: GoogleFonts.poppins(
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => _comingSoon('Settings'),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.settings_outlined,
                color: AppColors.textDark, size: 26),
          ),
        ),
      ],
    );
  }

  /// Shows the real name, email and initials of the logged-in user.
  Widget _buildUserBlock() {
    return StreamBuilder<User?>(
      stream: _authService.userChanges,
      initialData: _authService.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        final name = _nameFor(user);
        final email = user?.email ?? '';
        final initials = _initialsFor(name);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.forest,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initials,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                Positioned(
                  right: 2,
                  bottom: 14,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7FBF8E),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.cream, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textBody,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildImpactCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: _impactBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.eco_outlined, color: AppColors.forest, size: 26),
              Expanded(
                child: Row(
                  children: [
                    const Expanded(
                      child: _Stat(value: '12', label: 'meals rescued'),
                    ),
                    Container(width: 1, height: 46, color: _impactDivider),
                    const Expanded(
                      child: _Stat(value: '3.8 kg', label: 'food waste saved'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Your kitchen impact this month',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textBody,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: _confirmLogout,
      child: Container(
        width: double.infinity,
        height: 58,
        decoration: BoxDecoration(
          color: _logoutBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _logoutBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, color: _logoutRed, size: 24),
            const SizedBox(width: 12),
            Text(
              'Log out',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _logoutRed,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.soup_kitchen_outlined,
              color: AppColors.forest, size: 28),
          const SizedBox(width: 12),
          Text(
            'Made for kitchens that care.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textBody,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small building blocks
// ---------------------------------------------------------------------------

class _CompleteBanner extends StatelessWidget {
  final String title;
  final String text;
  final VoidCallback onTap;

  const _CompleteBanner({
    required this.title,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        decoration: BoxDecoration(
          color: AppColors.orangeTint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      height: 1.4,
                      color: AppColors.textBody,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.primaryDark, size: 26),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.forest,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.textBody,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.2,
          color: AppColors.textBody,
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsRow({
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.trailing,
  });

  static const Color _iconBg = Color(0xFFE9F0ED);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.forest, size: 24),
            ),
            const SizedBox(width: 16),
            // The label takes all free space, which pushes the value and the
            // arrow to the right edge on every row.
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ),
            if (value != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Text(
                  value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.textBody,
                  ),
                ),
              ),
            const SizedBox(width: 10),
            // Rows with a custom trailing (the switch) keep their own width.
            // Normal rows get a fixed slot so all arrows line up.
            if (trailing != null)
              trailing!
            else
              const SizedBox(
                width: 26,
                child: Icon(Icons.chevron_right_rounded,
                    color: AppColors.textDark, size: 26),
              ),
          ],
        ),
      ),
    );
  }
}

/// Cooking level picker. [current] null = not set (nothing highlighted).
class _SkillSheet extends StatelessWidget {
  final String? current;
  const _SkillSheet({required this.current});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Cooking skill',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.forest,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "We'll use this to show recipes that suit you. You can change it anytime.",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textBody,
              ),
            ),
            const SizedBox(height: 14),
            for (final o in kCookingLevels)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.pop(context, o.id),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: o.id == current
                            ? AppColors.forest
                            : AppColors.border,
                        width: o.id == current ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                o.id,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                o.description,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AppColors.textBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (o.id == current)
                          const Icon(Icons.check_circle_rounded,
                              color: AppColors.forest),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}