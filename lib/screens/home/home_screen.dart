import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../widgets/home_header.dart';
import '../../widgets/home_search_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              HomeHeader(name: 'Aarya', initials: 'AS'),
              SizedBox(height: 20),
              HomeSearchBar(),
              // Next steps: AI assistant card, suggestions, quick picks
            ],
          ),
        ),
      ),
    );
  }
}