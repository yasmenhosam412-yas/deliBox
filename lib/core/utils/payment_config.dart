/// Payment details shown to customers who pay by wallet transfer.
class PaymentConfig {
  /// Number customers transfer the order amount to.
  static const String walletNumber = '+20 12 05179358';

  /// Wallet provider name shown next to the number.
  static const String walletName = 'فودافون كاش';

  /// Values sent to the API as `payment_method`.
  static const String cash = 'cash_on_delivery';
  static const String wallet = 'vodafone_cash';
}
