import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';
import 'theme/app_colors.dart';

import 'utils/storage.dart';
import 'utils/audio_pool.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppStorage.initSettings();
  await AudioPool.init();

  // Lock to portrait — brick breaker is portrait-only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Immersive full-screen: hide status + navigation bars
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const ClayBreakApp());
}

class ClayBreakApp extends StatelessWidget {
  const ClayBreakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clay Break',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.light(
          surface: AppColors.surface,
          primary: AppColors.accentPink,
          secondary: AppColors.accentBlue,
          onSurface: AppColors.textPrimary,
        ),
        textTheme: GoogleFonts.comfortaaTextTheme(),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: _SoftPageTransition(),
            TargetPlatform.iOS:     _SoftPageTransition(),
          },
        ),
      ),

      home: const HomeScreen(),
    );
  }
}

// ── Soft fade + slide-up page transition ───────────────────────────────────

class _SoftPageTransition extends PageTransitionsBuilder {
  const _SoftPageTransition();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
