import 'package:flutter/material.dart';

class CreatorAnalyticsPage extends StatelessWidget {
  const CreatorAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Creator Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _AnalyticsHeader(),
          SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _MetricCard(label: 'Total views', value: '0')),
              SizedBox(width: 12),
              Expanded(child: _MetricCard(label: 'Followers', value: '0')),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _MetricCard(label: 'Engagement', value: '0%')),
              SizedBox(width: 12),
              Expanded(child: _MetricCard(label: 'Watch time', value: '0h')),
            ],
          ),
          SizedBox(height: 22),
          _EmptyPanel(
            title: 'Performance insights',
            message: 'Publish content to unlock cross-platform analytics for posts, videos, music, and events.',
          ),
        ],
      ),
    );
  }
}

class _AnalyticsHeader extends StatelessWidget {
  const _AnalyticsHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('One audience. Every format.', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
          SizedBox(height: 7),
          Text('Track reach, engagement, retention, and growth across your creator activity.', style: TextStyle(color: Colors.white70, height: 1.35)),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9E7EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(Icons.insights_rounded, size: 42, color: Color(0xFF7C3AED)),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, height: 1.4)),
        ],
      ),
    );
  }
}
