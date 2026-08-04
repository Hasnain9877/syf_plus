import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/remittance_provider.dart';

class RemittanceHistoryPage extends StatefulWidget {
  final String? successReference;
  const RemittanceHistoryPage({super.key, this.successReference});

  @override
  State<RemittanceHistoryPage> createState() => _RemittanceHistoryPageState();
}

class _RemittanceHistoryPageState extends State<RemittanceHistoryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<RemittanceProvider>().load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RemittanceProvider>();
    return Scaffold(
      backgroundColor: const Color(0xfff7f8fc),
      appBar: AppBar(
        backgroundColor: const Color(0xfff7f8fc),
        foregroundColor: Colors.black,
        title: const Text('Transfers'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (widget.successReference != null)
            Container(
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xffdcfce7),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                'Transfer ${widget.successReference} was submitted.',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ...p.transfers.map(
            (t) => Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.north_east)),
                title: Text(
                  t.recipient?.displayName ?? t.reference,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${t.sendAmount.toStringAsFixed(2)} ${t.sendCurrency} → '
                  '${t.receiveAmount.toStringAsFixed(2)} ${t.receiveCurrency}',
                ),
                trailing: Text(
                  t.status.replaceAll('_', ' '),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
