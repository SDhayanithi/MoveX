import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_illustrations.dart';
import '../../widgets/premium_lottie_widget.dart';

class PackersMoversScreen extends StatelessWidget {
  const PackersMoversScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        elevation: 0,
        title: Text(
          'Packers & Movers',
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
          ),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Show FAQs dialog
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('FAQs'),
                  content: const Text(
                    'Shifting prices are calculated based on your inventory selections, floor heights, and destination distances.',
                  ),
                  actions: [
                    TextButton(onPressed: () => context.pop(), child: const Text('Close'))
                  ],
                ),
              );
            },
            child: const Text(
              'FAQs',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Shifting Promotion Banner
              _buildTopPromotionBanner(context, isDark),
              const SizedBox(height: 12),

              // 2. Banner Indicators (Centered Below)
              _buildBannerIndicators(isDark),
              const SizedBox(height: 24),

              // 3. Section Title
              const Text(
                'Select your shifting service',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 16),

              // 4. Two-Column Grid Layout (Matching the user's screenshot layout)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Column 1 (Left): Intracity House Shifting & Mini Truck with 2 Labor
                  Expanded(
                    child: Column(
                      children: [
                        _buildShiftingServiceCard(
                          context,
                          badgeText: 'Within city only',
                          badgeColor: const Color(0xFF2563EB), // Blue
                          badgeBgColor: isDark 
                              ? const Color(0xFF1E3A8A).withOpacity(0.3) 
                              : const Color(0xFFEFF6FF),
                          title: 'Intracity house\nshifting',
                          animation: const PremiumLottieWidget(
                            lottieUrl: 'https://assets5.lottiefiles.com/packages/lf20_7fy2y3s7.json', // Relocation boxes Lottie
                            fallback: IntracityShiftingAnimationWidget(height: 90),
                          ),
                          onTap: () => context.push('/booking-wizard', extra: {
                            'serviceType': 'house_shifting',
                            'isOutstation': false
                          }),
                          isDark: isDark,
                        ),
                        const SizedBox(height: 16),
                        _buildShiftingServiceCard(
                          context,
                          badgeText: 'Within city only',
                          badgeColor: const Color(0xFF2563EB), // Blue
                          badgeBgColor: isDark 
                              ? const Color(0xFF1E3A8A).withOpacity(0.3) 
                              : const Color(0xFFEFF6FF),
                          title: 'Mini truck with\n2 labor',
                          subtitle: 'For small items',
                          animation: const PremiumLottieWidget(
                            lottieUrl: 'https://assets5.lottiefiles.com/packages/lf20_uq4jgn9j.json', // Truck Lottie
                            fallback: MiniTruckLabourAnimationWidget(height: 90),
                          ),
                          onTap: () => context.push('/booking-wizard', extra: {
                            'serviceType': 'truck_labour',
                            'isOutstation': false
                          }),
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Column 2 (Right): Intercity House Shifting
                  Expanded(
                    child: Column(
                      children: [
                        _buildShiftingServiceCard(
                          context,
                          badgeText: 'Between cities',
                          badgeColor: const Color(0xFF10B981), // Green
                          badgeBgColor: isDark 
                              ? const Color(0xFF065F46).withOpacity(0.3) 
                              : const Color(0xFFECFDF5),
                          title: 'Intercity house\nshifting',
                          animation: const PremiumLottieWidget(
                            lottieUrl: 'https://assets5.lottiefiles.com/packages/lf20_uq4jgn9j.json', // Truck Lottie
                            fallback: IntercityShiftingAnimationWidget(height: 90),
                          ),
                          onTap: () => context.push('/booking-wizard', extra: {
                            'serviceType': 'intercity_house',
                            'isOutstation': true
                          }),
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopPromotionBanner(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      height: 160,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFF2563EB), const Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(isDark ? 0.0 : 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Shifting illustration vector animation
            Positioned(
              right: 10,
              bottom: 5,
              top: 5,
              width: 140,
              child: const PremiumLottieWidget(
                lottieUrl: 'https://assets5.lottiefiles.com/packages/lf20_7fy2y3s7.json', // Relocation boxes Lottie
                fallback: IntracityShiftingAnimationWidget(height: 110),
              ),
            ),

            // Left-side gradient to blend background
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    isDark ? const Color(0xFF1E293B) : const Color(0xFF2563EB),
                    (isDark ? const Color(0xFF1E293B) : const Color(0xFF2563EB)).withOpacity(0.0),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: const [0.5, 1.0],
                ),
              ),
            ),

            // Texts
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Move anything',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Prices starting at',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '₹649*',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerIndicators(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 16,
          height: 5,
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB), // Active blue
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 6,
          height: 5,
          decoration: BoxDecoration(
            color: isDark ? Colors.white24 : const Color(0xFFE2E8F0), // Inactive grey
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
  }

  Widget _buildShiftingServiceCard(
    BuildContext context, {
    required String badgeText,
    required Color badgeColor,
    required Color badgeBgColor,
    required String title,
    String? subtitle,
    required Widget animation,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 215,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.04) : Colors.grey.shade100,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12.0, left: 12.0, right: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBgColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Service title
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                      height: 1.2,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),

                  // Rounded chevron right arrow button
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward,
                      color: isDark ? Colors.white : Colors.black87,
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),

            // Animated illustration aligned to the bottom
            SizedBox(
              width: double.infinity,
              height: 75,
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.bottomCenter,
                  maxHeight: 75,
                  maxWidth: 130,
                  child: animation,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
