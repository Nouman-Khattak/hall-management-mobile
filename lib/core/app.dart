import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:venuemate_app/features/discovery/presentation/discovery_screen.dart';
import 'package:venuemate_app/features/booking/presentation/booking_wizard_screen.dart';
import 'package:venuemate_app/features/auth/presentation/login_screen.dart';
import 'package:venuemate_app/features/profile/presentation/profile_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:venuemate_app/core/presentation/main_layout_screen.dart';
import 'package:venuemate_app/core/providers/auth_state_provider.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(currentSessionProvider);
  
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const MainLayoutScreen(),
      ),
      GoRoute(
        path: '/book/:venueId',
        builder: (context, state) {
          final venueId = state.pathParameters['venueId']!;
          return BookingWizardScreen(venueId: venueId);
        },
        redirect: (context, state) {
          if (session == null) return '/login';
          return null;
        },
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
        redirect: (context, state) {
          if (session == null) return '/login';
          return null;
        },
      ),
    ],
  );
});

class VenueMateApp extends ConsumerWidget {
  const VenueMateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const primaryColor = Color(0xFF064E3B);
    const goldColor = Color(0xFFB45309);
    const luxuryBlack = Color(0xFF111827);
    const background = Color(0xFFF9FAFB);

    final router = ref.watch(_routerProvider);

    return PlatformApp.router(
      title: 'VenueMate',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      material: (_, __) => MaterialAppRouterData(
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: primaryColor,
            primary: primaryColor,
            secondary: goldColor,
            surface: background,
            onSurface: luxuryBlack,
          ),
          textTheme: GoogleFonts.jostTextTheme(),
          appBarTheme: AppBarTheme(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            titleTextStyle: GoogleFonts.bodoniModa(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      cupertino: (_, __) => CupertinoAppRouterData(
        theme: CupertinoThemeData(
          primaryColor: primaryColor,
          primaryContrastingColor: Colors.white,
          scaffoldBackgroundColor: background,
          textTheme: CupertinoTextThemeData(
            textStyle: GoogleFonts.jost(color: luxuryBlack),
            navTitleTextStyle: GoogleFonts.bodoniModa(
              fontWeight: FontWeight.bold,
              color: luxuryBlack,
            ),
          ),
        ),
      ),
    );
  }
}
