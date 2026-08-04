/// Public, non-secret Send Money client configuration.
/// Provider credentials must remain blank here and must only be stored in
/// the Laravel server .env file.
class SendMoneyProductionConfig {
  static const bool useProductionBackend = true;
  static const String apiPrefix = 'send-money/';
  static const Duration quoteTimeout = Duration(seconds: 30);
  static const Duration transferStatusPollingInterval = Duration(seconds: 5);
  static const int transferStatusPollingAttempts = 60;

  // These are display/selection identifiers only, not provider secrets.
  static const String mpesa = 'mpesa';
  static const String airtelMoney = 'airtel_money';
  static const String flutterwave = 'flutterwave';
  static const String stripe = 'stripe';
  static const String bank = 'bank';
  static const String cashPickup = 'cash_pickup';
}
