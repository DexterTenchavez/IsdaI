import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'services/language/app_language.dart';
import 'services/settings/text_size_controller.dart';
import 'services/settings/theme_controller.dart';
import 'screens/home/home_screen.dart';
import 'screens/recipes/recipe_recommendation_screen.dart';
import 'screens/scan/camera_screen.dart';
import 'screens/scan/live_detection_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'widgets/app_navbar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Draw behind the system bars so the nav bar can read the real inset
  // (gesture pill vs 3-button bar) and position itself above it.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Load the saved language and theme before the first screen is drawn.
  await AppLanguage.instance.load();
  await ThemeController.instance.load();
  await TextSizeController.instance.load();

  runApp(
    AppLanguageScope(language: AppLanguage.instance, child: const IsdaAIApp()),
  );
}

class IsdaAIApp extends StatelessWidget {
  const IsdaAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds MaterialApp when the user changes the theme or the text size
    // in Settings.
    return ListenableBuilder(
      listenable: Listenable.merge([
        ThemeController.instance,
        TextSizeController.instance,
      ]),
      builder: (context, _) {
        return MaterialApp(
          title: 'IsdaAI',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeController.instance.mode,
          // Text size from Settings, on top of the phone's own text size.
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final factor =
                (media.textScaler.scale(1) * TextSizeController.instance.scale)
                    .clamp(0.8, 1.6)
                    .toDouble();
            return MediaQuery(
              data: media.copyWith(textScaler: TextScaler.linear(factor)),
              child: child!,
            );
          },
          home: const SplashScreen(home: MainNavigationWrapper()),
        );
      },
    );
  }
}

class MainNavigationWrapper extends StatefulWidget {
  const MainNavigationWrapper({super.key});

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper> {
  int _currentIndex = 0;
  DateTime? _lastBackPress;

  void _onTap(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  void _handleBack() {
    // Not on Home -> go back to Home first
    if (_currentIndex != 0) {
      setState(() => _currentIndex = 0);
      return;
    }

    // On Home -> require a double tap to exit
    final now = DateTime.now();
    final firstTap =
        _lastBackPress == null ||
        now.difference(_lastBackPress!) > const Duration(seconds: 2);

    if (firstTap) {
      _lastBackPress = now;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(context.tr('back_again')),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          // keep it above the floating nav bar
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 110),
        ),
      );
      return;
    }

    SystemNavigator.pop(); // exit the app
  }

  @override
  Widget build(BuildContext context) {
    // Hide navbar on Camera (1) and Live (2)
    final showNavBar = _currentIndex != 1 && _currentIndex != 2;

    final screens = [
      HomeScreen(onNavigate: _onTap),
      CameraScreen(onClose: () => _onTap(0), onLive: () => _onTap(2)),
      LiveDetectionScreen(onClose: () => _onTap(0)),
      const SettingsScreen(),
    ];

    return PopScope(
      canPop: false, // we decide what back does
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        extendBody: true,
        body: screens[_currentIndex],
        bottomNavigationBar: showNavBar
            ? AppNavBar(
                currentIndex: _currentIndex,
                onTap: _onTap,
                onRecipes: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RecipeRecommendationScreen(),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
