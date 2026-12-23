import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  // TODO (team): put the team's real support email here. While this is empty,
  // the "Contact us" card is hidden, so nothing made-up is shown.
  static const String _supportEmail = '';

  // TODO (team): review these answers against the final app behaviour.
  static const _faqs = [
    (
    'How do I find recipes with what I have?',
    'Add the ingredients you have at home, and Bhansa suggests recipes '
        'that match them.'
    ),
    (
    'Where do I find my saved recipes?',
    'Saved recipes are kept in the Cookbook tab at the bottom of the app.'
    ),
    (
    'How do I set my diet or cooking level?',
    'Open the Profile tab. You can choose your cooking skill and your '
        'dietary preferences there.'
    ),
    (
    'Does the allergy setting guarantee a recipe is safe?',
    'No. The allergy filter helps narrow down recipes, but it does not '
        'guarantee that a recipe is free of an allergen. Always check the '
        'ingredients yourself.'
    ),
    (
    'I forgot my password. What can I do?',
    'On the login screen, choose Forgot password and follow the steps. '
        'If you are already signed in, you can change your password from '
        'Profile > Privacy & security.'
    ),
  ];

  Future<void> _copyEmail(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(const ClipboardData(text: _supportEmail));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Email address copied')));
  }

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
          'Help & support',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.forest,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Text(
              'Quick answers to common questions about using Bhansa.',
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textBody,
              ),
            ),
            const SizedBox(height: 22),
            const _SectionLabel('FREQUENTLY ASKED QUESTIONS'),
            for (final (question, answer) in _faqs)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _FaqTile(question: question, answer: answer),
              ),
            if (_supportEmail.isNotEmpty) ...[
              const SizedBox(height: 14),
              const _SectionLabel('CONTACT US'),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _copyEmail(context),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.greenTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.mail_outline_rounded,
                            color: AppColors.forest, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Email support',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _supportEmail,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: AppColors.textBody,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.copy_rounded,
                          color: AppColors.textDark, size: 22),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tap to copy the address.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ],
        ),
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

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Theme(
        // Removes the default divider lines inside ExpansionTile.
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          iconColor: AppColors.forest,
          collapsedIconColor: AppColors.textDark,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            question,
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          children: [
            Text(
              answer,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textBody,
              ),
            ),
          ],
        ),
      ),
    );
  }
}