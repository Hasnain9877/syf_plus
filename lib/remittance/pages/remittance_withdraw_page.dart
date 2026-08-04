import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/remittance_models.dart';
import '../providers/remittance_provider.dart';

class RemittanceWithdrawPage extends StatefulWidget {
  final RemittanceWallet wallet;

  const RemittanceWithdrawPage({super.key, required this.wallet});

  @override
  State<RemittanceWithdrawPage> createState() => _RemittanceWithdrawPageState();
}

class _RemittanceWithdrawPageState extends State<RemittanceWithdrawPage> {
  final amountController = TextEditingController();
  final destinationController = TextEditingController();

  List<RemittanceCountryMethod> methods = [];
  RemittanceCountryMethod? selectedMethod;
  bool loading = true;
  bool submitting = false;

  @override
  void initState() {
    super.initState();
    loadMethods();
  }

  Future<void> loadMethods() async {
    try {
      methods = await context.read<RemittanceProvider>().api.withdrawalOptions(
        currency: widget.wallet.currency,
      );
      if (methods.isNotEmpty) selectedMethod = methods.first;
    } finally {
      loading = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> submit() async {
    final amount = double.tryParse(amountController.text.trim());
    if (amount == null ||
        amount <= 0 ||
        selectedMethod == null ||
        destinationController.text.trim().isEmpty) {
      return;
    }

    setState(() => submitting = true);

    try {
      final method = selectedMethod!;
      final destination = <String, dynamic>{
        'method_name': method.name,
        'method_type': method.methodType,
        if (method.methodType == 'mobile_money')
          'mobile_number': destinationController.text.trim(),
        if (method.methodType == 'bank_transfer')
          'bank_account_number': destinationController.text.trim(),
        if (method.methodType == 'cash_pickup')
          'pickup_details': destinationController.text.trim(),
      };

      final withdrawal = await context.read<RemittanceProvider>().api.withdraw(
        walletId: widget.wallet.id,
        countryMethodId: method.id,
        amount: amount,
        destinationDetails: destination,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Withdrawal ${withdrawal.reference} submitted.'),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Withdrawal could not be submitted.')),
        );
      }
    } finally {
      submitting = false;
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f8fc),
      appBar: AppBar(
        backgroundColor: const Color(0xfff7f8fc),
        foregroundColor: Colors.black,
        title: const Text('Withdraw'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '${widget.wallet.available.toStringAsFixed(2)} ${widget.wallet.currency}',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Text(
                  'Available in your SYF Remittance Wallet',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<RemittanceCountryMethod>(
                  value: selectedMethod,
                  decoration: const InputDecoration(
                    labelText: 'Withdrawal method',
                  ),
                  items: methods
                      .map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(item.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => selectedMethod = value),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: destinationController,
                  decoration: InputDecoration(
                    labelText: selectedMethod?.methodType == 'bank_transfer'
                        ? 'Bank account number'
                        : selectedMethod?.methodType == 'cash_pickup'
                        ? 'Pickup details'
                        : 'Mobile number',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    suffixText: widget.wallet.currency,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: submitting ? null : submit,
                  child: submitting
                      ? const CircularProgressIndicator()
                      : const Text('Submit withdrawal'),
                ),
              ],
            ),
    );
  }
}
