import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_theme.dart';
import '../packers_movers_bottom_sheet.dart';

class ServiceItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  ServiceItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class ServicesGrid extends StatelessWidget {
  const ServicesGrid({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<ServiceItem> services = [
      ServiceItem(
        id: 'trucks',
        title: 'Truck Booking',
        subtitle: 'Local hauling',
        icon: Icons.local_shipping,
        color: const Color(0xFF2563EB),
      ),
      ServiceItem(
        id: 'packers_movers',
        title: 'Packers & Movers',
        subtitle: 'Complete relocation',
        icon: Icons.home_repair_service,
        color: const Color(0xFF10B981),
      ),
      ServiceItem(
        id: 'bike_delivery',
        title: 'Bike Courier',
        subtitle: 'Instant packets',
        icon: Icons.motorcycle,
        color: const Color(0xFFF59E0B),
      ),
      ServiceItem(
        id: 'courier',
        title: 'Parcel Service',
        subtitle: 'Luggage & cargo',
        icon: Icons.card_giftcard,
        color: const Color(0xFFEF4444),
      ),
      ServiceItem(
        id: 'mini_truck',
        title: 'Mini Truck',
        subtitle: 'Retail freight',
        icon: Icons.airport_shuttle,
        color: const Color(0xFF8B5CF6),
      ),
      ServiceItem(
        id: 'intercity',
        title: 'Intercity Move',
        subtitle: 'State to state',
        icon: Icons.add_road,
        color: const Color(0xFFEC4899),
      ),
      ServiceItem(
        id: 'enterprise',
        title: 'Enterprise Fleet',
        subtitle: 'SaaS logistics',
        icon: Icons.business,
        color: const Color(0xFF06B6D4),
      ),
      ServiceItem(
        id: 'warehousing',
        title: 'Safe Vaults',
        subtitle: 'Storage services',
        icon: Icons.warehouse,
        color: const Color(0xFF14B8A6),
      ),
    ];

    void _onServiceTap(ServiceItem item) {
      if (item.id == 'packers_movers') {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const PackersMoversBottomSheet(),
        );
      } else {
        context.push('/booking-wizard', extra: {
          'serviceType': item.id,
          'isOutstation': item.id == 'intercity',
        });
      }
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: services.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemBuilder: (context, index) {
        final item = services[index];
        return GestureDetector(
          onTap: () => _onServiceTap(item),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              border: Border.all(
                color: isDark ? Colors.white.withOpacity(0.06) : Colors.grey.shade100,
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    item.icon,
                    color: item.color,
                    size: 20,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      item.subtitle,
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
