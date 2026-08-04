class CountryLocalization {
  final String iso2;
  final String countryName;
  final String currencyCode;
  final String currencySymbol;
  final String timezone;
  final double usdExchangeRate;

  const CountryLocalization({
    required this.iso2,
    required this.countryName,
    required this.currencyCode,
    required this.currencySymbol,
    required this.timezone,
    required this.usdExchangeRate,
  });

  factory CountryLocalization.fromJson(Map<String, dynamic> json) {
    return CountryLocalization(
      iso2: (json['iso2'] ?? '').toString(),
      countryName: (json['country_name'] ?? '').toString(),
      currencyCode: (json['currency_code'] ?? 'USD').toString(),
      currencySymbol: (json['currency_symbol'] ?? r'$').toString(),
      timezone: (json['timezone'] ?? 'UTC').toString(),
      usdExchangeRate:
          double.tryParse('${json['usd_exchange_rate'] ?? 1}') ?? 1,
    );
  }
}
