import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../widgets/premium_lottie_widget.dart';
import '../../widgets/animated_illustrations.dart';
import '../../data/repositories/payment_repository.dart';
import '../../models/payment_model.dart';
import '../../models/wallet_model.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/glass_card.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository();
});

final walletProvider = FutureProvider<WalletModel>((ref) {
  final repo = ref.read(paymentRepositoryProvider);
  return repo.getWalletDetails();
});

final gstInvoicesProvider = FutureProvider<List<PaymentModel>>((ref) {
  final repo = ref.read(paymentRepositoryProvider);
  return repo.getGstInvoices();
});

class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({Key? key}) : super(key: key);

  void _showAddMoneyDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Money to Wallet'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount (\$)',
                  prefixText: '\$ ',
                ),
              ),
              const SizedBox(height: 16),
              const Text('Select Payment Gateway:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['UPI Pay', 'Credit Card', 'Net Banking'].map((method) {
                  return ActionChip(
                    label: Text(method),
                    onPressed: () async {
                      final amount = double.tryParse(controller.text) ?? 0.0;
                      if (amount <= 0) return;
                      
                      // Process Recharge
                      final repo = ref.read(paymentRepositoryProvider);
                      final newBalance = await repo.addMoney(amount, method);
                      
                      // Sync user model state
                      ref.read(authProvider.notifier).updateWalletBalance(newBalance);
                      
                      // Refresh providers
                      ref.invalidate(walletProvider);
                      
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Successfully loaded \$$amount via $method!')),
                        );
                      }
                    },
                  );
                }).toList(),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final walletAsync = ref.watch(walletProvider);
    final invoicesAsync = ref.watch(gstInvoicesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MoveX Wallet & Payments'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 100.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wallet balance illustration
              Center(
                child: PremiumLottieWidget(
                  lottieUrl: 'https://assets5.lottiefiles.com/packages/lf20_t27xmqhj.json', // Coins/wallet Lottie
                  width: 140,
                  height: 110,
                  fallback: const WalletIllustration(),
                ),
              ),
              const SizedBox(height: 12),

              // Wallet Balance Card
              GlassCard(
                blur: 15,
                opacity: 0.1,
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                child: Column(
                  children: [
                    const Text(
                      'AVAILABLE BALANCE',
                      style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '\$${user?.walletBalance.toStringAsFixed(2) ?? "0.00"}',
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      text: 'Add Funds',
                      icon: Icons.add_card,
                      gradientColors: [Colors.white24, Colors.white12],
                      onPressed: () => _showAddMoneyDialog(context, ref),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Transaction Statement Section
              const Text(
                'Payment History',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              walletAsync.when(
                data: (wallet) {
                  if (wallet.transactions.isEmpty) {
                    return const Center(child: Text('No transactions found.'));
                  }
                  return Column(
                    children: wallet.transactions.map((tx) {
                      final dateStr = DateFormat('dd MMM, hh:mm a').format(tx.timestamp);
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 8),
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: (tx.isCredit ? AppTheme.successColor : AppTheme.dangerColor).withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              tx.isCredit ? Icons.add : Icons.remove,
                              color: tx.isCredit ? AppTheme.successColor : AppTheme.dangerColor,
                              size: 16,
                            ),
                          ),
                          title: Text(tx.description, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          subtitle: Text(dateStr, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          trailing: Text(
                            '${tx.isCredit ? "+" : "-"}\$${tx.amount}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: tx.isCredit ? AppTheme.successColor : AppTheme.dangerColor,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, __) => Text('Error statement: $e'),
              ),
              const SizedBox(height: 24),

              // GST Invoices Section
              const Text(
                'GST & Tax Invoices',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              invoicesAsync.when(
                data: (invoices) {
                  return Column(
                    children: invoices.map((inv) {
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 8),
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: const Icon(Icons.receipt_long, color: AppTheme.primaryColor),
                          title: Text('Booking Invoice ${inv.bookingId}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          subtitle: Text('GSTIN: ${inv.gstNumber ?? "N/A"} • Amount: \$${inv.amount}', style: const TextStyle(fontSize: 10)),
                          trailing: IconButton(
                            icon: const Icon(Icons.download, color: AppTheme.primaryColor),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Downloading PDF copy of invoice to files...')),
                              );
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const Text('Error loading invoices'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
