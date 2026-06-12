import 'package:go_router/go_router.dart';
import '../presentation/onboarding/onboarding_screen.dart';
import '../presentation/auth/welcome_screen.dart';
import '../presentation/auth/login_screen.dart';
import '../presentation/auth/signup_screen.dart';
import '../presentation/auth/otp_screen.dart';
import '../presentation/auth/forgot_password_screen.dart';
import '../presentation/auth/create_password_screen.dart';
import '../presentation/auth/success_screen.dart';
import '../presentation/dashboard/dashboard_layout.dart';
import '../presentation/booking/booking_wizard_screen.dart';
import '../presentation/tracking/live_tracking_screen.dart';
import '../presentation/packers_movers/packers_movers_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const OnboardingScreen(), // Re-routes to onboarding or splash
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final phone = extra?['phone'] as String? ?? '';
          final email = extra?['email'] as String? ?? '';
          return OtpScreen(phone: phone, email: email);
        },
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/create-password',
        builder: (context, state) => const CreatePasswordScreen(),
      ),
      GoRoute(
        path: '/success',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final title = extra?['title'] as String? ?? 'Success';
          final subtitle = extra?['subtitle'] as String? ?? 'Operation Completed Successfully';
          final route = extra?['route'] as String? ?? '/dashboard';
          return SuccessScreen(title: title, subtitle: subtitle, targetRoute: route);
        },
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardLayout(),
      ),
      GoRoute(
        path: '/packers-movers',
        builder: (context, state) => const PackersMoversScreen(),
      ),
      GoRoute(
        path: '/booking-wizard',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final serviceType = extra?['serviceType'] as String? ?? 'house_shifting';
          final isOutstation = extra?['isOutstation'] as bool? ?? false;
          return BookingWizardScreen(serviceType: serviceType, isOutstation: isOutstation);
        },
      ),
      GoRoute(
        path: '/tracking/:orderId',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '1001';
          return LiveTrackingScreen(orderId: orderId);
        },
      ),
    ],
  );
}
