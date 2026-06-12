import '../../models/payment_model.dart';
import '../../models/wallet_model.dart';

class PaymentRepository {
  double _walletBalance = 250.00;
  final List<WalletTransaction> _transactions = [
    WalletTransaction(
      id: 'tx_101',
      amount: '45.00',
      isCredit: false,
      description: 'Paid for Shifting Order #9021',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
    ),
    WalletTransaction(
      id: 'tx_102',
      amount: '150.00',
      isCredit: true,
      description: 'Added via UPI Gateway',
      timestamp: DateTime.now().subtract(const Duration(days: 4)),
    ),
    WalletTransaction(
      id: 'tx_103',
      amount: '145.00',
      isCredit: true,
      description: 'Refund for cancelled Order #2910',
      timestamp: DateTime.now().subtract(const Duration(days: 7)),
    ),
  ];

  Future<WalletModel> getWalletDetails() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return WalletModel(
      balance: _walletBalance,
      transactions: List.from(_transactions),
    );
  }

  Future<double> addMoney(double amount, String method) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    _walletBalance += amount;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        amount: amount.toStringAsFixed(2),
        isCredit: true,
        description: 'Recharged via $method',
        timestamp: DateTime.now(),
      ),
    );
    return _walletBalance;
  }

  Future<double> deductMoney(double amount, String description) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _walletBalance -= amount;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        amount: amount.toStringAsFixed(2),
        isCredit: false,
        description: description,
        timestamp: DateTime.now(),
      ),
    );
    return _walletBalance;
  }

  Future<List<PaymentModel>> getGstInvoices() async {
    await Future.delayed(const Duration(milliseconds: 700));
    return [
      PaymentModel(
        transactionId: 'TXN-9081-AV',
        bookingId: 'MX-9021',
        amount: '129.99',
        method: 'Wallet',
        status: 'Success',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        invoiceUrl: 'https://pdfobject.com/pdf/sample.pdf',
        gstNumber: '22AAAAA0000A1Z5',
      ),
      PaymentModel(
        transactionId: 'TXN-3810-PL',
        bookingId: 'MX-4091',
        amount: '12.50',
        method: 'UPI',
        status: 'Success',
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
        invoiceUrl: 'https://pdfobject.com/pdf/sample.pdf',
        gstNumber: '22AAAAA0000A1Z5',
      ),
    ];
  }
}
