import 'package:flutter/material.dart';

import '../../../creator/monetization/creator_monetization_page.dart';
import '../../../pages/paid_verification_page.dart';
import '../widgets/studio_tool_card.dart';
import 'creator_analytics_page.dart';
import 'creator_earnings_page.dart';

class CreatorStudioHomePage extends StatelessWidget {
  const CreatorStudioHomePage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final tools = <_StudioTool>[
      _StudioTool('Monetization', 'Eligibility, revenue tools and creator support', Icons.monetization_on_rounded, const Color(0xFFF59E0B), () => _open(context, const CreatorMonetizationPage())),
      _StudioTool('Analytics', 'Reach, engagement, retention and audience growth', Icons.analytics_rounded, const Color(0xFF2563EB), () => _open(context, const CreatorAnalyticsPage())),
      _StudioTool('Verification', 'Apply for creator and account verification', Icons.verified_rounded, const Color(0xFF06B6D4), () => _open(context, const PaidVerificationPage())),
      _StudioTool('Earnings', 'Revenue breakdowns, balances and payouts', Icons.account_balance_wallet_rounded, const Color(0xFF10B981), () => _open(context, const CreatorEarningsPage())),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(title: const Text('Creator Studio', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF111827), Color(0xFF7C3AED)]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create. Grow. Earn.', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                SizedBox(height: 8),
                Text('Your complete workspace for content, audiences, monetization, verification, and earnings.', style: TextStyle(color: Colors.white70, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tools.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.02,
            ),
            itemBuilder: (_, index) {
              final tool = tools[index];
              return StudioToolCard(title: tool.title, subtitle: tool.subtitle, icon: tool.icon, color: tool.color, onTap: tool.onTap);
            },
          ),
        ],
      ),
    );
  }
}

class _StudioTool {
  const _StudioTool(this.title, this.subtitle, this.icon, this.color, this.onTap);
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}
