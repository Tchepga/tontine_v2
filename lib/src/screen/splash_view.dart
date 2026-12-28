import 'package:flutter/material.dart';

import 'selected_language_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});
  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(SelectedLanguageView.routeName);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Même fond et même taille que l'écran de lancement natif.
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0E1),
      body: Center(
        child: Image.asset(
          'assets/images/calebasse.png',
          height: 240,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
