import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/glass_card.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({Key? key}) : super(key: key);

  @override
  Widget build(key) {
    final isDark = Theme.of(key).brightness == Brightness.dark;

    final List<Map<String, dynamic>> actions = [
      {
        'title': 'Track Order',
        'icon': Icons.map_outlined,
        'color': AppTheme.primaryColor,
        'action': () => key.push('/tracking/MX-9021'),
      },
      {
        'title': 'Repeat Booking',
        'icon': Icons.history,
        'color': AppTheme.successColor,
        'action': () => key.push('/booking-wizard', extra: {'serviceType': 'trucks'}),
      },
      {
        'title': 'Schedule Move',
        'icon': Icons.calendar_today,
        'color': AppTheme.warningColor,
        'action': () => key.push('/booking-wizard', extra: {'serviceType': 'packers_movers'}),
      },
    ];

    return Row(
      children: List.generate(actions.length, (index) {
        final item = actions[index];
        return Expanded(
          child: GestureDetector(
            onTap: item['action'],
            child: GlassCard(
              blur: 8,
              opacity: isDark ? 0.2 : 0.04,
              margin: EdgeInsets.only(
                right: index == actions.length - 1 ? 0 : 8,
              ),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              child: Column(
                children: [
                  Icon(
                    item['icon'],
                    color: item['color'],
                    size: 26,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['title'],
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
