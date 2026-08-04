import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'creator_monetization_service.dart';

class CreatorMonetizationPage extends StatefulWidget {
  const CreatorMonetizationPage({super.key});

  @override
  State<CreatorMonetizationPage> createState() =>
      _CreatorMonetizationPageState();
}

class _CreatorMonetizationPageState extends State<CreatorMonetizationPage> {
  final _service = CreatorMonetizationService();
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() async => _service.dashboard();
  void _reload() => setState(() => _future = _load());

  double _number(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  bool _bool(Map<String, dynamic> data, String key) =>
      data[key] == true || data[key] == 1 || data[key] == '1';

  Future<void> _apply() async {
    final legalName = TextEditingController();
    final country = TextEditingController();
    final message = TextEditingController();
    final submit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apply for monetization'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: legalName,
                decoration: const InputDecoration(labelText: 'Legal name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: country,
                decoration: const InputDecoration(labelText: 'Country'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: message,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Tell us about your content',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Submit application'),
          ),
        ],
      ),
    );
    if (submit != true) return;
    try {
      await _service.applyForMonetization(
        legalName: legalName.text.trim(),
        country: country.text.trim(),
        message: message.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Application submitted for admin review.'),
        ),
      );
      _reload();
    } on DioException catch (error) {
      if (!mounted) return;
      final body = error.response?.data;
      final messageText = body is Map ? body['message']?.toString() : null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(messageText ?? 'Application could not be submitted.'),
        ),
      );
    }
  }

  Future<void> _withdraw(Map<String, dynamic> data) async {
    final available = _number(data, 'available_balance');
    final amountController = TextEditingController(
      text: available.toStringAsFixed(2),
    );
    final detailsController = TextEditingController();
    String method = 'bank';

    final request = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Request withdrawal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: r'$ ',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: method,
                  decoration: const InputDecoration(labelText: 'Payout method'),
                  items: const [
                    DropdownMenuItem(
                      value: 'bank',
                      child: Text('Bank account'),
                    ),
                    DropdownMenuItem(
                      value: 'mobile_money',
                      child: Text('Mobile money'),
                    ),
                    DropdownMenuItem(value: 'paypal', child: Text('PayPal')),
                    DropdownMenuItem(value: 'syfpay', child: Text('SYF Pay')),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => method = value ?? 'bank'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: detailsController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Account, phone or payout details',
                    hintText: 'Enter the details needed to receive payment',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text.trim());
                if (amount == null ||
                    amount <= 0 ||
                    detailsController.text.trim().isEmpty) {
                  return;
                }
                Navigator.pop(context, {
                  'amount': amount,
                  'method': method,
                  'details': detailsController.text.trim(),
                });
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );

    amountController.dispose();
    detailsController.dispose();
    if (request == null) return;

    try {
      await _service.requestWithdrawal(
        amount: request['amount'] as double,
        method: request['method'] as String,
        payoutDetails: {'details': request['details'], 'creator_name': ''},
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Withdrawal request submitted.')),
      );
      _reload();
    } on DioException catch (error) {
      if (!mounted) return;
      final body = error.response?.data;
      final text = body is Map ? body['message']?.toString() : null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text ?? 'Withdrawal request failed.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        title: const Text(
          'Creator Monetization',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return _ErrorState(onRetry: _reload);
          final data = snapshot.data ?? <String, dynamic>{};
          final approved = _bool(data, 'monetization_enabled');
          if (!approved)
            return _EligibilityView(
              data: data,
              onApply: _apply,
              onRefresh: _reload,
            );

          final transactions = (data['transactions'] as List? ?? const [])
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ApprovedBanner(
                  manuallyApproved: _bool(data, 'manually_approved'),
                ),
                const SizedBox(height: 14),
                _BalanceCard(
                  total: _number(data, 'total_earnings'),
                  available: _number(data, 'available_balance'),
                  onWithdraw: () => _withdraw(data),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.25,
                  children: [
                    _MetricCard(
                      title: 'Tips',
                      value: _number(data, 'tips_earnings'),
                      icon: Icons.bolt_rounded,
                      color: const Color(0xFFFF8A00),
                    ),
                    _MetricCard(
                      title: 'Donations',
                      value: _number(data, 'donation_earnings'),
                      icon: Icons.volunteer_activism_rounded,
                      color: const Color(0xFFEC4899),
                    ),
                    _MetricCard(
                      title: 'Premium content',
                      value: _number(data, 'premium_earnings'),
                      icon: Icons.workspace_premium_rounded,
                      color: const Color(0xFF7C3AED),
                    ),
                    _MetricCard(
                      title: 'Pending',
                      value: _number(data, 'pending_balance'),
                      icon: Icons.schedule_rounded,
                      color: const Color(0xFF0EA5E9),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _SectionCard(
                  title: 'Revenue sharing',
                  child: const Text(
                    'SYF Plus keeps 45% platform commission. You receive 55% of each confirmed tip, donation, or premium-content sale.',
                    style: TextStyle(fontWeight: FontWeight.w700, height: 1.45),
                  ),
                ),
                const SizedBox(height: 18),
                _SectionCard(
                  title: 'Recent revenue',
                  child: transactions.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 18),
                          child: Center(
                            child: Text(
                              'No earnings yet.',
                              style: TextStyle(color: Colors.black45),
                            ),
                          ),
                        )
                      : Column(
                          children: transactions
                              .take(12)
                              .map((item) => _TransactionTile(item: item))
                              .toList(),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EligibilityView extends StatelessWidget {
  const _EligibilityView({
    required this.data,
    required this.onApply,
    required this.onRefresh,
  });
  final Map<String, dynamic> data;
  final VoidCallback onApply;
  final VoidCallback onRefresh;

  int _int(String key) => (data[key] is num)
      ? (data[key] as num).round()
      : int.tryParse(data[key]?.toString() ?? '') ?? 0;
  double _progress(String key) =>
      ((data[key] is num
              ? (data[key] as num).toDouble()
              : double.tryParse(data[key]?.toString() ?? '') ?? 0))
          .clamp(0, 1);

  @override
  Widget build(BuildContext context) {
    final followers = _int('followers');
    final likes = _int('total_likes');
    final requiredFollowers = _int('required_followers');
    final requiredLikes = _int('required_total_likes');
    final meets = data['meets_requirements'] == true;
    final status = data['application_status']?.toString() ?? 'not_applied';
    final pending = status == 'pending';
    final rejected = status == 'rejected';
    final suspended = status == 'suspended';
    final adminNote = data['admin_note']?.toString() ?? '';

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF0B87), Color(0xFF7C3AED)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.verified_rounded, color: Colors.white, size: 38),
                SizedBox(height: 14),
                Text(
                  'SYF Creator Partner Program',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Reach the eligibility milestones, apply, and pass admin review before earning from tips, donations, and premium content.',
                  style: TextStyle(color: Colors.white70, height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _RequirementCard(
            title: 'Followers',
            current: followers,
            required: requiredFollowers,
            progress: _progress('followers_progress'),
            icon: Icons.people_alt_rounded,
          ),
          const SizedBox(height: 12),
          _RequirementCard(
            title: 'Total account likes',
            current: likes,
            required: requiredLikes,
            progress: _progress('likes_progress'),
            icon: Icons.favorite_rounded,
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFEAE8EE)),
            ),
            child: Column(
              children: [
                Icon(
                  pending
                      ? Icons.hourglass_top_rounded
                      : (rejected || suspended)
                      ? Icons.info_outline_rounded
                      : meets
                      ? Icons.task_alt_rounded
                      : Icons.lock_outline_rounded,
                  size: 42,
                  color: pending
                      ? Colors.orange
                      : meets
                      ? const Color(0xFF16A34A)
                      : Colors.grey,
                ),
                const SizedBox(height: 12),
                Text(
                  pending
                      ? 'Application under review'
                      : suspended
                      ? 'Monetization suspended'
                      : rejected
                      ? 'Application needs attention'
                      : meets
                      ? 'You are eligible to apply'
                      : 'Keep growing your account',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  pending
                      ? 'The SYF Plus admin team will review your account and content compliance.'
                      : suspended
                      ? (adminNote.isNotEmpty
                            ? adminNote
                            : 'Your monetization access has been suspended by the admin.')
                      : rejected
                      ? (adminNote.isNotEmpty
                            ? adminNote
                            : 'You may apply again after addressing the admin feedback and continuing to meet the requirements.')
                      : meets
                      ? 'Submit your application for admin approval. Eligibility does not guarantee approval.'
                      : 'The Apply button unlocks after both milestones are reached.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54, height: 1.4),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: meets && !pending && !suspended ? onApply : null,
                    icon: const Icon(Icons.send_rounded),
                    label: Text(
                      rejected
                          ? 'Apply again'
                          : pending
                          ? 'Application submitted'
                          : 'Apply for monetization',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequirementCard extends StatelessWidget {
  const _RequirementCard({
    required this.title,
    required this.current,
    required this.required,
    required this.progress,
    required this.icon,
  });
  final String title;
  final int current;
  final int required;
  final double progress;
  final IconData icon;
  String _format(int n) {
    if (n >= 1000000)
      return '${(n / 1000000).toStringAsFixed(n % 1000000 == 0 ? 0 : 1)}M';
    if (n >= 1000)
      return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1)}K';
    return '$n';
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFEAE8EE)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFFFE5F3),
              child: Icon(icon, color: const Color(0xFFFF0B87)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
            Text(
              '${_format(current)} / ${_format(required)}',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 9,
            backgroundColor: const Color(0xFFECEAF0),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${(progress * 100).clamp(0, 100).toStringAsFixed(1)}% complete',
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    ),
  );
}

class _ApprovedBanner extends StatelessWidget {
  const _ApprovedBanner({required this.manuallyApproved});
  final bool manuallyApproved;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF9EF),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFBCE8CC)),
    ),
    child: Row(
      children: [
        const Icon(Icons.verified_rounded, color: Color(0xFF16A34A)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            manuallyApproved
                ? 'Monetization granted by admin — your earning tools are active.'
                : 'Monetization approved — your earning tools are active.',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF166534),
            ),
          ),
        ),
      ],
    ),
  );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.total,
    required this.available,
    required this.onWithdraw,
  });
  final double total;
  final double available;
  final VoidCallback onWithdraw;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFFFF0B87), Color(0xFF7C3AED)],
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Total creator revenue',
          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          '\$${total.toStringAsFixed(2)}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 34,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                'Available: \$${available.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            FilledButton(
              onPressed: available > 0 ? onWithdraw : null,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF7C3AED),
              ),
              child: const Text('Withdraw'),
            ),
          ],
        ),
      ],
    ),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String title;
  final double value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFEAE8EE)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color),
        const Spacer(),
        Text(
          '\$${value.toStringAsFixed(2)}',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        Text(
          title,
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    ),
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFEAE8EE)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.item});
  final Map<String, dynamic> item;
  @override
  Widget build(BuildContext context) {
    final amount =
        double.tryParse(
          (item['creator_net'] ?? item['creator_amount'] ?? item['amount'])
                  ?.toString() ??
              '',
        ) ??
        0;
    final type = item['type']?.toString() ?? 'earning';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFFFE5F3),
        child: Icon(
          type == 'tip'
              ? Icons.bolt_rounded
              : type == 'donation'
              ? Icons.favorite_rounded
              : Icons.workspace_premium_rounded,
          color: const Color(0xFFFF0B87),
        ),
      ),
      title: Text(
        type.replaceAll('_', ' ').toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
      ),
      subtitle: Text(item['created_at']?.toString() ?? ''),
      trailing: Text(
        '+\$${amount.toStringAsFixed(2)}',
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: Color(0xFF16A34A),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.account_balance_wallet_outlined,
            size: 70,
            color: Colors.grey,
          ),
          const SizedBox(height: 14),
          const Text(
            'Monetization API is not connected yet',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}
