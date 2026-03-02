import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/reciter_selector.dart';

class RecitersScreen extends StatelessWidget {
  const RecitersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          child: ReciterSelector(),
        ),
      ),
    );
  }
}
