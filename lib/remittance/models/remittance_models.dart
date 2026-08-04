class RemittanceCorridor {
  final int id;
  final String sendCountryIso;
  final String sendCurrency;
  final String receiveCountryIso;
  final String receiveCurrency;
  final double minimumSend;
  final double maximumSend;
  final int estimatedMinutes;

  const RemittanceCorridor({
    required this.id,
    required this.sendCountryIso,
    required this.sendCurrency,
    required this.receiveCountryIso,
    required this.receiveCurrency,
    required this.minimumSend,
    required this.maximumSend,
    required this.estimatedMinutes,
  });

  factory RemittanceCorridor.fromJson(Map<String, dynamic> json) =>
      RemittanceCorridor(
        id: int.tryParse('${json['id'] ?? 0}') ?? 0,
        sendCountryIso: '${json['send_country_iso'] ?? ''}',
        sendCurrency: '${json['send_currency'] ?? ''}',
        receiveCountryIso: '${json['receive_country_iso'] ?? ''}',
        receiveCurrency: '${json['receive_currency'] ?? ''}',
        minimumSend: double.tryParse('${json['minimum_send'] ?? 0}') ?? 0,
        maximumSend: double.tryParse('${json['maximum_send'] ?? 0}') ?? 0,
        estimatedMinutes:
            int.tryParse('${json['estimated_minutes'] ?? 10}') ?? 10,
      );
}

class RemittanceQuote {
  final double sendAmount;
  final String sendCurrency;
  final double exchangeRate;
  final double receiveAmount;
  final String receiveCurrency;
  final double feeAmount;
  final double totalCharge;
  final int estimatedMinutes;

  const RemittanceQuote({
    required this.sendAmount,
    required this.sendCurrency,
    required this.exchangeRate,
    required this.receiveAmount,
    required this.receiveCurrency,
    required this.feeAmount,
    required this.totalCharge,
    required this.estimatedMinutes,
  });

  factory RemittanceQuote.fromJson(Map<String, dynamic> json) =>
      RemittanceQuote(
        sendAmount: double.tryParse('${json['send_amount'] ?? 0}') ?? 0,
        sendCurrency: '${json['send_currency'] ?? ''}',
        exchangeRate: double.tryParse('${json['exchange_rate'] ?? 0}') ?? 0,
        receiveAmount: double.tryParse('${json['receive_amount'] ?? 0}') ?? 0,
        receiveCurrency: '${json['receive_currency'] ?? ''}',
        feeAmount: double.tryParse('${json['fee_amount'] ?? 0}') ?? 0,
        totalCharge: double.tryParse('${json['total_charge'] ?? 0}') ?? 0,
        estimatedMinutes:
            int.tryParse('${json['estimated_minutes'] ?? 10}') ?? 10,
      );
}

class RemittanceRecipient {
  final int id;
  final String deliveryMethod;
  final String countryIso;
  final String currency;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String networkName;
  final String bankName;
  final bool favorite;

  const RemittanceRecipient({
    required this.id,
    required this.deliveryMethod,
    required this.countryIso,
    required this.currency,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.networkName,
    required this.bankName,
    required this.favorite,
  });

  String get displayName => '$firstName $lastName'.trim();

  factory RemittanceRecipient.fromJson(Map<String, dynamic> json) {
    final network = json['network'] is Map
        ? Map<String, dynamic>.from(json['network'])
        : <String, dynamic>{};
    final bank = json['bank'] is Map
        ? Map<String, dynamic>.from(json['bank'])
        : <String, dynamic>{};
    return RemittanceRecipient(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      deliveryMethod: '${json['delivery_method'] ?? ''}',
      countryIso: '${json['country_iso'] ?? ''}',
      currency: '${json['currency'] ?? ''}',
      firstName: '${json['first_name'] ?? ''}',
      lastName: '${json['last_name'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      email: '${json['email'] ?? ''}',
      networkName: '${network['name'] ?? ''}',
      bankName: '${bank['name'] ?? ''}',
      favorite: json['favorite'] == true || json['favorite'] == 1,
    );
  }
}

class RemittanceTransfer {
  final int id;
  final String reference;
  final String deliveryMethod;
  final String status;
  final double sendAmount;
  final String sendCurrency;
  final double receiveAmount;
  final String receiveCurrency;
  final RemittanceRecipient? recipient;
  final DateTime? createdAt;

  const RemittanceTransfer({
    required this.id,
    required this.reference,
    required this.deliveryMethod,
    required this.status,
    required this.sendAmount,
    required this.sendCurrency,
    required this.receiveAmount,
    required this.receiveCurrency,
    required this.recipient,
    required this.createdAt,
  });

  factory RemittanceTransfer.fromJson(Map<String, dynamic> json) =>
      RemittanceTransfer(
        id: int.tryParse('${json['id'] ?? 0}') ?? 0,
        reference: '${json['reference'] ?? ''}',
        deliveryMethod: '${json['delivery_method'] ?? ''}',
        status: '${json['status'] ?? ''}',
        sendAmount: double.tryParse('${json['send_amount'] ?? 0}') ?? 0,
        sendCurrency: '${json['send_currency'] ?? ''}',
        receiveAmount: double.tryParse('${json['receive_amount'] ?? 0}') ?? 0,
        receiveCurrency: '${json['receive_currency'] ?? ''}',
        recipient: json['recipient'] is Map
            ? RemittanceRecipient.fromJson(
                Map<String, dynamic>.from(json['recipient']),
              )
            : null,
        createdAt: DateTime.tryParse('${json['created_at'] ?? ''}'),
      );
}

class RemittanceWallet {
  final int id;
  final String currency;
  final double available;
  final double pending;
  final double reserved;
  final String status;

  const RemittanceWallet({
    required this.id,
    required this.currency,
    required this.available,
    required this.pending,
    required this.reserved,
    required this.status,
  });

  factory RemittanceWallet.fromJson(Map<String, dynamic> json) =>
      RemittanceWallet(
        id: int.tryParse('${json['id'] ?? 0}') ?? 0,
        currency: '${json['currency'] ?? ''}',
        available: double.tryParse('${json['available_balance'] ?? 0}') ?? 0,
        pending: double.tryParse('${json['pending_balance'] ?? 0}') ?? 0,
        reserved: double.tryParse('${json['reserved_balance'] ?? 0}') ?? 0,
        status: '${json['status'] ?? 'active'}',
      );
}

class RemittanceCountryMethod {
  final int id;
  final String countryIso;
  final String methodType;
  final String name;
  final String currency;
  final bool receiveEnabled;
  final bool withdrawEnabled;

  const RemittanceCountryMethod({
    required this.id,
    required this.countryIso,
    required this.methodType,
    required this.name,
    required this.currency,
    required this.receiveEnabled,
    required this.withdrawEnabled,
  });

  factory RemittanceCountryMethod.fromJson(Map<String, dynamic> json) =>
      RemittanceCountryMethod(
        id: int.tryParse('${json['id'] ?? 0}') ?? 0,
        countryIso: '${json['country_iso'] ?? ''}',
        methodType: '${json['method_type'] ?? ''}',
        name: '${json['name'] ?? ''}',
        currency: '${json['currency'] ?? ''}',
        receiveEnabled:
            json['receive_enabled'] == true || json['receive_enabled'] == 1,
        withdrawEnabled:
            json['withdraw_enabled'] == true || json['withdraw_enabled'] == 1,
      );
}

class RemittanceWithdrawal {
  final int id;
  final String reference;
  final double amount;
  final String currency;
  final String status;
  final RemittanceCountryMethod? method;

  const RemittanceWithdrawal({
    required this.id,
    required this.reference,
    required this.amount,
    required this.currency,
    required this.status,
    required this.method,
  });

  factory RemittanceWithdrawal.fromJson(Map<String, dynamic> json) =>
      RemittanceWithdrawal(
        id: int.tryParse('${json['id'] ?? 0}') ?? 0,
        reference: '${json['reference'] ?? ''}',
        amount: double.tryParse('${json['amount'] ?? 0}') ?? 0,
        currency: '${json['currency'] ?? ''}',
        status: '${json['status'] ?? ''}',
        method: json['method'] is Map
            ? RemittanceCountryMethod.fromJson(
                Map<String, dynamic>.from(json['method']),
              )
            : null,
      );
}
