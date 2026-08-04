import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'live_backend_provider.dart';

class LiveCreatorDashboardPage extends StatefulWidget {
  const LiveCreatorDashboardPage({super.key});

  @override
  State<LiveCreatorDashboardPage> createState() =>
      _LiveCreatorDashboardPageState();
}

class _LiveCreatorDashboardPageState extends State<LiveCreatorDashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LiveBackendProvider>().loadCreatorDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Creator Dashboard')),
      body: Consumer<LiveBackendProvider>(
        builder: (context, provider, _) {
          if (provider.loading && provider.dashboard == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null && provider.dashboard == null) {
            return _ErrorView(
              message: provider.error!,
              retry: provider.loadCreatorDashboard,
            );
          }
          final data = _payload(provider.dashboard);
          return RefreshIndicator(
            onRefresh: provider.loadCreatorDashboard,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Metric('Sessions', data['sessions']),
                _Metric('Viewer joins', data['viewer_joins']),
                _Metric('Watch seconds', data['watch_seconds']),
                _Metric('Gross revenue', data['gross_revenue']),
                _Metric('Platform fees', data['platform_fees']),
                _Metric('Net earnings', data['net_earnings']),
                _Metric('Pending balance', data['pending_balance']),
                _Metric('Available balance', data['available_balance']),
                _Metric('Paid total', data['paid_total']),
              ],
            ),
          );
        },
      ),
    );
  }
}

Map<String, dynamic> _payload(Map<String, dynamic>? response) {
  final data = response?['data'];
  return data is Map ? Map<String, dynamic>.from(data) : const {};
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label;
  final dynamic value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text('${value ?? 0}',
            style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.retry});
  final String message;
  final Future<void> Function() retry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: retry, child: const Text('Retry')),
        ]),
      ),
    );
  }
}
