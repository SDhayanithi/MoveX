class PaymentModel {
  final String transactionId;
  final String bookingId;
  final String amount;
  final String method; // e.g. Wallet, UPI, Card, NetBanking
  final String status; // e.g. Success, Pending, Failed, Refunded
  final DateTime timestamp;
  final String? invoiceUrl;
  final String? gstNumber;

  PaymentModel({
    required this.transactionId,
    required this.bookingId,
    required this.amount,
    required this.method,
    required this.status,
    required this.timestamp,
    this.invoiceUrl,
    this.gstNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'transactionId': transactionId,
      'bookingId': bookingId,
      'amount': amount,
      'method': method,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'invoiceUrl': invoiceUrl,
      'gstNumber': gstNumber,
    };
  }

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      transactionId: json['transactionId'] ?? '',
      bookingId: json['bookingId'] ?? '',
      amount: json['amount'] ?? '0.00',
      method: json['method'] ?? 'Wallet',
      status: json['status'] ?? 'Success',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      invoiceUrl: json['invoiceUrl'],
      gstNumber: json['gstNumber'],
    );
  }
}
