import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/order_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/glass_card.dart';

class BookingWizardScreen extends ConsumerStatefulWidget {
  final String serviceType;
  final bool isOutstation;

  const BookingWizardScreen({
    Key? key,
    required this.serviceType,
    required this.isOutstation,
  }) : super(key: key);

  @override
  ConsumerState<BookingWizardScreen> createState() => _BookingWizardScreenState();
}

class _BookingWizardScreenState extends ConsumerState<BookingWizardScreen> {
  int _currentStepIndex = 0;
  final _pickupController = TextEditingController(text: '742 Evergreen Terrace, Springfield');
  final _dropController = TextEditingController(text: '123 Fake Street, Shelbyville');
  
  bool _isSubmitting = false;

  final List<String> _itemsList = [
    'Double Bed / Mattress',
    '3-Seater Sofa',
    'Dining Table + Chairs',
    'LED TV & Console Table',
    'Refrigerator (Double Door)',
    'Washing Machine',
    'AC Compressor Units',
    'Wardrobes / Cupboard',
    'Kitchen Utensils Box',
    'Books & Documents Box',
  ];

  @override
  void dispose() {
    _pickupController.dispose();
    _dropController.dispose();
    super.dispose();
  }

  void _onNext(BookingState state) {
    if (_currentStepIndex == 0 && _pickupController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pickup address is required')));
      return;
    }
    if (_currentStepIndex == 1 && _dropController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Drop address is required')));
      return;
    }
    if (_currentStepIndex == 4 && state.selectedVehicle == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please choose a vehicle')));
      return;
    }

    if (_currentStepIndex < 8) {
      setState(() {
        _currentStepIndex++;
      });
    }
  }

  void _onBack() {
    if (_currentStepIndex > 0) {
      setState(() {
        _currentStepIndex--;
      });
    } else {
      context.pop();
    }
  }

  void _submitBooking(BookingState booking, UserModel? user) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      // Create new Order
      final order = OrderModel(
        bookingId: '', // Set by repository
        serviceType: widget.serviceType.toUpperCase().replaceAll('_', ' '),
        pickupAddress: booking.pickupAddress.isNotEmpty ? booking.pickupAddress : _pickupController.text,
        dropAddress: booking.dropAddress.isNotEmpty ? booking.dropAddress : _dropController.text,
        propertyType: booking.propertyType,
        labourCount: booking.labourCount,
        itemsSummary: booking.selectedItems.isEmpty ? 'General Household Items' : booking.selectedItems.join(', '),
        scheduleDate: booking.scheduleDateTime ?? DateTime.now().add(const Duration(days: 1)),
        totalPrice: booking.estimatedPrice,
        status: OrderStatus.active,
        paymentMethod: 'Wallet',
        vehicle: booking.selectedVehicle,
        createdAt: DateTime.now(),
      );

      // Save Order
      await ref.read(orderProvider.notifier).addOrder(order);

      // Deduct balance from wallet
      if (user != null) {
        final currentBal = user.walletBalance;
        ref.read(authProvider.notifier).updateWalletBalance(currentBal - booking.estimatedPrice);
      }

      if (mounted) {
        ref.read(bookingProvider.notifier).reset();
        context.go('/success', extra: {
          'title': 'Booking Confirmed!',
          'subtitle': 'Your shift has been successfully scheduled. Driver and helper teams will contact you shortly.',
          'route': '/dashboard',
        });
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checkout failed')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider);
    final vehiclesAsync = ref.watch(vehicleProvider);
    final user = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Title steps mapping
    final List<String> stepTitles = [
      'Pickup Location',
      'Drop Location',
      'Property Profile',
      'Select Move Items',
      'Choose Vehicle',
      'Select Labour Count',
      'Schedule Date & Time',
      'Estimate Summary',
      'Secure Payment',
    ];

    Widget _buildStepContent() {
      switch (_currentStepIndex) {
        case 0: // Pickup Address
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _pickupController,
                decoration: InputDecoration(
                  labelText: 'Pickup Address',
                  hintText: 'Enter complete house/office number, street, landmark',
                  prefixIcon: const Icon(Icons.location_on, color: AppTheme.primaryColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (val) => ref.read(bookingProvider.notifier).setPickup(val),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tip: Providing exact floor number & elevator availability helps movers formulate correct estimates.',
                style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ],
          );
        case 1: // Drop Address
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _dropController,
                decoration: InputDecoration(
                  labelText: 'Destination / Drop Address',
                  hintText: 'Enter complete landmark, block, house numbers',
                  prefixIcon: const Icon(Icons.location_on_sharp, color: AppTheme.dangerColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (val) => ref.read(bookingProvider.notifier).setDrop(val),
              ),
            ],
          );
        case 2: // Property Profile / House Size
          return Column(
            children: [
              const Text('Select size of property you are relocating:'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: ['1 BHK', '2 BHK', '3 BHK', 'Villa', 'Office'].map((type) {
                  final selected = booking.propertyType == type;
                  return ChoiceChip(
                    label: Text(type),
                    selected: selected,
                    onSelected: (val) {
                      if (val) ref.read(bookingProvider.notifier).setPropertyType(type);
                    },
                    selectedColor: AppTheme.primaryColor.withOpacity(0.15),
                  );
                }).toList(),
              ),
            ],
          );
        case 3: // Select Items
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Toggle items you plan to move:'),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _itemsList.length,
                itemBuilder: (context, index) {
                  final item = _itemsList[index];
                  final checked = booking.selectedItems.contains(item);
                  return CheckboxListTile(
                    title: Text(item, style: const TextStyle(fontSize: 13)),
                    value: checked,
                    activeColor: AppTheme.primaryColor,
                    onChanged: (_) => ref.read(bookingProvider.notifier).toggleItem(item),
                  );
                },
              ),
            ],
          );
        case 4: // Vehicle Selection
          return vehiclesAsync.when(
            data: (vehicles) {
              return Column(
                children: vehicles.map((v) {
                  final selected = booking.selectedVehicle?.id == v.id;
                  return Card(
                    elevation: 0,
                    color: selected ? AppTheme.primaryColor.withOpacity(0.08) : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: selected ? AppTheme.primaryColor : Colors.grey.withOpacity(0.2)),
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      onTap: () => ref.read(bookingProvider.notifier).selectVehicle(v),
                      leading: Image.network(v.iconUrl, width: 50, errorBuilder: (_, __, ___) => const Icon(Icons.local_shipping)),
                      title: Text(v.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      subtitle: Text('Cap: ${v.capacity} • Base: \$${v.basePrice}', style: const TextStyle(fontSize: 11)),
                      trailing: selected ? const Icon(Icons.check_circle, color: AppTheme.primaryColor) : null,
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Text('Error loading fleet choices'),
          );
        case 5: // Select Labour Count
          return Column(
            children: [
              const Text('Helpers count required:'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      if (booking.labourCount > 0) {
                        ref.read(bookingProvider.notifier).setLabourCount(booking.labourCount - 1);
                      }
                    },
                    icon: const Icon(Icons.remove_circle_outline, size: 28),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      '${booking.labourCount} Movers',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    onPressed: () => ref.read(bookingProvider.notifier).setLabourCount(booking.labourCount + 1),
                    icon: const Icon(Icons.add_circle_outline, size: 28),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Note: Standard shifting includes 1 helper. Opting for additional helpers is recommended for multi-floor shifts.',
                style: TextStyle(fontSize: 11, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          );
        case 6: // Schedule Date & Time
          final date = booking.scheduleDateTime ?? DateTime.now().add(const Duration(days: 1));
          return Column(
            children: [
              const Text('Relocation Scheduling:'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  final chosenDate = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (chosenDate != null && mounted) {
                    final chosenTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (chosenTime != null) {
                      ref.read(bookingProvider.notifier).setSchedule(DateTime(
                            chosenDate.year,
                            chosenDate.month,
                            chosenDate.day,
                            chosenTime.hour,
                            chosenTime.minute,
                          ));
                    }
                  }
                },
                icon: const Icon(Icons.date_range),
                label: Text('${date.month}/${date.day}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, "0")}'),
              ),
            ],
          );
        case 7: // Price Estimate Details
          return Column(
            children: [
              _buildReceiptRow('Base fare', '\$${booking.selectedVehicle?.basePrice ?? 19.99}'),
              _buildReceiptRow('Distance rate (15.5 Km)', '\$${((booking.selectedVehicle?.pricePerKm ?? 1.20) * 15.5).toStringAsFixed(2)}'),
              _buildReceiptRow('Property scale premium (${booking.propertyType})', booking.propertyType == '1 BHK' ? '\$0.00' : '\$35.00'),
              _buildReceiptRow('Labor service count (${booking.labourCount})', '\$${(booking.labourCount * 20.0).toStringAsFixed(2)}'),
              _buildReceiptRow('Items handle checklist', '\$${(booking.selectedItems.length * 4.50).toStringAsFixed(2)}'),
              const Divider(thickness: 1.5),
              _buildReceiptRow('Total Price Estimate', '\$${booking.estimatedPrice}', isTotal: true),
            ],
          );
        case 8: // Secure Checkout
          final hasSufficientFunds = (user?.walletBalance ?? 0.0) >= booking.estimatedPrice;
          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('Wallet Balance Available', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      '\$${user?.walletBalance.toStringAsFixed(2) ?? "0.00"}',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildReceiptRow('Total Shifting Bill', '\$${booking.estimatedPrice}', isTotal: true),
              const SizedBox(height: 24),
              if (!hasSufficientFunds) ...[
                const Text(
                  'Insufficient funds in wallet! Recharge now or pay with standard UPI/Card during driver arrival.',
                  style: TextStyle(color: AppTheme.dangerColor, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ] else ...[
                const Text(
                  'Confirm debit from your MoveX balance wallet to complete booking.',
                  style: TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          );
        default:
          return const SizedBox();
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(stepTitles[_currentStepIndex]),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _onBack,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Linear Progress Indicator
            LinearProgressIndicator(
              value: (_currentStepIndex + 1) / stepTitles.length,
              color: AppTheme.primaryColor,
              backgroundColor: isDark ? Colors.white10 : Colors.black12,
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: GlassCard(
                  blur: 10,
                  opacity: 0.05,
                  child: Column(
                    children: [
                      // Sub-Title Indicator
                      Text(
                        'Step ${_currentStepIndex + 1} of ${stepTitles.length}',
                        style: const TextStyle(color: AppTheme.primaryColor, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      
                      _buildStepContent(),
                      
                      const SizedBox(height: 32),
                      
                      // Bottom navigation button
                      _currentStepIndex == 8
                          ? CustomButton(
                              text: 'Confirm & Place Booking',
                              isLoading: _isSubmitting,
                              onPressed: () => _submitBooking(booking, user),
                            )
                          : CustomButton(
                              text: 'Next Step',
                              onPressed: () => _onNext(booking),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 15 : 13,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 16 : 13,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: isTotal ? AppTheme.primaryColor : null,
            ),
          ),
        ],
      ),
    );
  }
}
