import 'dart:async';
import 'package:flutter/material.dart';
import '../services/remittance_api_service.dart';

const _navy = Color(0xFF1B0833);
const _navy2 = Color(0xFF2B1248);
const _pink = Color(0xFFEF2A86);
const _bg = Color(0xFFF7F7FA);
const _green = Color(0xFF28A745);

class RemittanceHomePage extends StatefulWidget {
  const RemittanceHomePage({super.key});

  @override
  State<RemittanceHomePage> createState() => _RemittanceHomePageGateState();
}

class _RemittanceHomePageGateState extends State<RemittanceHomePage> {
  late Future<Map<String, dynamic>> _settings;

  @override
  void initState() {
    super.initState();
    _settings = RemittanceApiService().bootstrap();
  }

  Future<void> _retry() async {
    setState(() => _settings = RemittanceApiService().bootstrap());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _settings,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: _bg,
            body: Center(child: CircularProgressIndicator(color: _pink)),
          );
        }

        if (snapshot.hasError) {
          return _SendMoneyLoadError(onRetry: _retry);
        }

        final maintenance = snapshot.data?['maintenance'];
        final config = maintenance is Map
            ? Map<String, dynamic>.from(maintenance)
            : <String, dynamic>{};
        final enabled = config['enabled'] == true || config['enabled'] == 1 || config['enabled'] == '1';

        if (enabled) {
          return SendMoneyMaintenancePage(
            title: (config['title'] ?? 'Coming Soon').toString(),
            message: (config['message'] ?? 'Send Money is currently under maintenance. We are working to make it available soon.').toString(),
            buttonText: (config['button_text'] ?? 'Back to Main App').toString(),
            imageUrl: (config['image_url'] ?? '').toString(),
          );
        }
        return const _SendMoneyMainPage();
      },
    );
  }
}

class _SendMoneyMainPage extends StatefulWidget {
  const _SendMoneyMainPage();
  @override
  State<_SendMoneyMainPage> createState() => _SendMoneyMainPageState();
}

class _SendMoneyMainPageState extends State<_SendMoneyMainPage> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [_navy2, _navy]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
            ),
            child: Column(children: [
              Row(children: [
                const Text('SYF PLUS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22)),
                const Spacer(),
                IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded, color: Colors.white)),
              ]),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white.withOpacity(.08), borderRadius: BorderRadius.circular(16)),
                child: const Row(children: [
                  Icon(Icons.send_rounded, color: _pink),
                  SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Send Money', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                    Text('Fast • Secure • Affordable', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ])
                ]),
              )
            ]),
          ),
          Container(
            color: Colors.white,
            child: Row(children: [
              _tab('Send', 0), _tab('History', 1),
            ]),
          ),
          Expanded(child: tab == 0 ? const _SendHomeBody() : const TransferHistoryPage()),
        ]),
      ),
      bottomNavigationBar: _bottomBar(context, 1),
    );
  }

  Widget _tab(String label, int index) => Expanded(
    child: InkWell(
      onTap: () => setState(() => tab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tab == index ? _pink : Colors.transparent, width: 2))),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, color: tab == index ? _pink : Colors.black87)),
      ),
    ),
  );
}

class SendMoneyMaintenancePage extends StatelessWidget {
  const SendMoneyMaintenancePage({
    super.key,
    required this.title,
    required this.message,
    required this.buttonText,
    required this.imageUrl,
  });

  final String title;
  final String message;
  final String buttonText;
  final String imageUrl;

  void _back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _navy2,
        foregroundColor: Colors.white,
        leading: IconButton(
          tooltip: buttonText,
          onPressed: () => _back(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Send Money', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 10))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (imageUrl.trim().isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.network(
                        imageUrl,
                        width: 150,
                        height: 150,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const _MaintenanceIcon(),
                      ),
                    )
                  else
                    const _MaintenanceIcon(),
                  const SizedBox(height: 28),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _navy, fontSize: 27, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF6F6A78), fontSize: 15, height: 1.55),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _back(context),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: Text(buttonText, style: const TextStyle(fontWeight: FontWeight.w800)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _pink,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MaintenanceIcon extends StatelessWidget {
  const _MaintenanceIcon();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      height: 132,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [_navy2, _navy]),
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.send_rounded, size: 58, color: Colors.white),
          Positioned(right: 19, bottom: 20, child: CircleAvatar(radius: 20, backgroundColor: _pink, child: Icon(Icons.schedule_rounded, color: Colors.white, size: 23))),
        ],
      ),
    );
  }
}

class _SendMoneyLoadError extends StatelessWidget {
  const _SendMoneyLoadError({required this.onRetry});
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _navy2,
        foregroundColor: Colors.white,
        leading: IconButton(onPressed: () => Navigator.of(context).maybePop(), icon: const Icon(Icons.arrow_back_rounded)),
        title: const Text('Send Money', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_rounded, color: _pink, size: 64),
            const SizedBox(height: 18),
            const Text('Unable to load Send Money', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _navy)),
            const SizedBox(height: 10),
            const Text('Check your connection and try again.', textAlign: TextAlign.center),
            const SizedBox(height: 22),
            ElevatedButton(onPressed: onRetry, style: ElevatedButton.styleFrom(backgroundColor: _pink, foregroundColor: Colors.white), child: const Text('Try Again')),
          ]),
        ),
      ),
    );
  }
}

class _SendHomeBody extends StatelessWidget {
  const _SendHomeBody();
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(18), children: [
      const _MoneyBox(label: 'You Send', flag: '🇺🇸', currency: 'USD', amount: '500.00', balance: 'Balance: \$1,250.50'),
      const SizedBox(height: 18),
      const _MoneyBox(label: 'They Receive', flag: '🇰🇪', currency: 'KES', amount: '64,850.00'),
      const SizedBox(height: 22),
      const _DetailRow('Exchange Rate', '1 USD = 129.70 KES'),
      const _DetailRow('Transfer Fee', 'Free', valueColor: _green),
      const _DetailRow('Total to Pay', '\$500.00', bold: true),
      const SizedBox(height: 24),
      _PrimaryButton('Send Money', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChooseDestinationPage()))),
    ]);
  }
}

class ChooseDestinationPage extends StatelessWidget {
  const ChooseDestinationPage({super.key});
  @override
  Widget build(BuildContext context) {
    final countries = [
      ('🇰🇪','Kenya','M-Pesa, Airtel Money, Banks'),
      ('🇺🇬','Uganda','MTN, Airtel Money, Banks'),
      ('🇹🇿','Tanzania','M-Pesa, Airtel Money, Banks'),
      ('🇷🇼','Rwanda','MTN, Airtel Money'),
      ('🇬🇭','Ghana','Mobile Money, Banks'),
    ];
    return _FlowScaffold(title: 'Choose Destination', body: ListView(padding: const EdgeInsets.all(18), children: [
      const _SearchField(hint: 'Search country'),
      const SizedBox(height: 24),
      const Text('Popular Countries', style: TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      ...countries.map((c) => ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 3),
        leading: Text(c.$1, style: const TextStyle(fontSize: 27)),
        title: Text(c.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(c.$3, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EnterAmountPage())),
      )),
      const SizedBox(height: 12),
      Center(child: TextButton(onPressed: () {}, child: const Text('View all countries  ›', style: TextStyle(color: _navy, fontWeight: FontWeight.w700)))),
    ]));
  }
}

class EnterAmountPage extends StatelessWidget {
  const EnterAmountPage({super.key});
  @override
  Widget build(BuildContext context) => _FlowScaffold(title: 'Enter Amount', body: ListView(padding: const EdgeInsets.all(18), children: [
    const _MoneyBox(label: 'You Send', flag: '🇺🇸', currency: 'USD', amount: '500.00'),
    const SizedBox(height: 18),
    const _MoneyBox(label: 'They Receive', flag: '🇰🇪', currency: 'KES', amount: '64,850.00'),
    const SizedBox(height: 22),
    const _DetailRow('Exchange Rate', '1 USD = 129.70 KES'),
    const _DetailRow('Transfer Fee', 'Free', valueColor: _green),
    const _DetailRow('Total to Pay', '\$500.00', bold: true),
    const SizedBox(height: 14),
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFF0EDFC), borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.info_outline, color: Color(0xFF5563B7)), SizedBox(width: 10), Text('Delivery Time\nWithin minutes', style: TextStyle(fontWeight: FontWeight.w700))])),
    const SizedBox(height: 28),
    _PrimaryButton('Continue', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SelectRecipientPage()))),
  ]));
}

class SelectRecipientPage extends StatelessWidget {
  const SelectRecipientPage({super.key});
  @override
  Widget build(BuildContext context) {
    final recipients = [
      ('John Mwangi','+254 712 345 678','M-Pesa'), ('Mary Wanjiku','+254 723 456 789','Airtel Money'), ('Daniel Otieno','+254 700 111 222','Bank'),
      ('Peter Odhiambo','+254 745 222 333','M-Pesa'), ('Grace Achieng','+254 780 555 111','Airtel Money'),
    ];
    return _FlowScaffold(title: 'Select Recipient', body: ListView(padding: const EdgeInsets.all(18), children: [
      const _SearchField(hint: 'Search recipient'),
      const SizedBox(height: 18),
      const Text('Saved Recipients', style: TextStyle(fontWeight: FontWeight.w800)),
      ...recipients.take(3).map((r) => _RecipientTile(r.$1, r.$2, r.$3, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecipientDetailsPage())))),
      const SizedBox(height: 10),
      const Text('Recent', style: TextStyle(fontWeight: FontWeight.w800)),
      ...recipients.skip(3).map((r) => _RecipientTile(r.$1, r.$2, r.$3, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecipientDetailsPage())))),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(foregroundColor: _pink, side: const BorderSide(color: Color(0xFFF6B3D2)), padding: const EdgeInsets.all(16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddRecipientPage())),
        icon: const Icon(Icons.person_add_alt_1_outlined), label: const Text('Add New Recipient', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    ]));
  }
}

class RecipientDetailsPage extends StatelessWidget {
  const RecipientDetailsPage({super.key});
  @override
  Widget build(BuildContext context) => _FlowScaffold(title: 'Recipient Details', body: ListView(padding: const EdgeInsets.all(18), children: [
    const _DropdownLike('🇰🇪  M-Pesa'),
    const SizedBox(height: 18),
    const _LabeledField('Full Name', 'John Mwangi'),
    const _LabeledField('Phone Number', '+254 712 345 678', suffix: Icons.person_outline),
    const _LabeledField('Relationship (Optional)', 'Friend'),
    Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFEAF8ED), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFC5EBCB))), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.check, color: _green), SizedBox(width: 8), Expanded(child: Text('This number is registered with M-Pesa\nName: JOHN MWANGI', style: TextStyle(fontSize: 12)))])),
    const SizedBox(height: 30),
    _PrimaryButton('Save Recipient', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DeliveryMethodPage()))),
  ]));
}

class DeliveryMethodPage extends StatefulWidget {
  const DeliveryMethodPage({super.key});
  @override State<DeliveryMethodPage> createState() => _DeliveryMethodPageState();
}
class _DeliveryMethodPageState extends State<DeliveryMethodPage> {
  int selected = 0;
  final methods = const [
    ('M-Pesa','Instant transfer to M-Pesa wallet',Icons.phone_android), ('Airtel Money','Instant transfer to Airtel Money',Icons.send_to_mobile),
    ('Bank Account','Transfer to bank account',Icons.account_balance), ('Cash Pickup','Recipient picks up cash',Icons.payments_outlined), ('SYF PLUS Wallet','Transfer to SYF PLUS user',Icons.account_balance_wallet_outlined),
  ];
  @override Widget build(BuildContext context) => _FlowScaffold(title: 'Delivery Method', body: ListView(padding: const EdgeInsets.all(18), children: [
    const Text('How would you like to send?', style: TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 12),
    ...List.generate(methods.length, (i) => _ChoiceTile(icon: methods[i].$3, title: methods[i].$1, subtitle: methods[i].$2, selected: selected == i, onTap: () => setState(() => selected = i))),
    const SizedBox(height: 20), _PrimaryButton('Continue', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodPage()))),
  ]));
}

class PaymentMethodPage extends StatefulWidget { const PaymentMethodPage({super.key}); @override State<PaymentMethodPage> createState() => _PaymentMethodPageState(); }
class _PaymentMethodPageState extends State<PaymentMethodPage> {
  int selected = 0;
  final methods = const [
    ('SYF PLUS Wallet','Balance: \$1,250.50',Icons.account_balance_wallet), ('Debit / Credit Card','Visa, Mastercard',Icons.credit_card), ('M-Pesa (Kenya)','Pay using M-Pesa',Icons.phone_android), ('Airtel Money','Pay using Airtel Money',Icons.send_to_mobile), ('Bank Transfer','Transfer from your bank',Icons.account_balance),
  ];
  @override Widget build(BuildContext context) => _FlowScaffold(title: 'Payment Method', body: ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(14), decoration: _card(), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('You Pay', style: TextStyle(fontSize: 12, color: Colors.black54)), Text('\$500.00', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18))])),
    const SizedBox(height: 18), const Text('Choose Payment Method', style: TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 8),
    ...List.generate(methods.length, (i) => _ChoiceTile(icon: methods[i].$3, title: methods[i].$1, subtitle: methods[i].$2, selected: selected == i, onTap: () => setState(() => selected = i))),
    const SizedBox(height: 20), _PrimaryButton('Continue', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReviewTransferPage()))),
  ]));
}

class ReviewTransferPage extends StatelessWidget {
  const ReviewTransferPage({super.key});
  @override Widget build(BuildContext context) => _FlowScaffold(title: 'Review Transfer', body: ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(16), decoration: _card(), child: const Column(children: [
      _DetailRow('🇺🇸  You Send', '\$500.00', bold: true), _DetailRow('🇰🇪  They Receive', '64,850.00 KES', bold: true), Divider(),
      _DetailRow('Exchange Rate', '1 USD = 129.70 KES'), _DetailRow('Transfer Fee', 'Free', valueColor: _green), _DetailRow('Total to Pay', '\$500.00', bold: true),
    ])),
    const SizedBox(height: 18),
    Container(padding: const EdgeInsets.all(16), decoration: _card(), child: const Column(children: [
      _DetailRow('Recipient', 'John Mwangi', bold: true), _DetailRow('Phone Number', '+254 712 345 678'), _DetailRow('Delivery Method', 'M-Pesa'), _DetailRow('Payment Method', 'SYF PLUS Wallet'), _DetailRow('Estimated Delivery', 'Within minutes', bold: true),
    ])),
    const SizedBox(height: 12), const Text('By continuing, you agree to our Terms & Conditions', style: TextStyle(fontSize: 12, color: Colors.black54)),
    const SizedBox(height: 22), _PrimaryButton('Confirm Transfer', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ConfirmPinPage()))),
  ]));
}

class ConfirmPinPage extends StatefulWidget { const ConfirmPinPage({super.key}); @override State<ConfirmPinPage> createState() => _ConfirmPinPageState(); }
class _ConfirmPinPageState extends State<ConfirmPinPage> {
  String pin = '';
  void press(String value) {
    setState(() { if (value == 'x') { if (pin.isNotEmpty) pin = pin.substring(0, pin.length - 1); } else if (pin.length < 6) pin += value; });
    if (pin.length == 6) Future.delayed(const Duration(milliseconds: 250), () { if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const TransferProcessingPage())); });
  }
  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: _navy,
    appBar: AppBar(backgroundColor: _navy, foregroundColor: Colors.white, elevation: 0, title: const Text('Confirm Transfer', style: TextStyle(fontWeight: FontWeight.w700))),
    body: Column(children: [
      Expanded(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
        const SizedBox(height: 26), const Icon(Icons.shield_outlined, color: _pink, size: 82), const SizedBox(height: 24),
        const Text('Enter your 6-digit PIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 19)), const Text('to confirm this transfer', style: TextStyle(color: Colors.white70)), const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(6, (i) => Container(margin: const EdgeInsets.symmetric(horizontal: 5), width: 26, height: 30, decoration: BoxDecoration(border: Border.all(color: Colors.white30), borderRadius: BorderRadius.circular(5), color: i < pin.length ? _pink : Colors.transparent)))),
        const SizedBox(height: 18), TextButton(onPressed: () {}, child: const Text('Forgot PIN?', style: TextStyle(color: _pink))),
      ]))),
      Container(color: const Color(0xFF29163F), padding: const EdgeInsets.fromLTRB(34, 10, 34, 24), child: Column(children: [
        for (final row in [['1','2','3'],['4','5','6'],['7','8','9'],['','0','x']]) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: row.map((n) => SizedBox(width: 64, height: 62, child: n.isEmpty ? const SizedBox() : TextButton(onPressed: () => press(n), child: n == 'x' ? const Icon(Icons.backspace_outlined, color: Colors.white) : Text(n, style: const TextStyle(color: Colors.white, fontSize: 25)) ))).toList()),
      ])),
    ]),
  );
}

class TransferProcessingPage extends StatefulWidget { const TransferProcessingPage({super.key}); @override State<TransferProcessingPage> createState() => _TransferProcessingPageState(); }
class _TransferProcessingPageState extends State<TransferProcessingPage> {
  int step = 0; Timer? timer;
  @override void initState() { super.initState(); timer = Timer.periodic(const Duration(milliseconds: 850), (t) { if (!mounted) return; if (step < 4) { setState(() => step++); } else { t.cancel(); Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const TransferSuccessPage())); } }); }
  @override void dispose() { timer?.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final labels = ['Payment Received','Processing Transfer','Sending to Provider','Recipient Receiving','Completed'];
    return Scaffold(backgroundColor: _navy, body: SafeArea(child: Padding(padding: const EdgeInsets.all(26), child: Column(children: [
      const SizedBox(height: 55), Container(width: 132, height: 132, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white24, width: 2)), child: const Icon(Icons.send_rounded, color: Colors.white, size: 58)),
      const SizedBox(height: 28), const Text('Your transfer is\nbeing processed', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8), const Text('Please do not close the app\nor press back.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)), const SizedBox(height: 38),
      ...List.generate(labels.length, (i) => Row(children: [Column(children: [Icon(i <= step ? Icons.check_circle : Icons.radio_button_unchecked, color: i <= step ? _green : Colors.white38), if (i < labels.length - 1) Container(width: 2, height: 35, color: i < step ? _green : Colors.white24)]), const SizedBox(width: 12), Padding(padding: const EdgeInsets.only(bottom: 34), child: Text(labels[i], style: TextStyle(color: i <= step ? Colors.white : Colors.white54, fontWeight: FontWeight.w600))) ])),
    ]))));
  }
}

class TransferSuccessPage extends StatelessWidget {
  const TransferSuccessPage({super.key});
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: _navy, body: SafeArea(child: Column(children: [
    Expanded(flex: 4, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 95, height: 95, decoration: const BoxDecoration(color: _green, shape: BoxShape.circle), child: const Icon(Icons.check, color: Colors.white, size: 62)), const SizedBox(height: 18),
      const Text('Transfer Successful!', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)), const SizedBox(height: 6), const Text('Your money has been sent\nsuccessfully.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
    ])),
    Expanded(flex: 6, child: Container(width: double.infinity, padding: const EdgeInsets.all(22), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))), child: Column(children: [
      const _DetailRow('Reference No.', 'SYFPLUS123456789'), const _DetailRow('Recipient', 'John Mwangi'), const _DetailRow('Amount Sent', '\$500.00'), const _DetailRow('Amount Received', '64,850.00 KES'), const _DetailRow('Delivery Method', 'M-Pesa'), const _DetailRow('Date & Time', '22 May 2025, 10:45 AM'),
      const Spacer(), SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferDetailsPage())), style: OutlinedButton.styleFrom(foregroundColor: _navy, side: const BorderSide(color: _navy), padding: const EdgeInsets.all(15)), child: const Text('View Receipt'))), const SizedBox(height: 10),
      _PrimaryButton('Done', () => Navigator.popUntil(context, (route) => route.isFirst)),
    ])))
  ])));
}

class TransferDetailsPage extends StatelessWidget {
  const TransferDetailsPage({super.key});
  @override Widget build(BuildContext context) {
    final events = [('Payment Received','22 May 2025, 10:45 AM'),('Processing Transfer','22 May 2025, 10:45 AM'),('Sending to Provider','22 May 2025, 10:46 AM'),('Recipient Receiving','22 May 2025, 10:47 AM'),('Completed','22 May 2025, 10:48 AM')];
    return _FlowScaffold(title: 'Transfer Details', body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(16), decoration: _card(), child: const Column(children: [
        _DetailRow('Reference No.', 'SYFPLUS123456789'), SizedBox(height: 8), Align(alignment: Alignment.centerLeft, child: Chip(label: Text('✓  Completed', style: TextStyle(color: _green)), backgroundColor: Color(0xFFEAF8ED))),
      ])), const SizedBox(height: 20),
      ...List.generate(events.length, (i) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Column(children: [const Icon(Icons.check_circle, color: _green, size: 22), if (i < events.length - 1) Container(height: 48, width: 2, color: const Color(0xFFBEE7C5))]), const SizedBox(width: 12), Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(events[i].$1, style: const TextStyle(fontWeight: FontWeight.w700)), Text(events[i].$2, style: const TextStyle(fontSize: 12, color: Colors.black54))]))) ])),
      const SizedBox(height: 12), OutlinedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReceiptPage())), style: OutlinedButton.styleFrom(foregroundColor: _navy, padding: const EdgeInsets.all(15)), child: const Text('Download Receipt')), const SizedBox(height: 10), OutlinedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChooseDestinationPage())), style: OutlinedButton.styleFrom(foregroundColor: _navy, padding: const EdgeInsets.all(15)), child: const Text('Repeat Transfer')),
    ]));
  }
}

class ReceiptPage extends StatelessWidget {
  const ReceiptPage({super.key});
  @override Widget build(BuildContext context) => _FlowScaffold(title: '', actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.download_outlined, color: Colors.white))], body: ListView(padding: const EdgeInsets.all(24), children: [
    const Center(child: Text('SYF PLUS', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 25, color: _navy))), const SizedBox(height: 5), const Center(child: Text('Money Transfer Receipt', style: TextStyle(fontWeight: FontWeight.w700))), const SizedBox(height: 4), const Center(child: Text('Completed', style: TextStyle(color: _green, fontWeight: FontWeight.w700))), const SizedBox(height: 30),
    const _DetailRow('Reference No.', 'SYFPLUS123456789'), const _DetailRow('Date & Time', '22 May 2025, 10:48 AM'), const Divider(height: 28), const _DetailRow('Sender', 'Steve Rogers'), const _DetailRow('You Sent', '\$500.00 USD'), const _DetailRow('Exchange Rate', '1 USD = 129.70 KES'), const _DetailRow('Transfer Fee', 'Free'), const _DetailRow('Recipient Receives', '64,850.00 KES'), const Divider(height: 28), const _DetailRow('Recipient', 'John Mwangi'), const _DetailRow('Method', 'M-Pesa'), const SizedBox(height: 32),
    const Center(child: Text('Thank you for using SYF PLUS\nWe are here for you!', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45))),
  ]));
}

class TransferHistoryPage extends StatelessWidget {
  const TransferHistoryPage({super.key});
  @override Widget build(BuildContext context) {
    final rows = [('John Mwangi','64,850.00 KES','22 May 2025','Completed'),('Mary Wanjiku','25,940.00 KES','20 May 2025','Completed'),('Daniel Otieno','12,970.00 KES','18 May 2025','Completed'),('Peter Odhiambo','64,850.00 KES','15 May 2025','Failed'),('Grace Achieng','39,450.00 KES','10 May 2025','Completed')];
    return ListView(padding: const EdgeInsets.all(18), children: [
      const _SearchField(hint: 'Search transactions'), const SizedBox(height: 12),
      ...rows.map((r) => ListTile(contentPadding: const EdgeInsets.symmetric(vertical: 4), leading: CircleAvatar(backgroundColor: const Color(0xFFEDE7F2), child: Text(r.$1.substring(0,1))), title: Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(r.$3), Text(r.$4, style: TextStyle(color: r.$4 == 'Failed' ? Colors.red : _green, fontSize: 11))]), trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w700)), const Text('\$500.00', style: TextStyle(fontSize: 12))]), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferDetailsPage())))),
    ]);
  }
}

class AddRecipientPage extends StatelessWidget {
  const AddRecipientPage({super.key});
  @override Widget build(BuildContext context) => _FlowScaffold(title: 'Add New Recipient', body: ListView(padding: const EdgeInsets.all(18), children: [
    const _LabeledField('Full Name', 'Enter full name'), const _LabeledField('Country', 'Kenya', suffix: Icons.keyboard_arrow_down), const _LabeledField('Phone Number', '+254 7XX XXX XXX', suffix: Icons.person_outline), const _LabeledField('Delivery Method', 'Select method', suffix: Icons.keyboard_arrow_down), const _LabeledField('Relationship (Optional)', 'e.g. Family, Friend'), const SizedBox(height: 30),
    _PrimaryButton('Save Recipient', () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RecipientDetailsPage()))),
  ]));
}

class _FlowScaffold extends StatelessWidget {
  final String title; final Widget body; final List<Widget>? actions;
  const _FlowScaffold({required this.title, required this.body, this.actions});
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: _bg, appBar: AppBar(backgroundColor: _navy, foregroundColor: Colors.white, elevation: 0, title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)), actions: actions), body: SafeArea(child: body));
}

class _MoneyBox extends StatelessWidget {
  final String label, flag, currency, amount; final String? balance;
  const _MoneyBox({required this.label, required this.flag, required this.currency, required this.amount, this.balance});
  @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)), const SizedBox(height: 7),
    Container(padding: const EdgeInsets.all(14), decoration: _card(), child: Column(children: [Row(children: [Text(flag, style: const TextStyle(fontSize: 25)), const SizedBox(width: 8), Text(currency, style: const TextStyle(fontWeight: FontWeight.w800)), const Icon(Icons.keyboard_arrow_down, size: 18), const Spacer(), Text(amount, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18))]), if (balance != null) Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(top: 6), child: Text(balance!, style: const TextStyle(color: Colors.black45, fontSize: 11))))])),
  ]);
}

class _DetailRow extends StatelessWidget {
  final String label, value; final bool bold; final Color? valueColor;
  const _DetailRow(this.label, this.value, {this.bold = false, this.valueColor});
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w500, fontSize: 13))), const SizedBox(width: 12), Flexible(child: Text(value, textAlign: TextAlign.right, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: valueColor, fontSize: 13)))]));
}

class _SearchField extends StatelessWidget { final String hint; const _SearchField({required this.hint}); @override Widget build(BuildContext context) => TextField(decoration: InputDecoration(prefixIcon: const Icon(Icons.search, size: 20), hintText: hint, filled: true, fillColor: const Color(0xFFF0F0F4), border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(10)), contentPadding: const EdgeInsets.symmetric(vertical: 12))); }

class _RecipientTile extends StatelessWidget {
  final String name, phone, method; final VoidCallback onTap;
  const _RecipientTile(this.name, this.phone, this.method, this.onTap);
  @override Widget build(BuildContext context) => ListTile(contentPadding: const EdgeInsets.symmetric(vertical: 2), leading: CircleAvatar(backgroundColor: const Color(0xFFEDE7F2), child: Text(name[0])), title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(phone), trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: method == 'Airtel Money' ? const Color(0xFFFFEEF3) : const Color(0xFFEAF8ED), borderRadius: BorderRadius.circular(20)), child: Text(method, style: TextStyle(fontSize: 11, color: method == 'Airtel Money' ? Colors.red : _green))), onTap: onTap);
}

class _ChoiceTile extends StatelessWidget {
  final IconData icon; final String title, subtitle; final bool selected; final VoidCallback onTap;
  const _ChoiceTile({required this.icon, required this.title, required this.subtitle, required this.selected, required this.onTap});
  @override Widget build(BuildContext context) => InkWell(onTap: onTap, child: Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: selected ? _pink : const Color(0xFFE4E4E8))), child: Row(children: [Container(width: 36, height: 36, decoration: BoxDecoration(color: const Color(0xFFF1ECF6), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: _navy, size: 21)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54))])), Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked, color: selected ? _pink : Colors.black26)])));
}

class _LabeledField extends StatelessWidget {
  final String label, value; final IconData? suffix;
  const _LabeledField(this.label, this.value, {this.suffix});
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)), const SizedBox(height: 7), TextField(controller: TextEditingController(text: value), decoration: InputDecoration(suffixIcon: suffix == null ? null : Icon(suffix), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE3E3E7))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE3E3E7)))))]));
}

class _DropdownLike extends StatelessWidget { final String text; const _DropdownLike(this.text); @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(15), decoration: _card(), child: Row(children: [Text(text, style: const TextStyle(fontWeight: FontWeight.w700)), const Spacer(), const Icon(Icons.keyboard_arrow_down)])); }

Widget _PrimaryButton(String label, VoidCallback onPressed) => SizedBox(width: double.infinity, child: ElevatedButton(onPressed: onPressed, style: ElevatedButton.styleFrom(backgroundColor: _pink, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9))), child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800))));

BoxDecoration _card() => BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11), border: Border.all(color: const Color(0xFFE5E5E9)), boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))]);

Widget _bottomBar(BuildContext context, int selected) => BottomNavigationBar(type: BottomNavigationBarType.fixed, currentIndex: selected, selectedItemColor: _pink, unselectedItemColor: Colors.black54, items: const [BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.send_outlined), label: 'Send'), BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Wallet'), BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'), BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile')]);
