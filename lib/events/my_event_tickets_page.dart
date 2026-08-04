import 'package:flutter/material.dart';
import 'event_api.dart';

class MyEventTicketsPage extends StatefulWidget {
  const MyEventTicketsPage({super.key});
  @override
  State<MyEventTicketsPage> createState() => _MyEventTicketsPageState();
}

class _MyEventTicketsPageState extends State<MyEventTicketsPage> {
  final api = EventApi();
  List<Map<String, dynamic>> rows = [];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    rows = await api.myTickets();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('My Tickets')),
    body: ListView.builder(
      itemCount: rows.length,
      itemBuilder: (_, i) => ListTile(
        leading: const Icon(Icons.qr_code),
        title: Text('${rows[i]['ticket_code'] ?? ''}'),
        subtitle: Text('${rows[i]['status'] ?? ''}'),
      ),
    ),
  );
}
