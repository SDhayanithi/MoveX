import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_illustrations.dart';
import '../../widgets/premium_lottie_widget.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 100.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Packers & Movers Header Banner ("Unpacking") - Animated Abstract Vector
              _buildTopUnpackingBanner(context, isDark),
              const SizedBox(height: 16),

              // 2. Pick up from address Card
              _buildPickupAddressCard(context, isDark),
              const SizedBox(height: 20),

              // 3. Service Cards Grid (2x2: Trucks, 2 Wheeler, Packers & Movers, Delhivery)
              _buildServicesGrid(context, isDark),
              const SizedBox(height: 24),

              // 4. Announcements Section
              _buildAnnouncementsSection(context, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopUnpackingBanner(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      height: 170,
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
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Right-side abstract skyline, warehouse, truck, route lines background
            Positioned(
              right: 0,
              bottom: 0,
              top: 0,
              width: 200,
              child: const HomeHeroBannerIllustration(height: 170),
            ),

            // Left-side texts and badges
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.0),
                    ),
                    child: const Text(
                      'PACKERS & MOVERS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Main heading
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Unpacking',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Know More button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => context.push('/packers-movers'),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text('Know More', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward, size: 14),
                      ],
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

  Widget _buildPickupAddressCard(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: () => context.push('/booking-wizard'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_upward,
                color: Color(0xFF10B981),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pick up from',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Bharti Avenue Extension, 31, 1st St, Bharathi...',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesGrid(BuildContext context, bool isDark) {
    return Column(
      children: [
        // Row 1: Trucks & 2 Wheeler
        Row(
          children: [
            Expanded(
              child: _buildServiceItemCard(
                context,
                title: 'Trucks',
                animation: const PremiumLottieWidget(
                  lottieUrl: 'https://assets5.lottiefiles.com/packages/lf20_uq4jgn9j.json', // Trucks Lottie
                  fallback: TruckAnimationWidget(height: 100),
                ),
                onTap: () => context.push('/booking-wizard', extra: {'serviceType': 'trucks'}),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildServiceItemCard(
                context,
                title: '2 Wheeler',
                animation: const BikeAnimationWidget(height: 100),
                onTap: () => context.push('/booking-wizard', extra: {'serviceType': 'bike_delivery'}),
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Row 2: Packers & Movers & Delhivery
        Row(
          children: [
            Expanded(
              child: _buildServiceItemCard(
                context,
                title: 'Packers &\nMovers',
                animation: const PremiumLottieWidget(
                  lottieUrl: 'https://assets5.lottiefiles.com/packages/lf20_7fy2y3s7.json', // Relocation boxes Lottie
                  fallback: MoversAnimationWidget(height: 100),
                ),
                onTap: () => context.push('/packers-movers'),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildServiceItemCard(
                context,
                title: 'Delhivery',
                animation: const PremiumLottieWidget(
                  lottieUrl: 'https://assets5.lottiefiles.com/packages/lf20_u32t3d7y.json', // Mail/envelope Lottie
                  fallback: DelhiveryAnimationWidget(height: 100),
                ),
                onTap: () => context.push('/booking-wizard', extra: {'serviceType': 'delhivery'}),
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildServiceItemCard(
    BuildContext context, {
    required String title,
    required Widget animation,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 175,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Vehicle/Service animated vector
            Center(
              child: animation,
            ),
            
            // Footer (Title and right chevron)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: Colors.grey,
                  size: 16,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnnouncementsSection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Announcements',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening announcements log...')),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('View all', style: TextStyle(fontSize: 13, color: AppTheme.primaryColor)),
                  SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 14, color: AppTheme.primaryColor),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Modern notification card with logistics updates & package tracking illustration & floating icons
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(24),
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
          child: Row(
            children: [
              // Left content: Logistics updates, badges, info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge: "LOGISTICS UPDATE" or similar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'LOGISTICS UPDATE',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Title/Update message
                    Text(
                      'Shipment #MX-9482 is out for delivery',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Subtitle/Detail
                    Text(
                      'Your packages are safely dispatched from Hub Mumbai and are on track for arrival today.',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Timing stamp
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 12,
                          color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Just now',
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Right side: Custom painted package tracking illustration with floating icons
              const AnnouncementIllustration(),
            ],
          ),
        ),
      ],
    );
  }
}
