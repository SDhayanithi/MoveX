import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final List<Map<String, dynamic>> items = [
      {'icon': Icons.space_dashboard_outlined, 'activeIcon': Icons.space_dashboard, 'label': 'Home'},
      {'icon': Icons.local_shipping_outlined, 'activeIcon': Icons.local_shipping, 'label': 'Orders'},
      {'icon': Icons.account_balance_wallet_outlined, 'activeIcon': Icons.account_balance_wallet, 'label': 'Payments'},
      {'icon': Icons.person_outline, 'activeIcon': Icons.person, 'label': 'Account'},
    ];

    return Positioned(
      bottom: 24,
      left: 16,
      right: 16,
      child: GlassCard(
        blur: 24,
        opacity: isDark ? 0.18 : 0.08,
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: BorderRadius.circular(32),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
        border: Border.all(
          color: (isDark ? Colors.white : AppTheme.primaryColor).withOpacity(0.08),
          width: 1.5,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double totalWidth = constraints.maxWidth;
            final double itemWidth = totalWidth / items.length;

            return Stack(
              children: [
                // Sliding Active Pill Background
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.fastOutSlowIn,
                  left: currentIndex * itemWidth,
                  top: 2,
                  bottom: 2,
                  width: itemWidth,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryColor.withOpacity(isDark ? 0.25 : 0.12),
                          AppTheme.secondaryColor.withOpacity(isDark ? 0.12 : 0.06),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.12),
                        width: 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(isDark ? 0.15 : 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),

                // Navigation Items Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(items.length, (index) {
                    final isSelected = currentIndex == index;
                    final item = items[index];

                    return SizedBox(
                      width: itemWidth,
                      height: 52,
                      child: GestureDetector(
                        onTap: () => onTap(index),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedScale(
                              scale: isSelected ? 1.18 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                isSelected ? item['activeIcon'] : item['icon'],
                                color: isSelected
                                    ? AppTheme.primaryColor
                                    : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                                size: 22,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item['label'],
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                                color: isSelected
                                    ? AppTheme.primaryColor
                                    : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
