import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/event_banner.dart';
import '../models/event_model.dart';
import '../services/event_api_service.dart';
import 'event_calendar_page.dart';
import 'event_detail_page.dart';
import 'event_notifications_page.dart';
import 'event_location_map_page.dart';
import 'event_search_page.dart';
import 'my_tickets_page.dart';
import 'organizer_studio_page.dart';
import 'saved_events_page.dart';

const _purple = Color(0xff6C2CF5);
const _surface = Color(0xffF7F7FA);

class EventsHomePage extends StatefulWidget {
  const EventsHomePage({super.key});

  @override
  State<EventsHomePage> createState() => _EventsHomePageState();
}

class _EventsHomePageState extends State<EventsHomePage> {
  final EventApiService api = EventApiService();
  final PageController _bannerController = PageController(viewportFraction: .94);
  late Future<List<EventModel>> _eventsFuture;
  List<EventBanner> _banners = const [];
  List<String> _categories = const ['All'];
  int _bannerIndex = 0;
  String _selectedCategory = 'All';
  EventLocationSelection? _location;

  @override
  void initState() {
    super.initState();
    _eventsFuture = api.events();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    final results = await Future.wait([api.banners(), api.categories()]);
    if (!mounted) return;
    setState(() {
      _banners = results[0] as List<EventBanner>;
      final loaded = results[1] as List<String>;
      _categories = ['All', ...loaded.where((e) => e != 'All')];
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _eventsFuture = api.events(
        category: _selectedCategory == 'All' ? null : _selectedCategory,
        latitude: _location?.latitude,
        longitude: _location?.longitude,
        radiusKm: _location?.radiusKm,
      );
    });
    await _eventsFuture;
  }

  void _selectCategory(String value) {
    setState(() {
      _selectedCategory = value;
      _eventsFuture = api.events(
        category: value == 'All' ? null : value,
        latitude: _location?.latitude,
        longitude: _location?.longitude,
        radiusKm: _location?.radiusKm,
      );
    });
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        titleSpacing: 18,
        title: const Text('Discover', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            tooltip: 'Calendar',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventCalendarPage())),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventNotificationsPage())),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<EventModel>>(
          future: _eventsFuture,
          builder: (context, snapshot) {
            final events = snapshot.data ?? const <EventModel>[];
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                _SearchBox(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventSearchPage())),
                ),
                const SizedBox(height: 12),
                _LocationRow(
                  label: _location?.label ?? 'Near you',
                  onTap: _openLocationMap,
                ),
                const SizedBox(height: 18),
                if (_banners.isNotEmpty) ...[
                  SizedBox(
                    height: 190,
                    child: PageView.builder(
                      controller: _bannerController,
                      itemCount: _banners.length,
                      onPageChanged: (i) => setState(() => _bannerIndex = i),
                      itemBuilder: (_, i) => _HeroBanner(banner: _banners[i]),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_banners.length, (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: i == _bannerIndex ? 18 : 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(color: i == _bannerIndex ? _purple : Colors.black12, borderRadius: BorderRadius.circular(10)),
                    )),
                  ),
                  const SizedBox(height: 20),
                ],
                _SectionHeader(title: 'Categories', action: 'See all', onTap: () {}),
                const SizedBox(height: 12),
                SizedBox(
                  height: 82,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (_, i) => _CategoryItem(
                      label: _categories[i],
                      selected: _selectedCategory == _categories[i],
                      onTap: () => _selectCategory(_categories[i]),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _SectionHeader(title: 'Trending Events', action: 'See all', onTap: () => _openSearch(context, sort: 'recommended')),
                const SizedBox(height: 12),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const _HorizontalSkeleton()
                else if (snapshot.hasError)
                  _FriendlyError(onRetry: _refresh)
                else
                  SizedBox(
                    height: 218,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: events.take(6).length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _TrendingCard(event: events[i]),
                    ),
                  ),
                const SizedBox(height: 24),
                _SectionHeader(title: 'Upcoming Events', action: 'View calendar', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventCalendarPage()))),
                const SizedBox(height: 12),
                if (snapshot.connectionState == ConnectionState.waiting)
                  ...List.generate(4, (_) => const _ListSkeleton())
                else if (!snapshot.hasError && events.isEmpty)
                  const _EmptyEvents()
                else
                  ...events.map((event) => _UpcomingCard(event: event)),
                const SizedBox(height: 18),
                _OrganizerCallout(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrganizerStudioPage())),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) Navigator.push(context, MaterialPageRoute(builder: (_) => const EventSearchPage()));
          if (index == 2) Navigator.push(context, MaterialPageRoute(builder: (_) => const MyTicketsPage()));
          if (index == 3) Navigator.push(context, MaterialPageRoute(builder: (_) => const SavedEventsPage()));
          if (index == 4) Navigator.push(context, MaterialPageRoute(builder: (_) => const OrganizerStudioPage()));
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.confirmation_number_outlined), label: 'Tickets'),
          NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Saved'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }


  Future<void> _openLocationMap() async {
    final selected = await Navigator.push<EventLocationSelection>(
      context,
      MaterialPageRoute(
        builder: (_) => EventLocationMapPage(
          initialLatitude: _location?.latitude,
          initialLongitude: _location?.longitude,
          initialRadiusKm: _location?.radiusKm ?? 25,
        ),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _location = selected;
      _eventsFuture = api.events(
        category: _selectedCategory == 'All' ? null : _selectedCategory,
        latitude: selected.latitude,
        longitude: selected.longitude,
        radiusKm: selected.radiusKm,
      );
    });
  }

  void _openSearch(BuildContext context, {String? sort}) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => EventSearchPage(initialSort: sort)));
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        child: Row(children: [Icon(Icons.search, size: 25), SizedBox(width: 12), Expanded(child: Text('Search events, artists, venues...', style: TextStyle(color: Colors.black54))), Icon(Icons.tune_rounded)]),
      ),
    ),
  );
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.location_on_outlined, size: 20),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700))),
          const Icon(Icons.keyboard_arrow_down),
          const Spacer(),
          const Text('Change', style: TextStyle(color: _purple, fontWeight: FontWeight.w800)),
        ],
      ),
    ),
  );
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.banner});
  final EventBanner banner;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(fit: StackFit.expand, children: [
        Image.network(banner.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xff391076), Color(0xff8B2CF5)])))),
        Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87]))),
        Positioned(left: 18, right: 18, bottom: 16, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(banner.title.isEmpty ? 'Featured Event' : banner.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
          if (banner.subtitle.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(banner.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70))),
          const SizedBox(height: 10),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: _purple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16)), onPressed: () {}, child: Text(banner.buttonText.isEmpty ? 'Book Now' : banner.buttonText)),
        ])),
      ]),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.action, required this.onTap});
  final String title, action;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900))), TextButton(onPressed: onTap, child: Text(action))]);
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  IconData get icon {
    final l = label.toLowerCase();
    if (l.contains('music')) return Icons.music_note_rounded;
    if (l.contains('sport')) return Icons.sports_soccer_rounded;
    if (l.contains('art')) return Icons.palette_outlined;
    if (l.contains('food')) return Icons.restaurant_rounded;
    if (l.contains('business')) return Icons.business_center_outlined;
    if (l.contains('night')) return Icons.nightlife_rounded;
    return Icons.grid_view_rounded;
  }
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: SizedBox(width: 64, child: Column(children: [
      AnimatedContainer(duration: const Duration(milliseconds: 180), width: 48, height: 48, decoration: BoxDecoration(color: selected ? _purple : _purple.withOpacity(.09), shape: BoxShape.circle), child: Icon(icon, color: selected ? Colors.white : _purple)),
      const SizedBox(height: 7),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, fontWeight: selected ? FontWeight.w900 : FontWeight.w600)),
    ])),
  );
}

class _TrendingCard extends StatelessWidget {
  const _TrendingCard({required this.event});
  final EventModel event;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 176,
    child: Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailPage(event: event))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            SizedBox(height: 118, width: double.infinity, child: _EventImage(url: event.coverUrl)),
            const Positioned(top: 9, right: 9, child: CircleAvatar(radius: 16, backgroundColor: Colors.white, child: Icon(Icons.favorite_border, size: 18))),
          ]),
          Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(event.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text(DateFormat('MMM d • h:mm a').format(event.startsAt), style: const TextStyle(color: _purple, fontSize: 12, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(event.city.isEmpty ? event.venue : event.city, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ])),
        ]),
      ),
    ),
  );
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.event});
  final EventModel event;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xffECECF2))),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailPage(event: event))),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(13), child: SizedBox(width: 88, height: 78, child: _EventImage(url: event.coverUrl))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(DateFormat('EEE, MMM d • h:mm a').format(event.startsAt), style: const TextStyle(color: _purple, fontSize: 12, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(event.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Row(children: [const Icon(Icons.location_on_outlined, size: 15, color: Colors.black45), const SizedBox(width: 3), Expanded(child: Text(event.venue, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 12)))]),
          ])),
          const Icon(Icons.bookmark_border_rounded),
        ]),
      ),
    ),
  );
}

class _EventImage extends StatelessWidget {
  const _EventImage({required this.url});
  final String url;
  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xff25065E), Color(0xff8C2CF5)])), child: const Center(child: Icon(Icons.celebration, color: Colors.white, size: 42)));
    return Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.black12, child: const Icon(Icons.event, size: 40)));
  }
}

class _OrganizerCallout extends StatelessWidget {
  const _OrganizerCallout({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xff2D0A67), _purple]), borderRadius: BorderRadius.circular(20)),
    child: Row(children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Create unforgettable events', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)), SizedBox(height: 5), Text('Sell tickets, manage guests and track revenue from Organizer Studio.', style: TextStyle(color: Colors.white70, height: 1.35))])),
      const SizedBox(width: 10),
      IconButton.filled(onPressed: onTap, style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: _purple), icon: const Icon(Icons.arrow_forward)),
    ]),
  );
}

class _FriendlyError extends StatelessWidget {
  const _FriendlyError({required this.onRetry});
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(children: [const Icon(Icons.cloud_off_outlined, size: 46, color: Colors.black38), const SizedBox(height: 10), const Text('Events could not be loaded', style: TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 4), const Text('Check your connection and try again.', style: TextStyle(color: Colors.black54)), const SizedBox(height: 12), OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Try again'))]));
}

class _EmptyEvents extends StatelessWidget {
  const _EmptyEvents();
  @override
  Widget build(BuildContext context) => const Padding(padding: EdgeInsets.all(32), child: Column(children: [Icon(Icons.event_busy_outlined, size: 58, color: Colors.black26), SizedBox(height: 10), Text('No upcoming events yet', style: TextStyle(fontWeight: FontWeight.w900)), Text('New events will appear here.', style: TextStyle(color: Colors.black54))]));
}

class _HorizontalSkeleton extends StatelessWidget {
  const _HorizontalSkeleton();
  @override
  Widget build(BuildContext context) => SizedBox(height: 210, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: 3, separatorBuilder: (_, __) => const SizedBox(width: 12), itemBuilder: (_, __) => Container(width: 176, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)))));
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();
  @override
  Widget build(BuildContext context) => Container(height: 98, margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)));
}
