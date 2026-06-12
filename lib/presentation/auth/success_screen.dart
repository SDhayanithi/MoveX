import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/premium_lottie_widget.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/glass_card.dart';

class SuccessScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final String targetRoute;

  const SuccessScreen({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.targetRoute,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Animated check icon container / Lottie success check
              SizedBox(
                width: 150,
                height: 150,
                child: PremiumLottieWidget(
                  lottieUrl: 'https://fonts.gstatic.com/s/a/lottie/success.json', // Standard success check Lottie
                  fallback: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.elasticOut,
                    builder: (context, val, child) {
                      return Transform.scale(
                        scale: val,
                        child: child,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withOpacity(0.12),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.successColor.withOpacity(0.3), width: 2.0),
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        color: AppTheme.successColor,
                        size: 80,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                        height: 1.4,
                      ),
                ),
              ),
              const Spacer(),

              // Proceed button
              GlassCard(
                blur: 10,
                opacity: 0.05,
                child: CustomButton(
                  text: 'Continue',
                  onPressed: () => context.go(targetRoute),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
