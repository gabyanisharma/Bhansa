import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../core/app_settings.dart';
import '../../services/auth_service.dart';
import 'dietary_preferences_screen.dart';
import 'allergy_settings_screen.dart';
import 'privacy_security_screen.dart';
import 'help_support_screen.dart';
import 'about_bhansa_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // The logged-in user comes from AuthService (Firebase Auth).
  final _authService = AuthService();

  String get _skill => AppSettings.cookingLevel.value;
  bool _dark = false;

  static const Color _impactBg = Color(0xFFEEE6DA);
  static const Color _impactDivider = Color(0xFFD9CDB8);
  static const Color _logoutRed = Color(0xFF9B4A3C);
  static const Color _logoutBg = Color(0xFFFEF7F4);
  static const Color _logoutBorder = Color(0xFFEBD3CC);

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
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SkillSheet(current: _skill),
    );
    if (picked != null) {
      setState(() => AppSettings.cookingLevel.value = picked);
    }
  }

  Future<void> _openDietary() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DietaryPreferencesScreen()),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openAllergies() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AllergySettingsScreen()),
    );
    if (mounted) setState(() {});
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
              const _SectionLabel('COOKING PROFILE'),
              _SettingsGroup(children: [
                _SettingsRow(
                  icon: Icons.soup_kitchen_outlined,
                  label: 'Cooking skill',
                  value: _skill,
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
                  icon: Icons.language_rounded,
                  label: 'Language',
                  value: 'English',
                  onTap: () => _comingSoon('Language'),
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
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => _comingSoon('Edit personal information'),
                    child: Text(
                      'Edit personal information',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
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
              Text(
                value!,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textBody,
                ),
              ),
            const SizedBox(width: 10),
            trailing ??
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textDark, size: 26),
          ],
        ),
      ),
    );
  }
}

class _SkillSheet extends StatelessWidget {
  final String current;
  const _SkillSheet({required this.current});

  static const _levels = [
    ('Beginner', 'Detailed steps with extra tips'),
    ('Intermediate', 'Clear steps, fewer reminders'),
    ('Expert', 'Short steps, no hand-holding'),
  ];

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
              'We adjust recipe instructions to your level.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textBody,
              ),
            ),
            const SizedBox(height: 14),
            for (final (level, hint) in _levels)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.pop(context, level),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: level == current
                            ? AppColors.forest
                            : AppColors.border,
                        width: level == current ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                level,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                hint,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AppColors.textBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (level == current)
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