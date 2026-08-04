import 'package:flutter/material.dart';

import '../../../creator/monetization/creator_monetization_page.dart';

class CreatorEarningsPage extends StatelessWidget {
  const CreatorEarningsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Creator Earnings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF059669), Color(0xFF0F766E)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Available balance', style: TextStyle(color: Colors.white70)),
                SizedBox(height: 7),
                Text('0.00', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
                SizedBox(height: 5),
                Text('Your eligible creator earnings will appear here.', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const _EarningTile(icon: Icons.play_circle_outline_rounded, title: 'Video revenue', value: '0.00'),
          const _EarningTile(icon: Icons.library_music_outlined, title: 'Music revenue', value: '0.00'),
          const _EarningTile(icon: Icons.event_outlined, title: 'Event revenue', value: '0.00'),
          const _EarningTile(icon: Icons.card_giftcard_rounded, title: 'Gifts and support', value: '0.00'),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreatorMonetizationPage()),
            ),
            icon: const Icon(Icons.settings_rounded),
            label: const Text('Manage monetization'),
          ),
        ],
      ),
    );
  }
}

class _EarningTile extends StatelessWidget {
  const _EarningTile({required this.icon, required this.title, required this.value});
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
    );
  }
}
