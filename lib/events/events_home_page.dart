import 'package:flutter/material.dart';
import 'event_api.dart';
import 'event_models.dart';
import 'event_detail_page.dart';
import 'my_event_tickets_page.dart';

class EventsHomePage extends StatefulWidget {
  const EventsHomePage({super.key});
  @override
  State<EventsHomePage> createState() => _EventsHomePageState();
}

class _EventsHomePageState extends State<EventsHomePage> {
  final api = EventApi();
  List<SyfEvent> featured = [], upcoming = [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final d = await api.home();
    featured = (d['featured'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => SyfEvent.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final p = d['upcoming'];
    final raw = p is Map ? p['data'] : p;
    upcoming = (raw as List? ?? const [])
        .whereType<Map>()
        .map((e) => SyfEvent.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    loading = false;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    backgroundColor: const Color(0xfff6f7fb),
    appBar: AppBar(
      title: const Text('Events'),
      actions: [
        IconButton(
          onPressed: () => Navigator.push(
            c,
            MaterialPageRoute(builder: (_) => const MyEventTicketsPage()),
          ),
          icon: const Icon(Icons.confirmation_number_outlined),
        ),
      ],
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Discover events',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 18),
              ...upcoming.map(
                (e) => Card(
                  child: ListTile(
                    onTap: () => Navigator.push(
                      c,
                      MaterialPageRoute(
                        builder: (_) => EventDetailPage(id: e.id),
                      ),
                    ),
                    leading: const CircleAvatar(child: Icon(Icons.event)),
                    title: Text(
                      e.title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      '${e.city} · ${e.startsAt?.toLocal().toString().substring(0, 16) ?? ''}',
                    ),
                  ),
                ),
              ),
            ],
          ),
  );
}
