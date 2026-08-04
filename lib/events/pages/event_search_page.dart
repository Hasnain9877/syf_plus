import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/event_api_service.dart';
import 'event_detail_page.dart';

const _purple = Color(0xff6C2CF5);

class EventSearchPage extends StatefulWidget {
  const EventSearchPage({super.key, this.initialSort});
  final String? initialSort;
  @override
  State<EventSearchPage> createState() => _EventSearchPageState();
}

class _EventSearchPageState extends State<EventSearchPage> {
  final _api = EventApiService();
  final _search = TextEditingController();
  String _category = 'All';
  String _sort = 'Recommended';
  RangeValues _price = const RangeValues(0, 200);
  double _distance = 25;
  DateTimeRange? _dates;
  List<String> _categories = const ['All'];
  Future<List<EventModel>>? _future;

  @override
  void initState() {
    super.initState();
    if (widget.initialSort != null) _sort = 'Recommended';
    _future = _api.events();
    _api.categories().then((value) { if (mounted) setState(() => _categories = ['All', ...value.where((e) => e != 'All')]); });
  }

  void _run() => setState(() => _future = _api.events(query: _search.text.trim(), category: _category == 'All' ? null : _category));

  Future<void> _pickDates() async {
    final picked = await showDateRangePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now().add(const Duration(days: 730)));
    if (picked != null) setState(() => _dates = picked);
  }

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Search & Filters', style: TextStyle(fontWeight: FontWeight.w900))),
    body: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 10), child: TextField(controller: _search, onSubmitted: (_) => _run(), decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search events, artists, venues...', suffixIcon: IconButton(onPressed: _run, icon: const Icon(Icons.arrow_forward)), filled: true, fillColor: const Color(0xffF5F5F8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)))),
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        Row(children: [FilledButton.tonalIcon(onPressed: () {}, icon: const Icon(Icons.tune, size: 18), label: const Text('Filters')), const Spacer(), TextButton(onPressed: () => setState(() { _category='All'; _price=const RangeValues(0,200); _distance=25; _dates=null; }), child: const Text('Clear all'))]),
        const _Label('Date'),
        Row(children: [Expanded(child: _DateBox(label: 'From', value: _dates?.start, onTap: _pickDates)), const SizedBox(width: 10), Expanded(child: _DateBox(label: 'To', value: _dates?.end, onTap: _pickDates))]),
        const SizedBox(height: 18),
        const _Label('Category'),
        Wrap(spacing: 8, runSpacing: 8, children: _categories.map((c) => ChoiceChip(label: Text(c), selected: _category == c, onSelected: (_) => setState(() => _category = c), selectedColor: _purple.withOpacity(.15), side: BorderSide.none)).toList()),
        const SizedBox(height: 18),
        const _Label('Price Range'),
        Row(children: [Text('\$${_price.start.toStringAsFixed(0)}'), const Spacer(), Text('\$${_price.end.toStringAsFixed(0)}+')]),
        RangeSlider(values: _price, min: 0, max: 200, activeColor: _purple, onChanged: (v) => setState(() => _price = v)),
        const _Label('Distance'),
        Row(children: [const Icon(Icons.near_me_outlined, size: 18), const SizedBox(width: 6), const Text('Near me'), const Spacer(), Text('${_distance.toStringAsFixed(0)} miles')]),
        Slider(value: _distance, min: 1, max: 100, activeColor: _purple, onChanged: (v) => setState(() => _distance = v)),
        const _Label('Sort By'),
        SegmentedButton<String>(segments: const [ButtonSegment(value: 'Recommended', label: Text('Recommended')), ButtonSegment(value: 'Date', label: Text('Date')), ButtonSegment(value: 'Price', label: Text('Price'))], selected: {_sort}, onSelectionChanged: (value) => setState(() => _sort = value.first)),
        const SizedBox(height: 16),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: _purple, minimumSize: const Size.fromHeight(50)), onPressed: _run, child: const Text('Show Results')),
        const SizedBox(height: 18),
        FutureBuilder<List<EventModel>>(future: _future, builder: (_, s) {
          if (s.connectionState == ConnectionState.waiting) return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
          final rows = s.data ?? const <EventModel>[];
          return Column(children: rows.map((e) => Card(child: ListTile(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailPage(event: e))), leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 56, height: 56, child: e.coverUrl.isEmpty ? Container(color: _purple.withOpacity(.1), child: const Icon(Icons.event, color: _purple)) : Image.network(e.coverUrl, fit: BoxFit.cover))), title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Text('${e.city} • ${e.category}'), trailing: const Icon(Icons.chevron_right)))).toList());
        }),
      ])),
    ]),
  );
}

class _Label extends StatelessWidget { const _Label(this.text); final String text; @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 9, top: 4), child: Text(text, style: const TextStyle(fontWeight: FontWeight.w900))); }
class _DateBox extends StatelessWidget { const _DateBox({required this.label, required this.value, required this.onTap}); final String label; final DateTime? value; final VoidCallback onTap; @override Widget build(BuildContext context) => InkWell(onTap: onTap, child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(border: Border.all(color: const Color(0xffE6E6EC)), borderRadius: BorderRadius.circular(12)), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)), Text(value == null ? 'Select date' : '${value!.month}/${value!.day}/${value!.year}', style: const TextStyle(fontWeight: FontWeight.w700))])), const Icon(Icons.calendar_today_outlined, size: 18)]))); }
