import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/market_api_service.dart';
import 'market_partner_application_page.dart';
import 'market_location_picker.dart';
import 'market_service_pages.dart';

const _green = Color(0xFF08A85A);
const _darkGreen = Color(0xFF006B46);
const _surface = Color(0xFFF7F8FA);

class MarketHomePage extends StatefulWidget {
  const MarketHomePage({super.key});

  @override
  State<MarketHomePage> createState() => _MarketHomePageState();
}

class _MarketHomePageState extends State<MarketHomePage> {
  final PageController _bannerController = PageController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _bannerTimer;
  int _bannerIndex = 0;
  int _navIndex = 0;
  final MarketApiService _api = MarketApiService();
  List<Map<String, dynamic>> _featuredListings = const [];
  List<_BannerData> _liveBanners = const [];
  int? _selectedZoneId;
  String _selectedZoneName = 'Choose location';
  bool _isLoadingMarket = true;
  String? _marketError;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareLocation());
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      final count = _liveBanners.length;
      if (count == 0) return;
      _bannerIndex = (_bannerIndex + 1) % count;
      _bannerController.animateToPage(
        _bannerIndex,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }


  Future<void> _prepareLocation({bool force = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getInt('syf_market_zone_id');
    final savedName = prefs.getString('syf_market_zone_name');
    if (!force && savedId != null) {
      setState(() { _selectedZoneId = savedId; _selectedZoneName = savedName ?? 'Selected zone'; });
      await _loadMarket();
      return;
    }
    if (!mounted) return;
    final result = await Navigator.of(context).push<MarketLocationResult>(MaterialPageRoute(builder: (_) => MarketLocationPicker(api: _api)));
    if (result == null || !mounted) return;
    await prefs.setInt('syf_market_zone_id', result.zoneId);
    await prefs.setString('syf_market_zone_name', result.zoneName);
    setState(() { _selectedZoneId = result.zoneId; _selectedZoneName = result.zoneName; });
    await _loadMarket();
  }

  Future<void> _loadMarket() async {
    try {
      final data = await _api.bootstrap(zoneId: _selectedZoneId);
      final featured = data['featured'];
      final banners = data['banners'];
      if (!mounted) return;
      setState(() {
        _featuredListings = featured is List ? featured.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList() : const [];
        _liveBanners = banners is List ? banners.whereType<Map>().map((raw) {
          final item = Map<String,dynamic>.from(raw);
          return _BannerData(title:'${item['title'] ?? ''}', subtitle:'${item['subtitle'] ?? ''}', icon:Icons.campaign_rounded, colors:const [Color(0xFFDDF8E9),Color(0xFFBCEFD2)], imageUrl:(item['mobile_image_url'] ?? item['image_url'])?.toString());
        }).toList() : const [];
        _isLoadingMarket = false;
        _marketError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() { _isLoadingMarket = false; _marketError = error.toString(); });
    }
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openService(_ServiceData service) {
    final key = switch (service.title) {
      'Shop' => 'ecommerce',
      'Food' => 'food',
      'Ride' => 'ride',
      'Parcel' => 'parcel',
      'Car Rental' => 'car_rental',
      'Bus Tickets' => 'bus',
      _ => 'ecommerce',
    };
    final definition = marketServices.firstWhere((item) => item.key == key);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => buildMarketServicePage(definition)),
    );
  }


  MarketServiceDefinition _serviceByKey(String key) =>
      marketServices.firstWhere((item) => item.key == key);

  void _openServiceKey(String key) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => buildMarketServicePage(_serviceByKey(key)),
    ));
  }

  void _openSection(String title) {
    switch (title) {
      case 'Flash deals':
      case 'Shop by category':
      case 'Featured stores':
        _openServiceKey('ecommerce');
      case 'Popular restaurants':
      case 'Nearby stores & restaurants':
        _openServiceKey('food');
      case 'Featured rental cars':
        _openServiceKey('car_rental');
      case 'Upcoming bus trips':
        _openServiceKey('bus');
      case 'Coupons for you':
      case 'Recommended products':
        _openServiceKey('ecommerce');
      default:
        setState(() => _navIndex = 1);
    }
  }

  String? _listingImage(Map<String, dynamic> item) {
    for (final key in const ['image_url', 'image', 'thumbnail_url', 'thumbnail']) {
      final value = item[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _buildHome(),
      const MarketExplorePage(),
      const MarketCartPage(),
      const MarketOrdersPage(),
      const MarketAccountPage(),
    ];

    return Scaffold(
      backgroundColor: _surface,
      body: IndexedStack(index: _navIndex, children: pages),
      bottomNavigationBar: _MarketBottomBar(
        index: _navIndex,
        onChanged: (value) => setState(() => _navIndex = value),
      ),
    );
  }

  Widget _buildHome() {
    return SafeArea(
      child: RefreshIndicator(
        color: _green,
        onRefresh: _loadMarket,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _header()),
            SliverToBoxAdapter(child: _locationSelector()),
            SliverToBoxAdapter(child: _search()),
            if (_isLoadingMarket || _marketError != null)
              SliverToBoxAdapter(child: _marketConnectionState()),
            if (_liveBanners.isNotEmpty) SliverToBoxAdapter(child: _banner()),
            SliverToBoxAdapter(child: _sectionTitle('Services')),
            SliverToBoxAdapter(child: _services()),
            if (_featuredListings.isNotEmpty) ...[
              SliverToBoxAdapter(child: _sectionTitle('Nearby stores & restaurants', action: 'See all')),
              SliverToBoxAdapter(child: _nearbyBusinesses()),
              SliverToBoxAdapter(child: _sectionTitle('Recommended products', action: 'See all')),
              SliverToBoxAdapter(child: _flashDeals()),
            ],
            SliverToBoxAdapter(child: _joinMarket()),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 6),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            label: const Text('Back', style: TextStyle(fontWeight: FontWeight.w800)),
            style: TextButton.styleFrom(foregroundColor: _darkGreen),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Good day', style: TextStyle(color: Colors.black54, fontSize: 12)),
                SizedBox(height: 2),
                Text(
                  'SYF Market',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: () => _showMessage('No new market notifications.'),
                icon: const Icon(Icons.notifications_none_rounded, size: 28),
              ),
              Positioned(
                right: 9,
                top: 7,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: _green,
                    shape: BoxShape.circle,
                    border: Border.all(color: _surface, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _locationSelector() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _prepareLocation(force: true),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDDEBE4)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFE5F7EC),
                child: Icon(Icons.location_on_rounded, color: _green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current marketplace location',
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _selectedZoneName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, color: _darkGreen),
            ],
          ),
        ),
      ),
    );
  }

  Widget _search() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        onSubmitted: (value) {
          final query = value.trim();
          if (query.isNotEmpty) _showMessage('Searching SYF Market for “$query”');
        },
        decoration: InputDecoration(
          hintText: 'Search products, stores, cars or bus routes',
          prefixIcon: const Icon(Icons.search_rounded, color: _darkGreen),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(onPressed: () => _showMessage('Voice search'), icon: const Icon(Icons.mic_none_rounded)),
              IconButton(onPressed: () => _showMessage('QR scanner'), icon: const Icon(Icons.qr_code_scanner_rounded)),
            ],
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(color: Color(0xFFBEE7D2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(color: _green, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _marketConnectionState() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: _marketError == null ? const Color(0xFFEAF7F0) : const Color(0xFFFFF2F2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            if (_isLoadingMarket)
              const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: _green))
            else
              const Icon(Icons.cloud_off_rounded, color: Color(0xFFC63F3F), size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _isLoadingMarket
                    ? 'Loading live SYF Market content…'
                    : 'Live market content is unavailable. Showing the saved home layout.',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
            if (_marketError != null)
              TextButton(onPressed: _loadMarket, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  Widget _banner() {
    final banners = _liveBanners;
    return Column(children: [
      SizedBox(
        height: 190,
        child: PageView.builder(
          controller: _bannerController,
          itemCount: banners.length,
          onPageChanged: (value) => setState(() => _bannerIndex = value),
          itemBuilder: (context, index) {
            final banner = banners[index];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => _openServiceKey('ecommerce'),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: banner.imageUrl != null
                      ? Image.network(
                          banner.imageUrl!,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _fallbackBanner(banner),
                        )
                      : _fallbackBanner(banner),
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(banners.length, (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: index == _bannerIndex ? 24 : 7, height: 7,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(color: index == _bannerIndex ? _green : Colors.black26, borderRadius: BorderRadius.circular(8)),
        )),
      ),
    ]);
  }

  Widget _fallbackBanner(_BannerData banner) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(gradient: LinearGradient(colors: banner.colors)),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(banner.title, style: const TextStyle(color: _darkGreen, fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Text(banner.subtitle, maxLines: 3, overflow: TextOverflow.ellipsis),
      ])),
      Icon(banner.icon, color: _green, size: 72),
    ]),
  );

  Widget _services() {
    const services = <_ServiceData>[
      _ServiceData('Shop', Icons.shopping_bag_rounded, Color(0xFFE5F7EC)),
      _ServiceData('Food', Icons.restaurant_rounded, Color(0xFFFFEEE4)),
      _ServiceData('Ride', Icons.local_taxi_rounded, Color(0xFFFFF7CF)),
      _ServiceData('Parcel', Icons.inventory_2_rounded, Color(0xFFFFF1D8)),
      _ServiceData('Car Rental', Icons.directions_car_filled_rounded, Color(0xFFEAE8FF)),
      _ServiceData('Bus Tickets', Icons.directions_bus_filled_rounded, Color(0xFFE2F4F7)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: services.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 14,
          crossAxisSpacing: 12,
          childAspectRatio: .92,
        ),
        itemBuilder: (context, index) {
          final service = services[index];
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _openService(service),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(color: service.background, borderRadius: BorderRadius.circular(18)),
                    child: Icon(service.icon, color: _green, size: 32),
                  ),
                ),
                const SizedBox(height: 7),
                Text(service.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _quickActions() {
    final actions = <(IconData, String, VoidCallback)>[
      (Icons.refresh_rounded, 'Reorder', () => setState(() => _navIndex = 3)),
      (Icons.location_searching_rounded, 'Track parcel', () => _openServiceKey('parcel')),
      (Icons.local_taxi_rounded, 'Book ride', () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const RideBookingPage()))),
      (Icons.airline_seat_recline_normal_rounded, 'Buy ticket', () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const BusTicketSearchPage()))),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 18, offset: Offset(0, 6))]),
        child: Row(children: actions.map((action) => Expanded(child: InkWell(
          onTap: action.$3,
          child: Column(children: [Icon(action.$1, color: _green, size: 25), const SizedBox(height: 6), Text(action.$2, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))]),
        ))).toList()),
      ),
    );
  }

  Widget _deliveryAddress() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 2),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Deliver to', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _prepareLocation(force: true),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE8E8E8))),
            child: Row(children: [
              const CircleAvatar(backgroundColor: Color(0xFFE5F7EC), child: Icon(Icons.apartment_rounded, color: _green)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_selectedZoneName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 4),
                const Text('Tap to update your delivery location', style: TextStyle(color: Colors.black54, fontSize: 13)),
              ])),
              const Icon(Icons.chevron_right_rounded, color: Colors.black45),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _sectionTitle(String title, {String? action}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: () => _openSection(title),
              child: Text(
                action,
                style: const TextStyle(color: _green, fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }

  Widget _flashDeals() {
    final deals = _featuredListings.isEmpty
        ? <Map<String, dynamic>>[]
        : _featuredListings.take(8).toList();
    if (deals.isEmpty) {
      return const SizedBox(height: 100, child: Center(child: Text('No featured products available yet.')));
    }
    return SizedBox(
      height: 210,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: deals.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = deals[index];
          final image = _listingImage(item);
          final currency = (item['currency_code'] ?? item['currency'] ?? 'KSh').toString();
          return InkWell(
            onTap: () => _openServiceKey((item['service_type'] ?? 'ecommerce').toString()),
            child: Container(
              width: 155,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE9E9E9))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                  child: image == null
                      ? Container(color: const Color(0xFFEAF8F0), child: const Center(child: Icon(Icons.image_outlined, color: _green, size: 48)))
                      : Image.network(image, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFFEAF8F0), child: const Center(child: Icon(Icons.broken_image_outlined, color: _green, size: 48)))),
                )),
                Padding(padding: const EdgeInsets.fromLTRB(10, 10, 10, 4), child: Text('${item['title'] ?? 'Featured item'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800))),
                Padding(padding: const EdgeInsets.fromLTRB(10, 0, 10, 12), child: Text('$currency ${item['price'] ?? '0'}', style: const TextStyle(color: _green, fontWeight: FontWeight.w900))),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _categories() {
    const categories = [
      (Icons.phone_android_rounded, 'Electronics'),
      (Icons.checkroom_rounded, 'Fashion'),
      (Icons.chair_alt_rounded, 'Home'),
      (Icons.face_retouching_natural_rounded, 'Beauty'),
      (Icons.sports_soccer_rounded, 'Sports'),
      (Icons.child_friendly_rounded, 'Baby'),
    ];
    return SizedBox(
      height: 96,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) => InkWell(
          onTap: () => _showMessage(categories[index].$2),
          child: SizedBox(
            width: 66,
            child: Column(children: [
              Container(width: 58, height: 58, decoration: const BoxDecoration(color: Color(0xFFE8F7EF), shape: BoxShape.circle), child: Icon(categories[index].$1, color: _green)),
              const SizedBox(height: 7),
              Text(categories[index].$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _featuredStores() {
    final stores = [
      ('Smart Shopping', '20–30 min', '4.5', Icons.storefront_rounded),
      ('Daily Care', '30–40 min', '4.3', Icons.local_pharmacy_rounded),
      ('Fresh Mart', '15–25 min', '4.7', Icons.local_grocery_store_rounded),
    ];
    return _horizontalBusinessCards(stores);
  }

  Widget _restaurants() {
    final stores = [
      ('Urban Kitchen', '25–35 min', '4.8', Icons.lunch_dining_rounded),
      ('Mama’s Plate', '20–30 min', '4.6', Icons.rice_bowl_rounded),
      ('Coffee Corner', '15–20 min', '4.5', Icons.coffee_rounded),
    ];
    return _horizontalBusinessCards(stores);
  }

  Widget _horizontalBusinessCards(List<(String, String, String, IconData)> stores) {
    return SizedBox(
      height: 190,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: stores.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final store = stores[index];
          return InkWell(
            onTap: () => _showMessage('Opening ${store.$1}'),
            child: Container(
              width: 180,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE8E8E8))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Container(width: double.infinity, decoration: const BoxDecoration(color: Color(0xFFEAF7F0), borderRadius: BorderRadius.vertical(top: Radius.circular(18))), child: Icon(store.$4, color: _green, size: 55))),
                Padding(padding: const EdgeInsets.fromLTRB(12, 10, 12, 2), child: Text(store.$1, style: const TextStyle(fontWeight: FontWeight.w900))),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(store.$2, style: const TextStyle(color: Colors.black54, fontSize: 12))),
                Padding(padding: const EdgeInsets.fromLTRB(12, 4, 12, 10), child: Row(children: [Text(store.$3, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(width: 3), const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 16)])),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _nearbyBusinesses() {
    final businesses = [
      ('Smart Shopping', 'Store • 20–30 min', '4.5', Icons.storefront_rounded, 'ecommerce'),
      ('Urban Kitchen', 'Restaurant • 25–35 min', '4.8', Icons.lunch_dining_rounded, 'food'),
      ('Fresh Mart', 'Store • 15–25 min', '4.7', Icons.local_grocery_store_rounded, 'ecommerce'),
      ('Mama’s Plate', 'Restaurant • 20–30 min', '4.6', Icons.rice_bowl_rounded, 'food'),
    ];
    return SizedBox(
      height: 190,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: businesses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final business = businesses[index];
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _openServiceKey(business.$5),
            child: Container(
              width: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE8E8E8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEAF7F0),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                      ),
                      child: Icon(business.$4, color: _green, size: 55),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
                    child: Text(business.$1, style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(business.$2, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                    child: Row(
                      children: [
                        Text(business.$3, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(width: 3),
                        const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _parcelTracker() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 2),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF057A50), Color(0xFF0BB96B)]), borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [Icon(Icons.inventory_2_rounded, color: Colors.white), SizedBox(width: 9), Text('Track your parcel', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900))]),
          const SizedBox(height: 7),
          const Text('Enter your tracking number for a live delivery update.', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 14),
          Row(children: [
            const Expanded(child: TextField(decoration: InputDecoration(hintText: 'Tracking number', filled: true, fillColor: Colors.white, isDense: true, border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.all(Radius.circular(14)))))),
            const SizedBox(width: 10),
            FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: _darkGreen, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)), onPressed: () => _showMessage('Tracking parcel'), child: const Text('Track', style: TextStyle(fontWeight: FontWeight.w900))),
          ]),
        ]),
      ),
    );
  }

  Widget _rentalCars() {
    final cars = [('Executive SUV', 'KSh 8,500/day', 'Automatic • 5 seats'), ('City Compact', 'KSh 4,200/day', 'Automatic • 4 seats'), ('Family Van', 'KSh 7,000/day', 'Manual • 7 seats')];
    return SizedBox(
      height: 184,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: cars.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) => Container(
          width: 210,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE8E8E8))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Expanded(child: Center(child: Icon(Icons.directions_car_filled_rounded, color: _green, size: 66))),
            Text(cars[index].$1, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text(cars[index].$3, style: const TextStyle(color: Colors.black54, fontSize: 11)),
            const SizedBox(height: 7),
            Text(cars[index].$2, style: const TextStyle(color: _green, fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
    );
  }

  Widget _busTrips() {
    final trips = [('Nairobi', 'Kisumu', '08:30', 'KSh 1,800'), ('Kakamega', 'Nairobi', '21:00', 'KSh 1,600'), ('Nairobi', 'Mombasa', '22:15', 'KSh 2,200')];
    return SizedBox(
      height: 150,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: trips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final trip = trips[index];
          return InkWell(
            onTap: () => _showMessage('Booking ${trip.$1} to ${trip.$2}'),
            child: Container(
              width: 245,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE8E8E8))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [const Icon(Icons.directions_bus_filled_rounded, color: _green), const Spacer(), Text(trip.$3, style: const TextStyle(fontWeight: FontWeight.w900))]),
                const SizedBox(height: 13),
                Text('${trip.$1}  →  ${trip.$2}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                const Spacer(),
                Row(children: [Text(trip.$4, style: const TextStyle(color: _green, fontWeight: FontWeight.w900)), const Spacer(), const Text('View seats', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700))]),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _coupons() {
    return SizedBox(
      height: 105,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        children: [
          _couponCard('WELCOME20', '20% off your first order'),
          const SizedBox(width: 12),
          _couponCard('FREEDEL', 'Free delivery this weekend'),
        ],
      ),
    );
  }

  Widget _couponCard(String code, String text) {
    return Container(
      width: 270,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: const Color(0xFFFFF6DF), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFFFDF92))),
      child: Row(children: [
        const CircleAvatar(backgroundColor: Color(0xFFFFE8AD), child: Icon(Icons.local_offer_rounded, color: Color(0xFFB57000))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(code, style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(text, style: const TextStyle(fontSize: 12, color: Colors.black54))])),
        TextButton(onPressed: () => _showMessage('$code copied'), child: const Text('Claim', style: TextStyle(color: _green, fontWeight: FontWeight.w900))),
      ]),
    );
  }

  Widget _joinMarket() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF006B46), Color(0xFF08A85A)]),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.handshake_rounded, color: Colors.white)),
            SizedBox(width: 12),
            Expanded(child: Text('Grow with SYF Market', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 10),
          const Text('Apply as a vendor, driver, restaurant partner or advertiser. Required documents change automatically for the application you select.', style: TextStyle(color: Colors.white, height: 1.45)),
          const SizedBox(height: 15),
          Wrap(spacing: 8, runSpacing: 8, children: const [
            _PartnerChip(Icons.storefront_rounded, 'Vendor'),
            _PartnerChip(Icons.local_taxi_rounded, 'Driver'),
            _PartnerChip(Icons.restaurant_rounded, 'Restaurant'),
            _PartnerChip(Icons.campaign_rounded, 'Advertise'),
          ]),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: _darkGreen, padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MarketPartnerApplicationPage())),
            child: const Text('Start application', style: TextStyle(fontWeight: FontWeight.w900)),
          )),
        ]),
      ),
    );
  }

  Widget _support() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          const CircleAvatar(radius: 25, backgroundColor: Color(0xFFE5F7EC), child: Icon(Icons.support_agent_rounded, color: _green)),
          const SizedBox(width: 13),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Need help?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)), SizedBox(height: 3), Text('Chat with SYF Market support', style: TextStyle(color: Colors.black54))])),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: _green), onPressed: () => _showMessage('Opening support'), child: const Text('Support')),
        ]),
      ),
    );
  }
}


class _PartnerChip extends StatelessWidget {
  const _PartnerChip(this.icon, this.label);
  final IconData icon; final String label;
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 17, color: Colors.white), const SizedBox(width: 5), Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))]),
  );
}

class MarketServicePage extends StatelessWidget {
  const MarketServicePage({super.key, required this.service});

  final _ServiceData service;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(title: Text(service.title), backgroundColor: Colors.white, surfaceTintColor: Colors.white),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(color: service.background, borderRadius: BorderRadius.circular(26)),
            child: Icon(service.icon, color: _green, size: 82),
          ),
          const SizedBox(height: 22),
          Text(service.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(_description(service.title), style: const TextStyle(color: Colors.black54, height: 1.5)),
          const SizedBox(height: 22),
          ..._features(service.title).map((feature) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(leading: const CircleAvatar(backgroundColor: Color(0xFFE5F7EC), child: Icon(Icons.check_rounded, color: _green)), title: Text(feature, style: const TextStyle(fontWeight: FontWeight.w700)), trailing: const Icon(Icons.chevron_right_rounded)),
              )),
        ],
      ),
    );
  }

  static String _description(String title) {
    switch (title) {
      case 'Parcel': return 'Create deliveries, choose pickup and destination locations, calculate rates and track your parcel.';
      case 'Car Rental': return 'Search available vehicles, compare pricing, choose self-drive or driver-with-car and manage bookings.';
      case 'Bus Tickets': return 'Find routes, compare operators, choose seats and manage QR-enabled tickets.';
      case 'Ride': return 'Request nearby drivers, choose a ride category, follow your trip and manage payments.';
      case 'Food': return 'Discover restaurants, browse menus, customize meals and follow delivery progress.';
      default: return 'Browse categories, compare sellers, save favourites and securely manage your SYF Market orders.';
    }
  }

  static List<String> _features(String title) {
    switch (title) {
      case 'Parcel': return ['Send a parcel', 'Track deliveries', 'Delivery history', 'Saved pickup locations'];
      case 'Car Rental': return ['Browse available vehicles', 'Availability calendar', 'Self-drive or driver option', 'Rental bookings'];
      case 'Bus Tickets': return ['Search routes and schedules', 'Choose seats', 'Passenger details', 'My e-tickets'];
      case 'Ride': return ['Choose pickup and destination', 'Ride categories', 'Fare estimate', 'Trip history'];
      case 'Food': return ['Nearby restaurants', 'Menus and categories', 'Food cart', 'Live order tracking'];
      default: return ['Browse categories', 'Featured stores', 'Deals and coupons', 'Orders and favourites'];
    }
  }
}

class _MarketBottomBar extends StatelessWidget {
  const _MarketBottomBar({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: index,
      onDestinationSelected: onChanged,
      indicatorColor: const Color(0xFFDDF6E8),
      backgroundColor: Colors.white,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded, color: _green), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded, color: _green), label: 'Explore'),
        NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart_rounded, color: _green), label: 'Cart'),
        NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded, color: _green), label: 'Orders'),
        NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded, color: _green), label: 'Account'),
      ],
    );
  }
}

class _SimpleTabPage extends StatelessWidget {
  const _SimpleTabPage({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 92, height: 92, decoration: const BoxDecoration(color: Color(0xFFE5F7EC), shape: BoxShape.circle), child: Icon(icon, color: _green, size: 45)),
            const SizedBox(height: 20),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
            const SizedBox(height: 9),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, height: 1.45)),
          ]),
        ),
      ),
    );
  }
}

class _ServiceData {
  const _ServiceData(this.title, this.icon, this.background);
  final String title;
  final IconData icon;
  final Color background;
}

class _BannerData {
  const _BannerData({required this.title, required this.subtitle, required this.icon, required this.colors, this.imageUrl});
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final String? imageUrl;
}
