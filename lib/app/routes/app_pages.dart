import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../modules/gps_tracking/gps_tracking_binding.dart';
import '../modules/gps_tracking/gps_tracking_view.dart';

part 'app_routes.dart';

class RoleGuard extends GetMiddleware {
  final List<UserRole> allowedRoles;

  RoleGuard({required this.allowedRoles});

  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.find<FirebaseAuthService>();

    if (!authService.isAuthenticated) {
      return const RouteSettings(name: Routes.LOGIN);
    }

    final role = authService.userRole;
    if (role == null || !allowedRoles.contains(role)) {
      return const RouteSettings(name: Routes.UNAUTHORIZED);
    }

    return null;
  }
}

class AppPages {
  AppPages._();

  static const INITIAL = Routes.GPS_TRACKING;

  static final routes = [
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.UNAUTHORIZED,
      page: () => const UnauthorizedScreen(),
    ),
    GetPage(
      name: _Paths.GPS_TRACKING,
      page: () => const GpsTrackingView(),
      binding: GpsTrackingBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [UserRole.driver]),
      ],
    ),
  ];
}

// Temporary declarations to ensure routes compilation before views are written
class LoginScreen extends StatelessWidget { const LoginScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Driver Login"))); }
class LoginBinding extends Bindings { @override void dependencies() {} }
class UnauthorizedScreen extends StatelessWidget { const UnauthorizedScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Unauthorized"))); }
