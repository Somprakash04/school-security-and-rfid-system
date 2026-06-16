import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_rfid_system/core/routers/route_names.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/login_screen.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/splash_screen.dart';

// class AppRouter {
//   static final router = GoRouter(
//     initialLocation: '/',
//     routes: [
//       GoRoute(
//         path: '/',
//         builder: (context, state) {
//           return LoginScreen();
//         },
//       ),
//       // GoRoute(
//       //   path: '/',
//       //   builder: (context, state) {
//       //     return LoginScreen();
//       //   },
//       // ),
//     ],
//   );
// }

class AppRouter {
  static final router = GoRouter(
    initialLocation: RouteNames.splash,

    routes: [GoRoute(
      name: RouteNames.splash,
      path: RouteNames.splash,
      builder: (context, state) {
        return const SplashScreen();
      }

    ),],

  );
}
