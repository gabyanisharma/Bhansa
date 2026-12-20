import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';

class AboutBhansaScreen extends StatelessWidget {
  const AboutBhansaScreen({super.key});

  // Keep this the same as the version shown on the Profile screen.
  static const String _version = '1.0';

  // TODO (team): add the names you want credited, e.g. ['Name 1', 'Name 2'].
  // While this list is empty, the "Built by" card is hidden.
  static const List<String> _team = [];

  static const _aims = [
    (Icons.kitchen_outlined, 'Cook with what you have',
    'Decide what to make from the ingredients and leftovers already in your kitchen.'),
    (Icons.eco_outlined, 'Waste less food',
    'Make better use of leftovers and cut down household food waste.'),
    (Icons.restaurant_menu_rounded, 'Cook with confidence',
    'Make cooking easier and help cooks of every level improve their skills.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.forest),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'About Bhansa',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.forest,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            _buildHero(),
            const SizedBox(height: 24),
            Text(
              'Bhansa is an AI-powered cooking assistant. It helps you decide '
                  'what to cook with the ingredients you already have, so less '
                  'food goes to waste and cooking feels easier for everyone.',
              style: GoogleFonts.inter(
                fontSize: 14.5,
                height: 1.55,
                color: AppColors.textBody,
              ),
            ),
            const SizedBox(height: 26),
            const _SectionLabel('WHAT BHANSA IS FOR'),
            for (final (icon, title, body) in _aims)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _InfoCard(icon: icon, title: title, body: body),
              ),
            if (_team.isNotEmpty) ...[
              const SizedBox(height: 16),
              const _SectionLabel('BUILT BY'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final name in _team)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          name,
                          style: GoogleFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 28),
            Center(
              child: Text(
                'Made for kitchens that care.',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textHint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.forestLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.soup_kitchen_outlined,
                color: Colors.white, size: 36),
          ),
          const SizedBox(height: 14),
          Text(
            'Bhansa',
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Version $_version',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'What do I have? What can I make? How to cook?',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13.5,
              height: 1.4,
              color: Colors.white,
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
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: AppColors.textBody,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.greenTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.forest, size: 24),
          ),
          const SizedBox(width: 14),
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
                  body,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}