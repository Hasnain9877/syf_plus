import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'live_backend_provider.dart';
import 'live_backend_service.dart';

class LiveNotificationInboxPage extends StatefulWidget {
  const LiveNotificationInboxPage({super.key});

  @override
  State<LiveNotificationInboxPage> createState() =>
      _LiveNotificationInboxPageState();
}

class _LiveNotificationInboxPageState extends State<LiveNotificationInboxPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LiveBackendProvider>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              await LiveBackendService().markAllNotificationsRead({});
              if (mounted) {
                context.read<LiveBackendProvider>().loadNotifications();
              }
            },
            child: const Text('Read all'),
          ),
        ],
      ),
      body: Consumer<LiveBackendProvider>(
        builder: (context, provider, _) {
          if (provider.loading && provider.notificationData == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final root = provider.notificationData?['data'];
          final data = root is Map ? Map<String, dynamic>.from(root) : <String, dynamic>{};
          final page = data['notifications'];
          final items = page is Map && page['data'] is List
              ? List<dynamic>.from(page['data'])
              : <dynamic>[];
          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: provider.loadNotifications,
              child: ListView(children: const [
                SizedBox(height: 180),
                Center(child: Text('No live notifications')),
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: provider.loadNotifications,
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = Map<String, dynamic>.from(items[index] as Map);
                return ListTile(
                  title: Text('${item['title'] ?? 'Live notification'}'),
                  subtitle: Text('${item['message'] ?? ''}'),
                  trailing: item['read_at'] == null
                      ? const Icon(Icons.circle, size: 10)
                      : null,
                  onTap: () async {
                    await LiveBackendService().markNotificationRead({
                      'notification_id': item['id'],
                    });
                    if (mounted) provider.loadNotifications();
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
