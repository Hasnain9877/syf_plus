import 'remittance_withdraw_page.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/remittance_provider.dart';

class RemittanceWalletPage extends StatelessWidget {
  const RemittanceWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RemittanceProvider>();
    return Scaffold(
      backgroundColor: const Color(0xfff7f8fc),
      appBar: AppBar(
        backgroundColor: const Color(0xfff7f8fc),
        foregroundColor: Colors.black,
        title: const Text('SYF Remittance Wallet'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'This wallet is separate from creator earnings and the main app balance.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 18),
          ...p.wallets.map(
            (w) => Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff4f46e5), Color(0xff7c3aed)],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    w.currency,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    w.available.toStringAsFixed(2),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Reserved ${w.reserved.toStringAsFixed(2)} · '
                    'Pending ${w.pending.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RemittanceWithdrawPage(wallet: w),
                      ),
                    ),
                    child: const Text('Withdraw'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
