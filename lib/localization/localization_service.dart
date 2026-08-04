import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constant.dart';
import '../core/network/api_client.dart';
import '../webservice/apiservice.dart';
import 'localization_model.dart';

class AppLocalizationService {
  AppLocalizationService._();
  static final AppLocalizationService instance = AppLocalizationService._();

  final Dio _dio = ApiClient.instance.dio;
  List<CountryLocalization> countries = const [];
  List<String> timezones = const [];

  String countryIso = 'US';
  String countryName = 'United States';
  String currencyCode = 'USD';
  String currencySymbol = r'$';
  String timezone = 'UTC';
  String locale = 'en';

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    countryIso = prefs.getString('country_iso') ?? _deviceCountryIso();
    countryName = prefs.getString('country_name') ?? countryName;
    currencyCode = prefs.getString('currency_code') ?? currencyCode;
    currencySymbol = prefs.getString('currency_symbol') ?? currencySymbol;
    locale = prefs.getString('locale') ?? _deviceLanguage();

    try {
      timezone =
          prefs.getString('timezone') ??
          (await FlutterTimezone.getLocalTimezone()).toString();
    } catch (_) {
      timezone = prefs.getString('timezone') ?? 'UTC';
    }

    await loadOptions();
    _applyCountryFallback();
    await _save();
  }

  Future<void> loadOptions() async {
    try {
      final response = await _dio.get(
        '${ApiService().baseurl}localization/options',
      );
      final data = Map<String, dynamic>.from(response.data as Map);
      countries = (data['countries'] as List? ?? const [])
          .map(
            (e) => CountryLocalization.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
      timezones = (data['timezones'] as List? ?? const [])
          .map((e) => e.toString())
          .toList();
    } catch (_) {
      countries = const [];
      timezones = const [];
    }
  }

  void _applyCountryFallback() {
    CountryLocalization? match;
    for (final item in countries) {
      if (item.iso2.toUpperCase() == countryIso.toUpperCase()) {
        match = item;
        break;
      }
    }
    if (match != null) {
      countryName = match.countryName;
      currencyCode = match.currencyCode;
      currencySymbol = match.currencySymbol;
      if (timezone == 'UTC' || timezone.isEmpty) timezone = match.timezone;
    }
  }

  Future<void> update({
    required CountryLocalization country,
    required String selectedTimezone,
    String? selectedCurrency,
  }) async {
    countryIso = country.iso2;
    countryName = country.countryName;
    currencyCode = selectedCurrency ?? country.currencyCode;
    currencySymbol = country.currencySymbol;
    timezone = selectedTimezone;
    await _save();

    if (Constant.userID != null && '${Constant.userID}'.isNotEmpty) {
      await _dio.post(
        '${ApiService().baseurl}localization/update',
        data: FormData.fromMap({
          'user_id': Constant.userID,
          'country_iso': countryIso,
          'timezone': timezone,
          'currency_code': currencyCode,
          'locale': locale,
        }),
      );
    }
  }

  double convertFromUsd(num amount) {
    CountryLocalization? match;
    for (final item in countries) {
      if (item.currencyCode == currencyCode) {
        match = item;
        break;
      }
    }
    return amount.toDouble() * (match?.usdExchangeRate ?? 1);
  }

  String money(num usdAmount) {
    final amount = convertFromUsd(usdAmount);
    return '$currencySymbol${amount.toStringAsFixed(2)}';
  }

  Map<String, dynamic> registrationFields() => {
    'country_iso': countryIso,
    'timezone': timezone,
    'locale': locale,
    'currency_code': currencyCode,
  };

  String _deviceCountryIso() {
    final tag = PlatformDispatcher.instance.locale.countryCode;
    return (tag == null || tag.isEmpty) ? 'US' : tag.toUpperCase();
  }

  String _deviceLanguage() =>
      PlatformDispatcher.instance.locale.languageCode.toLowerCase();

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('country_iso', countryIso);
    await prefs.setString('country_name', countryName);
    await prefs.setString('currency_code', currencyCode);
    await prefs.setString('currency_symbol', currencySymbol);
    await prefs.setString('timezone', timezone);
    await prefs.setString('locale', locale);
  }
}
