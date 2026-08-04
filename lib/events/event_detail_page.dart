import 'package:flutter/material.dart';
import 'event_api.dart';
import 'event_models.dart';

class EventDetailPage extends StatefulWidget {
  final int id;
  const EventDetailPage({super.key, required this.id});
  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  final api = EventApi();
  SyfEvent? event;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    event = await api.detail(widget.id);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext c) {
    final e = event;
    if (e == null)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(
        title: Text(e.title),
        actions: [
          IconButton(
            onPressed: () => api.save(e.id),
            icon: const Icon(Icons.bookmark_border),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            e.title,
            style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
          ),
          Text('${e.startsAt?.toLocal()} · ${e.timezone}'),
          Text('${e.venue} ${e.city}'),
          const SizedBox(height: 18),
          Text(e.description),
          const SizedBox(height: 20),
          const Text(
            'Tickets',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          ...e.tickets.map(
            (t) => Card(
              child: ListTile(
                title: Text(t.name),
                subtitle: Text('${t.quantity - t.sold} left'),
                trailing: FilledButton(
                  onPressed: () => api.order(e.id, t.id, 1),
                  child: Text(
                    t.price <= 0 ? 'Join free' : '${t.price} ${t.currency}',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
