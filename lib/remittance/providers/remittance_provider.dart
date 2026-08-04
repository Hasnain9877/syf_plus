import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/remittance_models.dart';
import '../services/remittance_api_service.dart';

class RemittanceProvider extends ChangeNotifier {
  RemittanceProvider({RemittanceApiService? api})
    : api = api ?? RemittanceApiService();

  final RemittanceApiService api;

  List<RemittanceCorridor> corridors = [];
  List<RemittanceRecipient> recipients = [];
  List<RemittanceWallet> wallets = [];
  List<RemittanceTransfer> transfers = [];
  RemittanceCorridor? selectedCorridor;
  RemittanceRecipient? selectedRecipient;
  RemittanceQuote? quote;
  List<RemittanceCountryMethod> destinationMethods = [];
  RemittanceCountryMethod? selectedDestinationMethod;
  bool loading = false;
  String? error;
  Timer? _debounce;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final data = await api.bootstrap();
      corridors = (data['corridors'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => RemittanceCorridor.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      recipients = (data['recipients'] as List? ?? const [])
          .whereType<Map>()
          .map(
            (e) => RemittanceRecipient.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
      wallets = (data['wallets'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => RemittanceWallet.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      transfers = await api.history();
      selectedCorridor ??= corridors.isEmpty ? null : corridors.first;
    } catch (_) {
      error = 'Unable to load Send Money.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> selectCorridor(RemittanceCorridor value) async {
    selectedCorridor = value;
    quote = null;
    selectedDestinationMethod = null;
    destinationMethods = await api.countryMethods(
      countryIso: value.receiveCountryIso,
      forUse: 'receive',
    );
    if (destinationMethods.isNotEmpty) {
      selectedDestinationMethod = destinationMethods.first;
    }
    notifyListeners();
  }

  void selectDestinationMethod(RemittanceCountryMethod value) {
    selectedDestinationMethod = value;
    notifyListeners();
  }

  void selectRecipient(RemittanceRecipient value) {
    selectedRecipient = value;
    notifyListeners();
  }

  void quoteAmount(double amount) {
    _debounce?.cancel();
    if (amount <= 0 || selectedCorridor == null) {
      quote = null;
      notifyListeners();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 450), () async {
      try {
        quote = await api.quote(selectedCorridor!.id, amount);
      } catch (_) {
        quote = null;
      }
      notifyListeners();
    });
  }

  void addRecipient(RemittanceRecipient recipient) {
    recipients.insert(0, recipient);
    notifyListeners();
  }

  Future<RemittanceTransfer> createTransfer(
    String fundingMethod,
    String sourceOfFunds,
    String purposeOfSending,
  ) {
    final currentQuote = quote;
    final recipient = selectedRecipient;
    final corridor = selectedCorridor;
    if (currentQuote == null || recipient == null || corridor == null) {
      throw StateError('Transfer information is incomplete.');
    }
    return api.createTransfer(
      recipientId: recipient.id,
      corridorId: corridor.id,
      amount: currentQuote.sendAmount,
      fundingMethod: fundingMethod,
      sourceOfFunds: sourceOfFunds,
      purposeOfSending: purposeOfSending,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
