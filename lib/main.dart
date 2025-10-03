// lib/main.dart
// Make sure to add shared_preferences to pubspec.yaml:
// dependencies:
//   shared_preferences: ^2.2.2

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Pages

import 'package:flutter_xhs/pages/mine_page/mine_page.dart';
import 'package:flutter_xhs/pages/mine_page/settings_page.dart';
// import 'package:flutter_xhs/pages/mine_page/user_profile_model.dart'; // ❌ ไม่ใช้แล้ว
import 'package:flutter_xhs/pages/mine_page/user_profile_page.dart'; // ✅ หน้าโปรไฟล์ (Widget)
import 'package:flutter_xhs/pages/community_page/community_home_page.dart';
import 'package:flutter_xhs/pages/home_page/home_page.dart' hide MusicPage;
import 'package:flutter_xhs/pages/music_page/music_page.dart' as music;
import 'package:flutter_xhs/pages/video_page/video_page.dart';
import 'package:flutter_xhs/pages/mine_page/navigation_drawer_page.dart';
import 'constants/pages.dart';
import 'onboarding_screen.dart';

// Services/Providers
import 'firebase_options.dart';
import 'package:flutter_xhs/pages/community_page/providers.dart';
import 'package:flutter_xhs/pages/l10n/app_localizations.dart';
import 'package:flutter_xhs/pages/routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();
  final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;

  const skipOnboardingForDev = false;

  runApp(
    ProviderScope(
      child: MyApp(
        showOnboarding: !hasSeenOnboarding && !skipOnboardingForDev,
      ),
    ),
  );
}

class MyApp extends ConsumerWidget {
  final bool showOnboarding;

  const MyApp({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkTheme = ref.watch(themeProvider);

    return ScreenUtilInit(
      designSize: const Size(750, 1334),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Community Hub',
          debugShowCheckedModeBanner: false,

          builder: (context, child) {
            child = BotToastInit()(context, child);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
              child: child,
            );
          },
          navigatorObservers: [BotToastNavigatorObserver()],

          theme: _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          themeMode: isDarkTheme ? ThemeMode.dark : ThemeMode.light,

          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''),
            Locale('zh', ''),
            Locale('th', ''), // ✅ ไทย
          ],

          getPages: _getPages(),
          initialRoute: showOnboarding ? AppRoutes.onboarding : AppRoutes.auth,
        );
      },
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.purple,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
        titleTextStyle: TextStyle(
          color: Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.purple,
        brightness: Brightness.dark,
        background: const Color(0xFF0E0E10),
        surface: const Color(0xFF1B1B1F),
      ),
      scaffoldBackgroundColor: const Color(0xFF0E0E10),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1B1B1F),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  List<GetPage> _getPages() {
    return [
      GetPage(
        name: AppRoutes.onboarding,
        page: () => const OnboardingScreen(),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: AppRoutes.auth,
        page: () => const AuthWrapper(),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: AppRoutes.main,
        page: () => const MainNavigationScreen(),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: AppRoutes.home,
        page: () =>  HomePage(),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: AppRoutes.mine,
        page: () => const MinePage(),
        transition: Transition.rightToLeft,
      ),
      GetPage(
        name: AppRoutes.community,
        page: () => const CommunityHomePage(),
        transition: Transition.rightToLeft,
      ),
      GetPage(
        name: AppRoutes.music,
        page: () => music.MusicPage(),
        transition: Transition.rightToLeft,
      ),
      GetPage(
        name: AppRoutes.video,
        page: () => VideoPage(),
        transition: Transition.rightToLeft,
      ),
      GetPage(
        name: AppRoutes.settings,
        page: () => const SettingsPage(),
      ),
      GetPage(
        name: AppRoutes.userProfile,
        // ✅ ใช้หน้า Widget โดยไม่ส่งโมเดล
        page: () => const UserProfilePage(),
      ),
    ];
  }
}

class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String auth = '/auth';
  static const String initial = '/';
  static const String main = '/main';
  static const String home = '/home';
  static const String mine = '/mine';
  static const String community = '/community';
  static const String music = '/music';
  static const String video = '/video';
  static const String settings = '/settings';
  static const String userProfile = '/userProfile';
  static const String communityDetail = '/community/:id';
}

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user != null) {
          Future.microtask(() => Get.offAllNamed(AppRoutes.main));
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        _signInAnonymously(ref);
        return const Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Setting up your account...'),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Initializing...'),
            ],
          ),
        ),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                'Error: $err',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(authStateProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signInAnonymously(WidgetRef ref) async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } catch (e) {
      debugPrint('Anonymous sign in failed: $e');
    }
  }
}

class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  ConsumerState<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends ConsumerState<MainNavigationScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    HomePage(),
    const CommunityHomePage(),
    music.MusicPage(),
    VideoPage(),
    const MinePage(),
  ];

  final List<NavigationDestination> _destinations = const [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.people_outline),
      selectedIcon: Icon(Icons.people),
      label: 'Community',
    ),
    NavigationDestination(
      icon: Icon(Icons.music_note_outlined),
      selectedIcon: Icon(Icons.music_note),
      label: 'Music',
    ),
    NavigationDestination(
      icon: Icon(Icons.video_library_outlined),
      selectedIcon: Icon(Icons.video_library),
      label: 'Video',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Mine',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: _destinations,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),
    );
  }
}
