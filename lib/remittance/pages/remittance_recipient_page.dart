import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/remittance_provider.dart';

class RemittanceRecipientPage extends StatelessWidget {
  final bool selectMode;
  const RemittanceRecipientPage({super.key, this.selectMode = false});

  IconData icon(String method) {
    switch (method) {
      case 'mobile_money':
        return Icons.phone_android;
      case 'cash_pickup':
        return Icons.storefront;
      case 'bank_transfer':
        return Icons.account_balance;
      default:
        return Icons.account_balance_wallet;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RemittanceProvider>();
    return Scaffold(
      backgroundColor: const Color(0xfff7f8fc),
      appBar: AppBar(
        backgroundColor: const Color(0xfff7f8fc),
        foregroundColor: Colors.black,
        title: Text(selectMode ? 'Choose recipient' : 'Recipients'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const _AddRecipientSheet(),
        ),
        label: const Text('Add recipient'),
        icon: const Icon(Icons.person_add_alt_1),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: provider.recipients.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final item = provider.recipients[index];
          return ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            leading: CircleAvatar(child: Icon(icon(item.deliveryMethod))),
            title: Text(
              item.displayName,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              '${item.deliveryMethod.replaceAll('_', ' ')} · ${item.countryIso}',
            ),
            trailing: item.favorite
                ? const Icon(Icons.star, color: Colors.amber)
                : null,
            onTap: selectMode ? () => Navigator.pop(context, item) : null,
          );
        },
      ),
    );
  }
}

class _AddRecipientSheet extends StatefulWidget {
  const _AddRecipientSheet();

  @override
  State<_AddRecipientSheet> createState() => _AddRecipientSheetState();
}

class _AddRecipientSheetState extends State<_AddRecipientSheet> {
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final phone = TextEditingController();
  final account = TextEditingController();
  String method = 'mobile_money';
  String country = 'KE';
  String currency = 'KES';

  Future<void> save() async {
    final provider = context.read<RemittanceProvider>();
    final item = await provider.api.saveRecipient({
      'delivery_method': method,
      'country_iso': country,
      'currency': currency,
      'first_name': firstName.text.trim(),
      'last_name': lastName.text.trim(),
      'phone': phone.text.trim(),
      if (method == 'bank_transfer') 'bank_account_number': account.text.trim(),
    });
    provider.addRecipient(item);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        24,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Text(
              'New recipient',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              value: method,
              items: const [
                DropdownMenuItem(
                  value: 'mobile_money',
                  child: Text('Mobile money'),
                ),
                DropdownMenuItem(
                  value: 'cash_pickup',
                  child: Text('Cash pickup'),
                ),
                DropdownMenuItem(
                  value: 'bank_transfer',
                  child: Text('Bank transfer'),
                ),
                DropdownMenuItem(
                  value: 'syf_wallet',
                  child: Text('SYF account'),
                ),
              ],
              onChanged: (v) => setState(() => method = v!),
              decoration: const InputDecoration(labelText: 'Delivery method'),
            ),
            TextField(
              controller: firstName,
              decoration: const InputDecoration(labelText: 'First name'),
            ),
            TextField(
              controller: lastName,
              decoration: const InputDecoration(labelText: 'Last name'),
            ),
            TextField(
              controller: phone,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            if (method == 'bank_transfer')
              TextField(
                controller: account,
                decoration: const InputDecoration(
                  labelText: 'Bank account number',
                ),
              ),
            const SizedBox(height: 20),
            FilledButton(onPressed: save, child: const Text('Save recipient')),
          ],
        ),
      ),
    );
  }
}
