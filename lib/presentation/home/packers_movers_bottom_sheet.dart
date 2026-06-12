import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';

class PackersMoversBottomSheet extends StatefulWidget {
  const PackersMoversBottomSheet({Key? key}) : super(key: key);

  @override
  State<PackersMoversBottomSheet> createState() => _PackersMoversBottomSheetState();
}

class _PackersMoversBottomSheetState extends State<PackersMoversBottomSheet> {
  bool _isOutstation = false; // Toggle between Within City and Outstation

  final List<Map<String, dynamic>> _localServices = [
    {'title': 'House Shifting', 'icon': Icons.home, 'type': 'house_shifting'},
    {'title': 'Office Shifting', 'icon': Icons.business, 'type': 'office_shifting'},
    {'title': 'Furniture Shifting', 'icon': Icons.weekend, 'type': 'furniture_shifting'},
    {'title': 'Appliance Moving', 'icon': Icons.kitchen, 'type': 'appliance_moving'},
    {'title': 'Mini Truck + Labour', 'icon': Icons.engineering, 'type': 'truck_labour'},
    {'title': 'Warehouse Transfer', 'icon': Icons.warehouse, 'type': 'warehouse_transfer'},
  ];

  final List<Map<String, dynamic>> _outstationServices = [
    {'title': 'Intercity House Shift', 'icon': Icons.location_city, 'type': 'intercity_house'},
    {'title': 'Vehicle Transport', 'icon': Icons.directions_car, 'type': 'vehicle_transport'},
    {'title': 'Office Relocation', 'icon': Icons.corporate_fare, 'type': 'office_reloc'},
    {'title': 'Industrial Goods', 'icon': Icons.precision_manufacturing, 'type': 'industrial_goods'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final services = _isOutstation ? _outstationServices : _localServices;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 30,
            spreadRadius: 5,
          )
        ],
      ),
      padding: const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 50,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Title
          const Text(
            'Packers & Movers',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose a professional relocation mode',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 20),

          // Mode Selection Cards (Within City vs Outstation)
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _isOutstation = false),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: !_isOutstation
                          ? AppTheme.primaryColor.withOpacity(0.08)
                          : (isDark ? const Color(0xFF1E293B) : Colors.white),
                      border: Border.all(
                        color: !_isOutstation ? AppTheme.primaryColor : Colors.grey.withOpacity(0.15),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: !_isOutstation ? AppTheme.primaryColor : Colors.grey,
                          size: 28,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Within City',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _isOutstation = true),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _isOutstation
                          ? AppTheme.primaryColor.withOpacity(0.08)
                          : (isDark ? const Color(0xFF1E293B) : Colors.white),
                      border: Border.all(
                        color: _isOutstation ? AppTheme.primaryColor : Colors.grey.withOpacity(0.15),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.add_road,
                          color: _isOutstation ? AppTheme.primaryColor : Colors.grey,
                          size: 28,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Outstation',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Sub-services list heading
          Text(
            _isOutstation ? 'Outstation Services' : 'Within City Services',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          // Services grid list inside BottomSheet
          Flexible(
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: services.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) {
                final service = services[index];
                return GestureDetector(
                  onTap: () {
                    context.pop(); // Close bottom sheet
                    context.push('/booking-wizard', extra: {
                      'serviceType': service['type'],
                      'isOutstation': _isOutstation,
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.08),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          service['icon'],
                          color: AppTheme.primaryColor,
                          size: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          service['title'],
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
