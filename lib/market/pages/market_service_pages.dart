import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'market_location_picker.dart';

import '../services/market_api_service.dart';

const marketGreen = Color(0xFF08A85A);
const marketDark = Color(0xFF006B46);
const marketSurface = Color(0xFFF6F8F7);

class MarketServiceDefinition {
  const MarketServiceDefinition({
    required this.key,
    required this.title,
    required this.icon,
    required this.subtitle,
    required this.features,
  });

  final String key;
  final String title;
  final IconData icon;
  final String subtitle;
  final List<String> features;
}

const marketServices = <MarketServiceDefinition>[
  MarketServiceDefinition(key: 'ecommerce', title: 'E-commerce', icon: Icons.shopping_bag_rounded, subtitle: 'Products, stores, deals and secure checkout.', features: ['Products', 'Categories', 'Stores', 'Flash deals', 'Coupons', 'Orders']),
  MarketServiceDefinition(key: 'food', title: 'Food Delivery', icon: Icons.restaurant_rounded, subtitle: 'Restaurants, menus, custom meals and delivery.', features: ['Restaurants', 'Menus', 'Food cart', 'Offers', 'Order tracking', 'Reviews']),
  MarketServiceDefinition(key: 'ride', title: 'Ride Sharing', icon: Icons.local_taxi_rounded, subtitle: 'Request a safe ride and follow your driver live.', features: ['Pickup', 'Destination', 'Ride category', 'Fare estimate', 'Driver tracking', 'Trip history']),
  MarketServiceDefinition(key: 'parcel', title: 'Parcel Delivery', icon: Icons.inventory_2_rounded, subtitle: 'Send parcels, calculate rates and track delivery.', features: ['Send parcel', 'Rates', 'Courier options', 'Tracking', 'Delivery history', 'Saved addresses']),
  MarketServiceDefinition(key: 'car_rental', title: 'Car Rental', icon: Icons.directions_car_filled_rounded, subtitle: 'Book self-drive or driver-with-car rentals.', features: ['Vehicles', 'Availability', 'Hourly pricing', 'Daily pricing', 'Driver option', 'Bookings']),
  MarketServiceDefinition(key: 'bus', title: 'Bus Tickets', icon: Icons.directions_bus_filled_rounded, subtitle: 'Search routes, select seats and receive e-tickets.', features: ['Routes', 'Schedules', 'Operators', 'Seat selection', 'Passenger details', 'My tickets']),
];


void exitSyfMarket(BuildContext context) {
  final navigator = Navigator.of(context);
  navigator.popUntil((route) => route.settings.name == '/syf-market' || route.isFirst);
  if (navigator.canPop()) navigator.pop();
}

class MarketServiceNavigationBar extends StatelessWidget {
  const MarketServiceNavigationBar({
    super.key,
    required this.activeServiceKey,
    this.onHomeTap,
  });

  final String activeServiceKey;
  final VoidCallback? onHomeTap;

  void _openHome(BuildContext context) {
    if (activeServiceKey == 'home') {
      onHomeTap?.call();
      return;
    }
    Navigator.of(context).popUntil(
      (route) => route.settings.name == '/syf-market' || route.isFirst,
    );
  }

  void _openService(BuildContext context, MarketServiceDefinition service) {
    if (service.key == activeServiceKey) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/syf-market/${service.key}'),
        builder: (_) => buildMarketServicePage(service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = <({String key, String label, IconData icon, MarketServiceDefinition? service})>[
      (key: 'home', label: 'Home', icon: Icons.home_rounded, service: null),
      ...marketServices.map((service) => (
            key: service.key,
            label: switch (service.key) {
              'ecommerce' => 'E-commerce',
              'food' => 'Food',
              'ride' => 'Ride',
              'parcel' => 'Delivery',
              'car_rental' => 'Car Rental',
              'bus' => 'Bus Tickets',
              _ => service.title,
            },
            icon: service.icon,
            service: service,
          )),
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(top: 2, bottom: 10),
      child: SizedBox(
        height: 46,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: tabs.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final tab = tabs[index];
            final selected = tab.key == activeServiceKey;
            return Material(
              color: selected ? marketGreen : const Color(0xFFF0F4F2),
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => tab.service == null
                    ? _openHome(context)
                    : _openService(context, tab.service!),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Icon(tab.icon, size: 18, color: selected ? Colors.white : marketDark),
                      const SizedBox(width: 7),
                      Text(
                        tab.label,
                        style: TextStyle(
                          color: selected ? Colors.white : marketDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


Widget buildMarketServicePage(MarketServiceDefinition service) {
  if (service.key == 'ecommerce') return const EcommerceHomePage();
  if (service.key == 'food') return const FoodDeliveryHomePage();
  if (service.key == 'ride') return const RideSharingHomePage();
  if (service.key == 'parcel') return const ParcelDeliveryHomePage();
  if (service.key == 'car_rental') return const CarRentalHomePage();
  if (service.key == 'bus') return const BusTicketHomePage();
  return MarketServiceHubPage(service: service);
}

class EcommerceHomePage extends StatefulWidget {
  const EcommerceHomePage({super.key});

  @override
  State<EcommerceHomePage> createState() => _EcommerceHomePageState();
}

class _EcommerceHomePageState extends State<EcommerceHomePage> {
  final MarketApiService _api = MarketApiService();
  final TextEditingController _search = TextEditingController();
  final PageController _banner = PageController();
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;
  int _pageIndex = 0;
  int _bannerIndex = 0;

  static const _categories = <({String label, IconData icon})>[
    (label: 'Fashion', icon: Icons.checkroom_rounded),
    (label: 'Phones', icon: Icons.smartphone_rounded),
    (label: 'Electronics', icon: Icons.devices_other_rounded),
    (label: 'Beauty', icon: Icons.face_retouching_natural_rounded),
    (label: 'Home', icon: Icons.chair_alt_rounded),
    (label: 'Groceries', icon: Icons.local_grocery_store_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    _banner.dispose();
    super.dispose();
  }

  Future<void> _load([String? query]) async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await _api.listings(serviceType: 'ecommerce', search: query);
      final source = data['data'] ?? data['value'] ?? data;
      final list = source is Map ? source['data'] : source;
      if (!mounted) return;
      setState(() {
        _items = list is List
            ? list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
            : const [];
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() { _loading = false; _error = '$error'; });
    }
  }

  String? _image(Map<String, dynamic> item) {
    for (final key in const ['image_url', 'image', 'thumbnail_url', 'thumbnail']) {
      final value = item[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  void _openCatalog() {
    Navigator.push(context, MaterialPageRoute<void>(
      builder: (_) => MarketCatalogPage(service: marketServices.first),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _home(),
      const MarketExplorePage(),
      const MarketCartPage(),
      const MarketOrdersPage(),
      const MarketAccountPage(),
    ];
    return Scaffold(
      backgroundColor: marketSurface,
      body: IndexedStack(index: _pageIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pageIndex,
        indicatorColor: const Color(0xFFDDF6E8),
        onDestinationSelected: (value) => setState(() => _pageIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart_rounded), label: 'Cart'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Account'),
        ],
      ),
    );
  }

  Widget _home() => SafeArea(
    child: RefreshIndicator(
      color: marketGreen,
      onRefresh: _load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _header()),
          SliverToBoxAdapter(child: _searchBar()),
          if (_items.isNotEmpty) ...[
            SliverToBoxAdapter(child: _title('Shop by category', action: 'See all')),
            SliverToBoxAdapter(child: _categoryTabs()),
            SliverToBoxAdapter(child: _title('Flash deals', action: 'See all')),
            SliverToBoxAdapter(child: _productStrip(_items.take(6).toList())),
            SliverToBoxAdapter(child: _title('Recommended products', action: 'See all')),
            SliverToBoxAdapter(child: _recommended()),
            SliverToBoxAdapter(child: _title('Featured stores', action: 'See all')),
            SliverToBoxAdapter(child: _featuredStores()),
            SliverToBoxAdapter(child: _title('Recently viewed', action: 'See all')),
            SliverToBoxAdapter(child: _productStrip(_items.reversed.take(6).toList())),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ),
    ),
  );

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 12, 6),
    child: Row(children: [
      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('SYF Market', style: TextStyle(color: Colors.black54, fontSize: 12)),
        Text('E-commerce', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      ])),
      IconButton(onPressed: () => setState(() => _pageIndex = 2), icon: const Icon(Icons.shopping_cart_outlined)),
      IconButton(onPressed: () => setState(() => _pageIndex = 4), icon: const Icon(Icons.person_outline_rounded)),
    ]),
  );

  Widget _searchBar() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
    child: TextField(
      controller: _search,
      onSubmitted: _load,
      decoration: InputDecoration(
        hintText: 'Search products, stores and brands',
        prefixIcon: const Icon(Icons.search_rounded, color: marketDark),
        suffixIcon: IconButton(onPressed: () => _load(_search.text), icon: const Icon(Icons.tune_rounded)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _bannerSlider() {
    const banners = [
      ('Mega deals are here', 'Save more on selected products', Icons.local_offer_rounded),
      ('Shop trusted stores', 'Discover approved SYF Market vendors', Icons.verified_rounded),
      ('Fast and secure checkout', 'Order confidently from your phone', Icons.lock_rounded),
    ];
    return Column(children: [
      SizedBox(
        height: 174,
        child: PageView.builder(
          controller: _banner,
          itemCount: banners.length,
          onPageChanged: (value) => setState(() => _bannerIndex = value),
          itemBuilder: (_, index) {
            final item = banners[index];
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 18),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFDDF8E9), Color(0xFFBCEFD2)]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(item.$1, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: marketDark)),
                  const SizedBox(height: 7),
                  Text(item.$2, style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 14),
                  FilledButton(onPressed: _openCatalog, style: FilledButton.styleFrom(backgroundColor: marketGreen), child: const Text('Shop now')),
                ])),
                Icon(item.$3, size: 68, color: marketGreen),
              ]),
            );
          },
        ),
      ),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(banners.length, (index) => Container(
        width: index == _bannerIndex ? 24 : 8,
        height: 8,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(color: index == _bannerIndex ? marketGreen : Colors.black26, borderRadius: BorderRadius.circular(8)),
      ))),
    ]);
  }

  Widget _title(String text, {String? action}) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 24, 12, 12),
    child: Row(children: [
      Expanded(child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
      if (action != null) TextButton(onPressed: _openCatalog, child: Text(action)),
    ]),
  );

  Widget _categoryTabs() => SizedBox(
    height: 112,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      itemCount: _categories.length,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (_, index) {
        final category = _categories[index];
        final image = index < _items.length ? _image(_items[index]) : null;
        return InkWell(
          onTap: _openCatalog,
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(width: 82, child: Column(children: [
            Container(
              width: 76,
              height: 76,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: const Color(0xFFE5F7ED), borderRadius: BorderRadius.circular(18)),
              child: image == null
                  ? Icon(category.icon, color: marketGreen, size: 34)
                  : Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Icon(category.icon, color: marketGreen, size: 34)),
            ),
            const SizedBox(height: 7),
            Text(category.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          ])),
        );
      },
    ),
  );

  Widget _productStrip(List<Map<String, dynamic>> items) {
    if (_loading) return const SizedBox(height: 190, child: Center(child: CircularProgressIndicator(color: marketGreen)));
    if (_error != null) return _StateCard(icon: Icons.cloud_off_rounded, title: 'Unable to load products', subtitle: _error!, button: 'Retry', onTap: _load);
    if (items.isEmpty) return const SizedBox(height: 130, child: Center(child: Text('Products will appear here when vendors publish them.')));
    return SizedBox(
      height: 228,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) => SizedBox(width: 158, child: _ProductTile(item: items[index], service: marketServices.first)),
      ),
    );
  }

  Widget _recommended() {
    if (_loading) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator(color: marketGreen)));
    final items = _items.skip(2).take(6).toList();
    if (items.isEmpty) return const SizedBox(height: 130, child: Center(child: Text('Recommended products will appear here.')));
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .74, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemBuilder: (_, index) => _ProductTile(item: items[index], service: marketServices.first),
    );
  }

  Widget _featuredStores() {
    final stores = _items.take(5).toList();
    return SizedBox(
      height: 104,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: stores.isEmpty ? 4 : stores.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          final item = stores.isEmpty ? <String, dynamic>{} : stores[index];
          final name = '${item['store_name'] ?? item['vendor_name'] ?? item['title'] ?? 'SYF Store'}';
          final image = _image(item);
          return InkWell(
            onTap: _openCatalog,
            child: Container(
              width: 210,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                CircleAvatar(radius: 31, backgroundColor: const Color(0xFFE5F7ED), backgroundImage: image == null ? null : NetworkImage(image), child: image == null ? const Icon(Icons.storefront_rounded, color: marketGreen) : null),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 5),
                  const Row(children: [Icon(Icons.verified_rounded, size: 15, color: marketGreen), SizedBox(width: 4), Text('Featured store', style: TextStyle(fontSize: 12, color: Colors.black54))]),
                ])),
              ]),
            ),
          );
        },
      ),
    );
  }
}


class FoodDeliveryHomePage extends StatefulWidget {
  const FoodDeliveryHomePage({super.key});

  @override
  State<FoodDeliveryHomePage> createState() => _FoodDeliveryHomePageState();
}

class _FoodDeliveryHomePageState extends State<FoodDeliveryHomePage> {
  final MarketApiService _api = MarketApiService();
  final TextEditingController _search = TextEditingController();
  final PageController _banner = PageController();
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;
  int _pageIndex = 0;
  int _bannerIndex = 0;
  int? _zoneId;
  String _locationName = 'Choose delivery location';

  static const _categories = <({String label, IconData icon})>[
    (label: 'Burgers', icon: Icons.lunch_dining_rounded),
    (label: 'Pizza', icon: Icons.local_pizza_rounded),
    (label: 'Chicken', icon: Icons.set_meal_rounded),
    (label: 'African', icon: Icons.rice_bowl_rounded),
    (label: 'Drinks', icon: Icons.local_drink_rounded),
    (label: 'Desserts', icon: Icons.cake_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void dispose() {
    _search.dispose();
    _banner.dispose();
    super.dispose();
  }

  Future<void> _prepare() async {
    final prefs = await SharedPreferences.getInstance();
    _zoneId = prefs.getInt('syf_market_zone_id');
    _locationName = prefs.getString('syf_market_zone_name') ?? 'Choose delivery location';
    if (mounted) setState(() {});
    await _load();
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.of(context).push<MarketLocationResult>(
      MaterialPageRoute(builder: (_) => MarketLocationPicker(api: _api)),
    );
    if (result == null || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('syf_market_zone_id', result.zoneId);
    await prefs.setString('syf_market_zone_name', result.zoneName);
    setState(() {
      _zoneId = result.zoneId;
      _locationName = result.zoneName;
    });
    await _load(_search.text);
  }

  Future<void> _load([String? query]) async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await _api.listings(zoneId: _zoneId, serviceType: 'food', search: query);
      final source = data['data'] ?? data['value'] ?? data;
      final list = source is Map ? source['data'] : source;
      if (!mounted) return;
      setState(() {
        _items = list is List
            ? list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
            : const [];
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() { _loading = false; _error = '$error'; });
    }
  }

  String? _image(Map<String, dynamic> item) {
    for (final key in const ['image_url', 'image', 'thumbnail_url', 'thumbnail']) {
      final value = item[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  void _openCatalog() {
    Navigator.push(context, MaterialPageRoute<void>(
      builder: (_) => MarketCatalogPage(service: marketServices[1]),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _home(),
      MarketCatalogPage(service: marketServices[1]),
      const MarketCartPage(),
      const MarketOrdersPage(),
      const MarketAccountPage(),
    ];
    return Scaffold(
      backgroundColor: marketSurface,
      body: IndexedStack(index: _pageIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pageIndex,
        indicatorColor: const Color(0xFFDDF6E8),
        onDestinationSelected: (value) => setState(() => _pageIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.restaurant_menu_outlined), selectedIcon: Icon(Icons.restaurant_menu_rounded), label: 'Food'),
          NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), selectedIcon: Icon(Icons.shopping_bag_rounded), label: 'Cart'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Account'),
        ],
      ),
    );
  }

  Widget _home() => SafeArea(
    child: RefreshIndicator(
      color: marketGreen,
      onRefresh: _load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _header()),
          SliverToBoxAdapter(child: _deliveryLocation()),
          SliverToBoxAdapter(child: _searchBar()),
          if (_items.isNotEmpty) ...[
            SliverToBoxAdapter(child: _title('Food categories', action: 'See all')),
            SliverToBoxAdapter(child: _categoryStrip()),
            SliverToBoxAdapter(child: _title('Nearby restaurants', action: 'See all')),
            SliverToBoxAdapter(child: _restaurantStrip(_items.take(6).toList())),
            SliverToBoxAdapter(child: _title('Popular meals', action: 'See all')),
            SliverToBoxAdapter(child: _mealGrid(_items.skip(1).take(6).toList())),
            SliverToBoxAdapter(child: _title('Special offers', action: 'See all')),
            SliverToBoxAdapter(child: _specialOffers()),
            SliverToBoxAdapter(child: _title('Recommended restaurants', action: 'See all')),
            SliverToBoxAdapter(child: _restaurantStrip(_items.reversed.take(6).toList())),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ),
    ),
  );

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 12, 2),
    child: Row(children: [
      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('SYF Market', style: TextStyle(color: Colors.black54, fontSize: 12)),
        Text('Food Delivery', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      ])),
      IconButton(onPressed: () => setState(() => _pageIndex = 2), icon: const Icon(Icons.shopping_bag_outlined)),
      IconButton(onPressed: () => setState(() => _pageIndex = 4), icon: const Icon(Icons.person_outline_rounded)),
    ]),
  );

  Widget _deliveryLocation() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: _pickLocation,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            const CircleAvatar(backgroundColor: Color(0xFFE5F7ED), child: Icon(Icons.location_on_rounded, color: marketGreen)),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Deliver to', style: TextStyle(fontSize: 11, color: Colors.black54)),
              Text(_locationName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
            ])),
            const Icon(Icons.keyboard_arrow_down_rounded, color: marketDark),
          ]),
        ),
      ),
    ),
  );

  Widget _searchBar() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
    child: TextField(
      controller: _search,
      onSubmitted: _load,
      decoration: InputDecoration(
        hintText: 'Search restaurants, meals and cuisines',
        prefixIcon: const Icon(Icons.search_rounded, color: marketDark),
        suffixIcon: IconButton(onPressed: () => _load(_search.text), icon: const Icon(Icons.tune_rounded)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _bannerSlider() {
    const banners = [
      ('Hot meals, delivered fast', 'Order from restaurants near you', Icons.delivery_dining_rounded),
      ('Free delivery offers', 'Save on selected restaurants today', Icons.local_offer_rounded),
      ('Your favourites, one tap away', 'Reorder meals you love', Icons.favorite_rounded),
    ];
    return Column(children: [
      SizedBox(
        height: 174,
        child: PageView.builder(
          controller: _banner,
          itemCount: banners.length,
          onPageChanged: (value) => setState(() => _bannerIndex = value),
          itemBuilder: (_, index) {
            final item = banners[index];
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 18),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFFE7D6), Color(0xFFFFCFAF)]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(item.$1, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Color(0xFF7A3312))),
                  const SizedBox(height: 7),
                  Text(item.$2, style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 14),
                  FilledButton(onPressed: _openCatalog, style: FilledButton.styleFrom(backgroundColor: marketGreen), child: const Text('Order now')),
                ])),
                Icon(item.$3, size: 68, color: marketGreen),
              ]),
            );
          },
        ),
      ),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(banners.length, (index) => Container(
        width: index == _bannerIndex ? 24 : 8,
        height: 8,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(color: index == _bannerIndex ? marketGreen : Colors.black26, borderRadius: BorderRadius.circular(8)),
      ))),
    ]);
  }

  Widget _title(String text, {String? action}) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 24, 12, 12),
    child: Row(children: [
      Expanded(child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
      if (action != null) TextButton(onPressed: _openCatalog, child: Text(action)),
    ]),
  );

  Widget _categoryStrip() => SizedBox(
    height: 112,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      itemCount: _categories.length,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (_, index) {
        final category = _categories[index];
        final image = index < _items.length ? _image(_items[index]) : null;
        return InkWell(
          onTap: _openCatalog,
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(width: 82, child: Column(children: [
            Container(
              width: 76,
              height: 76,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: const Color(0xFFFFEEE4), borderRadius: BorderRadius.circular(18)),
              child: image == null
                  ? Icon(category.icon, color: marketGreen, size: 34)
                  : Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Icon(category.icon, color: marketGreen, size: 34)),
            ),
            const SizedBox(height: 7),
            Text(category.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          ])),
        );
      },
    ),
  );

  Widget _restaurantStrip(List<Map<String, dynamic>> items) {
    if (_loading) return const SizedBox(height: 150, child: Center(child: CircularProgressIndicator(color: marketGreen)));
    if (_error != null) return _StateCard(icon: Icons.cloud_off_rounded, title: 'Unable to load restaurants', subtitle: _error!, button: 'Retry', onTap: _load);
    if (items.isEmpty) return const SizedBox(height: 120, child: Center(child: Text('Restaurants will appear here when available in your delivery zone.')));
    return SizedBox(
      height: 144,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          final item = items[index];
          final image = _image(item);
          final name = '${item['restaurant_name'] ?? item['store_name'] ?? item['vendor_name'] ?? item['title'] ?? 'Restaurant'}';
          return InkWell(
            onTap: _openCatalog,
            child: Container(
              width: 238,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19)),
              child: Row(children: [
                SizedBox(width: 94, height: double.infinity, child: image == null
                    ? Container(color: const Color(0xFFFFEEE4), child: const Icon(Icons.restaurant_rounded, color: marketGreen, size: 38))
                    : Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.restaurant_rounded, color: marketGreen))),
                Expanded(child: Padding(
                  padding: const EdgeInsets.all(11),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 7),
                    const Row(children: [Icon(Icons.star_rounded, color: Colors.amber, size: 17), SizedBox(width: 3), Text('4.7 • 20–35 min', style: TextStyle(fontSize: 11, color: Colors.black54))]),
                    const SizedBox(height: 6),
                    const Text('Delivery available', style: TextStyle(fontSize: 11, color: marketGreen, fontWeight: FontWeight.w800)),
                  ]),
                )),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _mealGrid(List<Map<String, dynamic>> items) {
    if (_loading) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator(color: marketGreen)));
    if (items.isEmpty) return const SizedBox(height: 120, child: Center(child: Text('Popular meals will appear here.')));
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .74, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemBuilder: (_, index) => _ProductTile(item: items[index], service: marketServices[1]),
    );
  }

  Widget _specialOffers() {
    final offers = _items.take(3).toList();
    return SizedBox(
      height: 112,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: offers.isEmpty ? 3 : offers.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) => Container(
          width: 250,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF0C8F52), Color(0xFF08A85A)]),
            borderRadius: BorderRadius.circular(19),
          ),
          child: Row(children: [
            const CircleAvatar(radius: 27, backgroundColor: Colors.white24, child: Icon(Icons.local_offer_rounded, color: Colors.white)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(index == 0 ? 'Free delivery' : index == 1 ? 'Up to 30% off' : 'Meal combo deal', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
              const SizedBox(height: 5),
              const Text('Limited-time food offer', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ])),
          ]),
        ),
      ),
    );
  }

  Widget _recentlyOrdered() {
    final items = _items.reversed.take(4).toList();
    if (items.isEmpty) return const SizedBox(height: 120, child: Center(child: Text('Your recently ordered meals will appear here.')));
    return Column(children: items.map((item) {
      final image = _image(item);
      return Container(
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
        child: Row(children: [
          Container(
            width: 62,
            height: 62,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: const Color(0xFFFFEEE4), borderRadius: BorderRadius.circular(14)),
            child: image == null ? const Icon(Icons.fastfood_rounded, color: marketGreen) : Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.fastfood_rounded, color: marketGreen)),
          ),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${item['title'] ?? 'Food order'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text('${item['currency_code'] ?? ''} ${item['price'] ?? ''}', style: const TextStyle(color: marketDark, fontWeight: FontWeight.w800)),
          ])),
          OutlinedButton(onPressed: _openCatalog, child: const Text('Reorder')),
        ]),
      );
    }).toList());
  }
}


class RideSharingHomePage extends StatefulWidget {
  const RideSharingHomePage({super.key});

  @override
  State<RideSharingHomePage> createState() => _RideSharingHomePageState();
}

class _RideSharingHomePageState extends State<RideSharingHomePage> {
  final MarketApiService _api = MarketApiService();
  final TextEditingController _pickup = TextEditingController();
  final TextEditingController _destination = TextEditingController();
  final TextEditingController _promo = TextEditingController();
  List<Map<String, dynamic>> _drivers = const [];
  List<Map<String, dynamic>> _rides = const [];
  bool _loading = true;
  bool _submitting = false;
  int _pageIndex = 0;
  int _vehicleIndex = 0;

  static const _vehicles = <({String name, IconData icon, double fare})>[
    (name: 'Economy', icon: Icons.local_taxi_rounded, fare: 8.50),
    (name: 'Comfort', icon: Icons.directions_car_rounded, fare: 12.00),
    (name: 'XL', icon: Icons.airport_shuttle_rounded, fare: 17.50),
    (name: 'Bike', icon: Icons.two_wheeler_rounded, fare: 5.00),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pickup.dispose();
    _destination.dispose();
    _promo.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([_api.listings(serviceType: 'ride'), _api.myOrders()]);
      final listingRaw = results[0]['data'] ?? results[0]['value'] ?? results[0];
      final listingList = listingRaw is Map ? listingRaw['data'] : listingRaw;
      final orderRaw = results[1]['data'] ?? results[1]['value'] ?? results[1];
      final orderList = orderRaw is Map ? orderRaw['data'] : orderRaw;
      if (!mounted) return;
      setState(() {
        _drivers = listingList is List ? listingList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [];
        _rides = orderList is List
            ? orderList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).where((e) => '${e['service_type'] ?? ''}' == 'ride').toList()
            : const [];
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _bookRide() async {
    if (_pickup.text.trim().isEmpty || _destination.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter pickup and destination locations.')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final boot = await _api.bootstrap();
      final zone = boot['selected_zone'];
      final zoneId = zone is Map ? int.tryParse('${zone['id']}') : null;
      if (zoneId == null) throw Exception('No active SYF Market zone is configured.');
      final vehicle = _vehicles[_vehicleIndex];
      final result = await _api.createOrder(
        zoneId: zoneId,
        serviceType: 'ride',
        customerName: 'SYF Market Customer',
        pickupAddress: _pickup.text.trim(),
        deliveryAddress: _destination.text.trim(),
        metadata: {
          'ride_type': vehicle.name,
          'estimated_fare': vehicle.fare,
          if (_promo.text.trim().isNotEmpty) 'promo_code': _promo.text.trim(),
        },
      );
      if (!mounted) return;
      final ref = result['order_number'] ?? result['id'] ?? 'created';
      await showDialog<void>(context: context, builder: (_) => AlertDialog(
        icon: const Icon(Icons.check_circle_rounded, color: marketGreen, size: 56),
        title: const Text('Ride requested'),
        content: Text('Reference: $ref\nA nearby driver can now accept your trip.'),
        actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))],
      ));
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[_home(), const MarketExplorePage(), const MarketOrdersPage(), const MarketAccountPage()];
    return Scaffold(
      backgroundColor: marketSurface,
      body: IndexedStack(index: _pageIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pageIndex,
        indicatorColor: const Color(0xFFDDF6E8),
        onDestinationSelected: (value) => setState(() => _pageIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'Rides'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Account'),
        ],
      ),
    );
  }

  Widget _home() => SafeArea(child: RefreshIndicator(
    color: marketGreen,
    onRefresh: _load,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _header(),
        _locationField(_pickup, 'Pickup location', Icons.my_location_rounded),
        _locationField(_destination, 'Destination location', Icons.location_on_rounded),
        _map(),
        _title('Vehicle categories'),
        _vehicleCategories(),
        _fare(),
        _title('Available nearby drivers'),
        _nearbyDrivers(),
        _promoCode(),
        _bookButton(),
        _title('Recent rides'),
        _recentRides(),
      ],
    ),
  ));

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 14, 12, 8),
    child: Row(children: [
      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('SYF Market', style: TextStyle(color: Colors.black54, fontSize: 12)),
        Text('Ride Sharing', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      ])),
      IconButton(onPressed: () => setState(() => _pageIndex = 2), icon: const Icon(Icons.history_rounded)),
      IconButton(onPressed: () => setState(() => _pageIndex = 3), icon: const Icon(Icons.person_outline_rounded)),
    ]),
  );

  Widget _locationField(TextEditingController controller, String hint, IconData icon) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
    child: TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: marketGreen),
        suffixIcon: const Icon(Icons.map_outlined),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _map() => Container(
    height: 220,
    margin: const EdgeInsets.fromLTRB(18, 12, 18, 4),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: const Color(0xFFE5F3EC), borderRadius: BorderRadius.circular(24)),
    child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _RideMapPainter())),
      const Positioned(left: 34, top: 54, child: _MapPin(icon: Icons.my_location_rounded, label: 'Pickup')),
      const Positioned(right: 32, bottom: 48, child: _MapPin(icon: Icons.location_on_rounded, label: 'Destination')),
      Positioned(right: 14, top: 14, child: FloatingActionButton.small(heroTag: 'ride-map-location', backgroundColor: Colors.white, foregroundColor: marketDark, onPressed: () {}, child: const Icon(Icons.my_location_rounded))),
    ]),
  );

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
    child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
  );

  Widget _vehicleCategories() => SizedBox(
    height: 118,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      itemCount: _vehicles.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, index) {
        final vehicle = _vehicles[index];
        final selected = index == _vehicleIndex;
        return InkWell(
          onTap: () => setState(() => _vehicleIndex = index),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 108,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: selected ? const Color(0xFFDDF6E8) : Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: selected ? marketGreen : Colors.transparent, width: 1.5)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(vehicle.icon, size: 34, color: marketDark),
              const SizedBox(height: 8),
              Text(vehicle.name, style: const TextStyle(fontWeight: FontWeight.w900)),
              Text('\$${vehicle.fare.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
        );
      },
    ),
  );

  Widget _fare() {
    final vehicle = _vehicles[_vehicleIndex];
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 18, 18, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [marketDark, marketGreen]), borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.payments_rounded, color: Colors.white)),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Estimated fare', style: TextStyle(color: Colors.white70)), Text('Final fare may vary by distance and traffic', style: TextStyle(color: Colors.white, fontSize: 12))])),
        Text('\$${vehicle.fare.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
      ]),
    );
  }

  Widget _nearbyDrivers() {
    if (_loading) return const SizedBox(height: 110, child: Center(child: CircularProgressIndicator(color: marketGreen)));
    final count = _drivers.isEmpty ? 3 : _drivers.length.clamp(1, 5);
    return SizedBox(
      height: 112,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: count,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, index) {
          final item = _drivers.isEmpty ? <String, dynamic>{} : _drivers[index];
          final name = '${item['driver_name'] ?? item['vendor_name'] ?? item['title'] ?? 'Driver ${index + 1}'}';
          return Container(
            width: 210,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              const CircleAvatar(radius: 28, backgroundColor: Color(0xFFE5F7ED), child: Icon(Icons.person_rounded, color: marketGreen, size: 30)),
              const SizedBox(width: 11),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 5),
                const Row(children: [Icon(Icons.star_rounded, size: 16, color: Colors.amber), SizedBox(width: 3), Text('4.9 • 3 min away', style: TextStyle(fontSize: 11, color: Colors.black54))]),
                const SizedBox(height: 4),
                const Text('Available now', style: TextStyle(color: marketGreen, fontSize: 11, fontWeight: FontWeight.w800)),
              ])),
            ]),
          );
        },
      ),
    );
  }

  Widget _promoCode() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
    child: TextField(
      controller: _promo,
      textCapitalization: TextCapitalization.characters,
      decoration: InputDecoration(
        labelText: 'Promo code',
        hintText: 'Enter promo code',
        prefixIcon: const Icon(Icons.local_offer_rounded, color: marketGreen),
        suffixIcon: TextButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Promo code will be validated when booking.'))), child: const Text('Apply')),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _bookButton() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
    child: FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: marketGreen, padding: const EdgeInsets.symmetric(vertical: 17), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
      onPressed: _submitting ? null : _bookRide,
      icon: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.local_taxi_rounded),
      label: const Text('Book ride', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
    ),
  );

  Widget _recentRides() {
    if (_loading) return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator(color: marketGreen)));
    if (_rides.isEmpty) return Container(margin: const EdgeInsets.symmetric(horizontal: 18), padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: const Row(children: [Icon(Icons.history_rounded, color: marketGreen), SizedBox(width: 12), Expanded(child: Text('Your completed and requested rides will appear here.'))]));
    return Column(children: _rides.take(5).map((ride) => Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
      child: Row(children: [
        const CircleAvatar(backgroundColor: Color(0xFFE5F7ED), child: Icon(Icons.route_rounded, color: marketGreen)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${ride['pickup_address'] ?? 'Pickup'} → ${ride['delivery_address'] ?? 'Destination'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('${ride['status'] ?? 'Requested'}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ])),
        TextButton(onPressed: () { _pickup.text = '${ride['pickup_address'] ?? ''}'; _destination.text = '${ride['delivery_address'] ?? ''}'; }, child: const Text('Book again')),
      ]),
    )).toList());
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)]),
    child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 18, color: marketGreen), const SizedBox(width: 5), Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12))]),
  );
}

class _RideMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()..color = Colors.white..strokeWidth = 16..strokeCap = StrokeCap.round;
    final route = Paint()..color = marketGreen..strokeWidth = 5..strokeCap = StrokeCap.round;
    final grid = Paint()..color = const Color(0xFFCDE3D7)..strokeWidth = 2;
    for (double x = 20; x < size.width; x += 55) canvas.drawLine(Offset(x, 0), Offset(x - 35, size.height), grid);
    for (double y = 30; y < size.height; y += 52) canvas.drawLine(Offset(0, y), Offset(size.width, y + 25), grid);
    final path = Path()..moveTo(54, 72)..cubicTo(size.width * .42, 35, size.width * .48, size.height - 30, size.width - 54, size.height - 66);
    canvas.drawPath(path, road);
    canvas.drawPath(path, route);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class ParcelDeliveryHomePage extends StatefulWidget {
  const ParcelDeliveryHomePage({super.key});

  @override
  State<ParcelDeliveryHomePage> createState() => _ParcelDeliveryHomePageState();
}

class _ParcelDeliveryHomePageState extends State<ParcelDeliveryHomePage> {
  final MarketApiService _api = MarketApiService();
  final _pickup = TextEditingController();
  final _delivery = TextEditingController();
  final _weight = TextEditingController();
  final _senderName = TextEditingController();
  final _senderPhone = TextEditingController();
  final _receiverName = TextEditingController();
  final _receiverPhone = TextEditingController();
  final _promo = TextEditingController();
  int _pageIndex = 0;
  int _packageIndex = 0;
  int _sizeIndex = 0;
  int _vehicleIndex = 0;
  bool _submitting = false;
  bool _loading = true;
  List<Map<String, dynamic>> _deliveries = const [];

  static const _packages = <({String name, IconData icon})>[
    (name: 'Documents', icon: Icons.description_rounded),
    (name: 'Food', icon: Icons.lunch_dining_rounded),
    (name: 'Fragile', icon: Icons.wine_bar_rounded),
    (name: 'Other', icon: Icons.inventory_2_rounded),
  ];
  static const _sizes = <({String name, String hint, double fee})>[
    (name: 'Small', hint: 'Up to 2 kg', fee: 5.00),
    (name: 'Medium', hint: 'Up to 10 kg', fee: 8.50),
    (name: 'Large', hint: 'Up to 25 kg', fee: 13.00),
  ];
  static const _vehicles = <({String name, IconData icon, double fee})>[
    (name: 'Motorbike', icon: Icons.two_wheeler_rounded, fee: 2.00),
    (name: 'Car', icon: Icons.directions_car_rounded, fee: 5.00),
    (name: 'Van', icon: Icons.airport_shuttle_rounded, fee: 9.00),
  ];

  double get _estimatedFee => _sizes[_sizeIndex].fee + _vehicles[_vehicleIndex].fee;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in [_pickup, _delivery, _weight, _senderName, _senderPhone, _receiverName, _receiverPhone, _promo]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await _api.myOrders();
      final raw = data['data'] ?? data['value'] ?? data;
      final list = raw is Map ? raw['data'] : raw;
      if (!mounted) return;
      setState(() {
        _deliveries = list is List
            ? list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).where((e) => '${e['service_type'] ?? ''}' == 'parcel').toList()
            : const [];
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmDelivery() async {
    if (_pickup.text.trim().isEmpty || _delivery.text.trim().isEmpty ||
        _senderName.text.trim().isEmpty || _senderPhone.text.trim().isEmpty ||
        _receiverName.text.trim().isEmpty || _receiverPhone.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Complete pickup, delivery, sender and receiver details.')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final boot = await _api.bootstrap();
      final zone = boot['selected_zone'];
      final zoneId = zone is Map ? int.tryParse('${zone['id']}') : null;
      if (zoneId == null) throw Exception('No active SYF Market zone is configured.');
      final result = await _api.createOrder(
        zoneId: zoneId,
        serviceType: 'parcel',
        customerName: _senderName.text.trim(),
        pickupAddress: _pickup.text.trim(),
        deliveryAddress: _delivery.text.trim(),
        metadata: {
          'package_type': _packages[_packageIndex].name,
          'package_size': _sizes[_sizeIndex].name,
          'weight': _weight.text.trim(),
          'delivery_vehicle': _vehicles[_vehicleIndex].name,
          'estimated_fee': _estimatedFee,
          'sender_phone': _senderPhone.text.trim(),
          'receiver_name': _receiverName.text.trim(),
          'receiver_phone': _receiverPhone.text.trim(),
          if (_promo.text.trim().isNotEmpty) 'promo_code': _promo.text.trim(),
        },
      );
      if (!mounted) return;
      final ref = result['order_number'] ?? result['id'] ?? 'created';
      await showDialog<void>(context: context, builder: (_) => AlertDialog(
        icon: const Icon(Icons.check_circle_rounded, color: marketGreen, size: 56),
        title: const Text('Delivery confirmed'),
        content: Text('Reference: $ref\nYour parcel request has been submitted.'),
        actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))],
      ));
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[_home(), const MarketExplorePage(), const MarketOrdersPage(), const MarketAccountPage()];
    return Scaffold(
      backgroundColor: marketSurface,
      body: IndexedStack(index: _pageIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pageIndex,
        indicatorColor: const Color(0xFFDDF6E8),
        onDestinationSelected: (value) => setState(() => _pageIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.local_shipping_outlined), selectedIcon: Icon(Icons.local_shipping_rounded), label: 'Deliveries'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Account'),
        ],
      ),
    );
  }

  Widget _home() => SafeArea(child: RefreshIndicator(
    color: marketGreen,
    onRefresh: _load,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _header(),
        _locationField(_pickup, 'Pickup location', Icons.my_location_rounded),
        _locationField(_delivery, 'Delivery location', Icons.location_on_rounded),
        _title('Package type'),
        _choiceCards(_packages.length, _packageIndex, (i) => setState(() => _packageIndex = i), (i) => _packages[i].name, (i) => _packages[i].icon),
        _title('Package size and weight'),
        _sizeCards(),
        _input(_weight, 'Package weight (kg)', Icons.scale_rounded, keyboard: TextInputType.number),
        _title('Delivery vehicle'),
        _choiceCards(_vehicles.length, _vehicleIndex, (i) => setState(() => _vehicleIndex = i), (i) => _vehicles[i].name, (i) => _vehicles[i].icon),
        _estimatedFeeCard(),
        _title('Sender details'),
        _input(_senderName, 'Sender full name', Icons.person_rounded),
        _input(_senderPhone, 'Sender phone number', Icons.phone_rounded, keyboard: TextInputType.phone),
        _title('Receiver details'),
        _input(_receiverName, 'Receiver full name', Icons.person_pin_rounded),
        _input(_receiverPhone, 'Receiver phone number', Icons.phone_in_talk_rounded, keyboard: TextInputType.phone),
        _input(_promo, 'Promo code', Icons.local_offer_rounded),
        _confirmButton(),
        _title('Recent deliveries'),
        _recentDeliveries(),
      ],
    ),
  ));

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 14, 12, 8),
    child: Row(children: [
      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('SYF Market', style: TextStyle(color: Colors.black54, fontSize: 12)),
        Text('Parcel Delivery', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      ])),
      IconButton(onPressed: () => setState(() => _pageIndex = 2), icon: const Icon(Icons.history_rounded)),
      IconButton(onPressed: () => setState(() => _pageIndex = 3), icon: const Icon(Icons.person_outline_rounded)),
    ]),
  );

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
    child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
  );

  Widget _locationField(TextEditingController controller, String hint, IconData icon) => _input(controller, hint, icon, suffix: Icons.map_outlined);

  Widget _input(TextEditingController controller, String hint, IconData icon, {IconData? suffix, TextInputType? keyboard}) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
    child: TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: marketGreen),
        suffixIcon: suffix == null ? null : Icon(suffix),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _choiceCards(int count, int selected, ValueChanged<int> onTap, String Function(int) label, IconData Function(int) icon) => SizedBox(
    height: 104,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, index) => InkWell(
        onTap: () => onTap(index),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 112,
          decoration: BoxDecoration(
            color: selected == index ? const Color(0xFFDDF6E8) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected == index ? marketGreen : Colors.transparent, width: 1.5),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon(index), color: marketDark, size: 32),
            const SizedBox(height: 8),
            Text(label(index), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
    ),
  );

  Widget _sizeCards() => SizedBox(
    height: 108,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      itemCount: _sizes.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, index) {
        final size = _sizes[index];
        final selected = index == _sizeIndex;
        return InkWell(
          onTap: () => setState(() => _sizeIndex = index),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 120,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: selected ? const Color(0xFFDDF6E8) : Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: selected ? marketGreen : Colors.transparent, width: 1.5)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(size.name, style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              Text(size.hint, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
        );
      },
    ),
  );

  Widget _estimatedFeeCard() => Container(
    margin: const EdgeInsets.fromLTRB(18, 20, 18, 0),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [marketDark, marketGreen]), borderRadius: BorderRadius.circular(22)),
    child: Row(children: [
      const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.payments_rounded, color: Colors.white)),
      const SizedBox(width: 13),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Estimated fee', style: TextStyle(color: Colors.white70)),
        Text('Final fee may vary by distance', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
      ])),
      Text('\$${_estimatedFee.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
    ]),
  );

  Widget _confirmButton() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 20, 18, 4),
    child: SizedBox(height: 56, child: FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: marketGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
      onPressed: _submitting ? null : _confirmDelivery,
      icon: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.local_shipping_rounded),
      label: Text(_submitting ? 'Submitting...' : 'Confirm delivery', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
    )),
  );

  Widget _recentDeliveries() {
    if (_loading) return const Padding(padding: EdgeInsets.all(28), child: Center(child: CircularProgressIndicator(color: marketGreen)));
    if (_deliveries.isEmpty) return const Padding(padding: EdgeInsets.fromLTRB(18, 4, 18, 20), child: Text('No recent parcel deliveries yet.', style: TextStyle(color: Colors.black54)));
    return Column(children: _deliveries.take(5).map((delivery) => Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
      child: Row(children: [
        const CircleAvatar(backgroundColor: Color(0xFFE5F7ED), child: Icon(Icons.inventory_2_rounded, color: marketGreen)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${delivery['pickup_address'] ?? 'Pickup'} → ${delivery['delivery_address'] ?? 'Delivery'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('${delivery['status'] ?? 'Requested'}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ])),
        TextButton(onPressed: () {
          _pickup.text = '${delivery['pickup_address'] ?? ''}';
          _delivery.text = '${delivery['delivery_address'] ?? ''}';
        }, child: const Text('Repeat')),
      ]),
    )).toList());
  }
}


class CarRentalHomePage extends StatefulWidget {
  const CarRentalHomePage({super.key});

  @override
  State<CarRentalHomePage> createState() => _CarRentalHomePageState();
}

class _CarRentalHomePageState extends State<CarRentalHomePage> {
  final MarketApiService _api = MarketApiService();
  final _pickup = TextEditingController();
  final _promo = TextEditingController();
  int _pageIndex = 0;
  int _categoryIndex = 0;
  int _carIndex = 0;
  bool _withDriver = false;
  bool _loading = true;
  bool _submitting = false;
  DateTime _pickupDate = DateTime.now().add(const Duration(days: 1));
  DateTime _returnDate = DateTime.now().add(const Duration(days: 2));
  TimeOfDay _pickupTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _returnTime = const TimeOfDay(hour: 9, minute: 0);
  List<Map<String, dynamic>> _cars = const [];
  List<Map<String, dynamic>> _bookings = const [];

  static const _categories = <({String name, IconData icon})>[
    (name: 'Economy', icon: Icons.directions_car_rounded),
    (name: 'SUV', icon: Icons.time_to_leave_rounded),
    (name: 'Luxury', icon: Icons.diamond_rounded),
    (name: 'Van', icon: Icons.airport_shuttle_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pickup.dispose();
    _promo.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.listings(serviceType: 'car_rental'),
        _api.myOrders(),
      ]);
      final listingRaw = results[0]['data'] ?? results[0]['value'] ?? results[0];
      final listingList = listingRaw is Map ? listingRaw['data'] : listingRaw;
      final orderRaw = results[1]['data'] ?? results[1]['value'] ?? results[1];
      final orderList = orderRaw is Map ? orderRaw['data'] : orderRaw;
      if (!mounted) return;
      setState(() {
        _cars = listingList is List
            ? listingList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
            : const [];
        _bookings = orderList is List
            ? orderList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).where((e) => '${e['service_type'] ?? ''}' == 'car_rental').toList()
            : const [];
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _displayCars => _cars;

  Map<String, dynamic> get _selectedCar =>
      _displayCars.isEmpty ? const <String, dynamic>{} : _displayCars[_carIndex.clamp(0, _displayCars.length - 1)];

  double get _pricePerDay {
    final raw = _selectedCar['price'] ?? _selectedCar['daily_price'] ?? 0;
    return double.tryParse('$raw') ?? 0;
  }

  int get _rentalDays {
    final pickup = DateTime(_pickupDate.year, _pickupDate.month, _pickupDate.day);
    final ret = DateTime(_returnDate.year, _returnDate.month, _returnDate.day);
    final days = ret.difference(pickup).inDays;
    return days < 1 ? 1 : days;
  }

  double get _total => (_pricePerDay * _rentalDays) + (_withDriver ? 20 * _rentalDays : 0);

  String _date(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  String _time(TimeOfDay t) => t.format(context);

  Future<void> _pickDateTime({required bool pickup}) async {
    final initialDate = pickup ? _pickupDate : _returnDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: pickup ? _pickupTime : _returnTime,
    );
    if (time == null || !mounted) return;
    setState(() {
      if (pickup) {
        _pickupDate = date;
        _pickupTime = time;
        if (!_returnDate.isAfter(_pickupDate)) _returnDate = _pickupDate.add(const Duration(days: 1));
      } else {
        _returnDate = date.isAfter(_pickupDate) ? date : _pickupDate.add(const Duration(days: 1));
        _returnTime = time;
      }
    });
  }

  Future<void> _bookCar() async {
    if (_pickup.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your pickup location.')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final boot = await _api.bootstrap();
      final zone = boot['selected_zone'];
      final zoneId = zone is Map ? int.tryParse('${zone['id']}') : null;
      if (zoneId == null) throw Exception('No active SYF Market zone is configured.');
      final result = await _api.createOrder(
        zoneId: zoneId,
        serviceType: 'car_rental',
        customerName: 'SYF Market Customer',
        pickupAddress: _pickup.text.trim(),
        deliveryAddress: _pickup.text.trim(),
        metadata: {
          'vehicle_id': _selectedCar['id'],
          'vehicle_name': _selectedCar['title'] ?? _selectedCar['name'],
          'vehicle_category': _categories[_categoryIndex].name,
          'pickup_date': _pickupDate.toIso8601String(),
          'pickup_time': '${_pickupTime.hour.toString().padLeft(2, '0')}:${_pickupTime.minute.toString().padLeft(2, '0')}',
          'return_date': _returnDate.toIso8601String(),
          'return_time': '${_returnTime.hour.toString().padLeft(2, '0')}:${_returnTime.minute.toString().padLeft(2, '0')}',
          'rental_days': _rentalDays,
          'price_per_day': _pricePerDay,
          'with_driver': _withDriver,
          'estimated_total': _total,
          if (_promo.text.trim().isNotEmpty) 'promo_code': _promo.text.trim(),
        },
      );
      if (!mounted) return;
      final ref = result['order_number'] ?? result['id'] ?? 'created';
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          icon: const Icon(Icons.check_circle_rounded, color: marketGreen, size: 56),
          title: const Text('Car booked'),
          content: Text('Reference: $ref\nYour rental request has been submitted.'),
          actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))],
        ),
      );
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[_home(), const MarketExplorePage(), const MarketOrdersPage(), const MarketAccountPage()];
    return Scaffold(
      backgroundColor: marketSurface,
      body: IndexedStack(index: _pageIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pageIndex,
        indicatorColor: const Color(0xFFDDF6E8),
        onDestinationSelected: (value) => setState(() => _pageIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.directions_car_outlined), selectedIcon: Icon(Icons.directions_car_rounded), label: 'Bookings'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Account'),
        ],
      ),
    );
  }

  Widget _home() => SafeArea(
    child: RefreshIndicator(
      color: marketGreen,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          _header(),
          _location(),
          _dateCard('Pickup date and time', _pickupDate, _pickupTime, () => _pickDateTime(pickup: true)),
          _dateCard('Return date and time', _returnDate, _returnTime, () => _pickDateTime(pickup: false)),
          if (_cars.isNotEmpty) ...[
            _title('Car categories'),
            _categoriesRow(),
            _title('Available cars'),
            _availableCars(),
            _title('Featured rental companies'),
            _featuredCompanies(),
            _priceCard(),
            _driverOption(),
            _promoField(),
            _bookButton(),
          ],
          if (_bookings.isNotEmpty) ...[
            _title('Recent bookings'),
            _recentBookings(),
          ],
        ],
      ),
    ),
  );

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 14, 12, 8),
    child: Row(children: [
      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('SYF Market', style: TextStyle(color: Colors.black54, fontSize: 12)),
        Text('Car Rental', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      ])),
      IconButton(onPressed: () => setState(() => _pageIndex = 2), icon: const Icon(Icons.history_rounded)),
      IconButton(onPressed: () => setState(() => _pageIndex = 3), icon: const Icon(Icons.person_outline_rounded)),
    ]),
  );

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
    child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
  );

  Widget _location() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
    child: TextField(
      controller: _pickup,
      decoration: InputDecoration(
        hintText: 'Pickup location',
        prefixIcon: const Icon(Icons.my_location_rounded, color: marketGreen),
        suffixIcon: const Icon(Icons.map_outlined),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _dateCard(String label, DateTime date, TimeOfDay time, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            const CircleAvatar(backgroundColor: Color(0xFFE4F7EC), child: Icon(Icons.calendar_month_rounded, color: marketGreen)),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text('${_date(date)} • ${_time(time)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            ])),
            const Icon(Icons.edit_calendar_rounded),
          ]),
        ),
      ),
    ),
  );

  Widget _categoriesRow() => SizedBox(
    height: 104,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      itemCount: _categories.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, i) {
        final selected = i == _categoryIndex;
        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() { _categoryIndex = i; _carIndex = 0; }),
          child: Container(
            width: 100,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected ? marketGreen : Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(_categories[i].icon, color: selected ? Colors.white : marketGreen, size: 32),
              const SizedBox(height: 8),
              Text(_categories[i].name, style: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w900)),
            ]),
          ),
        );
      },
    ),
  );

  String? _image(Map<String, dynamic> item) {
    for (final key in const ['image_url', 'image', 'thumbnail_url', 'thumbnail']) {
      final value = item[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  Widget _availableCars() {
    final cars = _displayCars;
    if (_loading) return const Padding(padding: EdgeInsets.all(28), child: Center(child: CircularProgressIndicator(color: marketGreen)));
    return SizedBox(
      height: 225,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: cars.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final car = cars[i];
          final selected = i == _carIndex;
          final image = _image(car);
          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _carIndex = i),
            child: Container(
              width: 220,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? marketGreen : Colors.transparent, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: image == null
                    ? Container(color: const Color(0xFFEAF8F0), width: double.infinity, child: const Icon(Icons.directions_car_filled_rounded, size: 75, color: marketGreen))
                    : Image.network(image, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFFEAF8F0), child: const Icon(Icons.directions_car_filled_rounded, size: 75, color: marketGreen)))),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${car['title'] ?? car['name'] ?? 'Rental car'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    const SizedBox(height: 5),
                    Text('${car['currency_code'] ?? 'USD'} ${car['price'] ?? car['daily_price'] ?? 0} / day', style: const TextStyle(color: marketDark, fontWeight: FontWeight.w900)),
                  ]),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _featuredCompanies() {
    final names = <String>[];
    for (final car in _displayCars) {
      final name = '${car['company'] ?? car['vendor_name'] ?? car['store_name'] ?? 'SYF Rental Partner'}';
      if (!names.contains(name)) names.add(name);
    }
    return SizedBox(
      height: 92,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: names.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => Container(
          width: 185,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            const CircleAvatar(backgroundColor: Color(0xFFE4F7EC), child: Icon(Icons.storefront_rounded, color: marketGreen)),
            const SizedBox(width: 10),
            Expanded(child: Text(names[i], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900))),
          ]),
        ),
      ),
    );
  }

  Widget _priceCard() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [marketDark, marketGreen]), borderRadius: BorderRadius.circular(22)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Price per day', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
          Text('${_selectedCar['currency_code'] ?? 'USD'} ${_pricePerDay.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
        ]),
        const Divider(color: Colors.white24, height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('$_rentalDays day${_rentalDays == 1 ? '' : 's'} estimated total', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
          Text('${_selectedCar['currency_code'] ?? 'USD'} ${_total.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ]),
      ]),
    ),
  );

  Widget _driverOption() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
    child: Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: SwitchListTile(
        value: _withDriver,
        activeColor: marketGreen,
        onChanged: (value) => setState(() => _withDriver = value),
        secondary: const CircleAvatar(backgroundColor: Color(0xFFE4F7EC), child: Icon(Icons.badge_rounded, color: marketGreen)),
        title: const Text('Add a professional driver', style: TextStyle(fontWeight: FontWeight.w900)),
        subtitle: const Text('Driver fee will be included in the estimate.'),
      ),
    ),
  );

  Widget _promoField() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
    child: TextField(
      controller: _promo,
      textCapitalization: TextCapitalization.characters,
      decoration: InputDecoration(
        hintText: 'Promo code',
        prefixIcon: const Icon(Icons.local_offer_rounded, color: marketGreen),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _bookButton() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
    child: FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: marketGreen, padding: const EdgeInsets.symmetric(vertical: 17), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
      onPressed: (_submitting || _cars.isEmpty) ? null : _bookCar,
      icon: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.directions_car_filled_rounded),
      label: const Text('Book car', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
    ),
  );

  Widget _recentBookings() {
    if (_loading) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: marketGreen)));
    if (_bookings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 18),
        child: _StateCard(icon: Icons.directions_car_outlined, title: 'No recent bookings', subtitle: 'Your car rental bookings will appear here.', button: 'Choose a car'),
      );
    }
    return Column(
      children: _bookings.take(5).map((booking) => Card(
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
        child: ListTile(
          contentPadding: const EdgeInsets.all(14),
          leading: const CircleAvatar(backgroundColor: Color(0xFFE4F7EC), child: Icon(Icons.directions_car_rounded, color: marketGreen)),
          title: Text('${booking['metadata'] is Map ? (booking['metadata']['vehicle_name'] ?? 'Car rental') : 'Car rental'}', style: const TextStyle(fontWeight: FontWeight.w900)),
          subtitle: Text('${booking['status'] ?? 'Pending'} • ${booking['order_number'] ?? booking['id'] ?? ''}'),
          trailing: TextButton(onPressed: () => setState(() => _pageIndex = 2), child: const Text('View')),
        ),
      )).toList(),
    );
  }
}


class BusTicketHomePage extends StatefulWidget {
  const BusTicketHomePage({super.key});

  @override
  State<BusTicketHomePage> createState() => _BusTicketHomePageState();
}

class _BusTicketHomePageState extends State<BusTicketHomePage> {
  final MarketApiService _api = MarketApiService();
  final _departure = TextEditingController();
  final _destination = TextEditingController();
  final _boarding = TextEditingController();
  final _dropoff = TextEditingController();
  final _promo = TextEditingController();
  int _pageIndex = 0;
  int _passengers = 1;
  int _categoryIndex = 0;
  int _busIndex = 0;
  bool _loading = true;
  bool _submitting = false;
  DateTime _travelDate = DateTime.now().add(const Duration(days: 1));
  List<Map<String, dynamic>> _buses = const [];
  List<Map<String, dynamic>> _bookings = const [];
  final Set<int> _selectedSeats = <int>{1};

  static const _categories = <({String name, IconData icon})>[
    (name: 'Standard', icon: Icons.directions_bus_rounded),
    (name: 'Executive', icon: Icons.airline_seat_recline_extra_rounded),
    (name: 'Luxury', icon: Icons.workspace_premium_rounded),
    (name: 'Sleeper', icon: Icons.bed_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _departure.dispose();
    _destination.dispose();
    _boarding.dispose();
    _dropoff.dispose();
    _promo.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.listings(serviceType: 'bus'),
        _api.myOrders(),
      ]);
      final listingRaw = results[0]['data'] ?? results[0]['value'] ?? results[0];
      final listingList = listingRaw is Map ? listingRaw['data'] : listingRaw;
      final orderRaw = results[1]['data'] ?? results[1]['value'] ?? results[1];
      final orderList = orderRaw is Map ? orderRaw['data'] : orderRaw;
      if (!mounted) return;
      setState(() {
        _buses = listingList is List
            ? listingList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
            : const [];
        _bookings = orderList is List
            ? orderList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).where((e) => '${e['service_type'] ?? ''}' == 'bus').toList()
            : const [];
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _displayBuses => _buses;

  Map<String, dynamic> get _selectedBus =>
      _displayBuses.isEmpty ? const <String, dynamic>{} : _displayBuses[_busIndex.clamp(0, _displayBuses.length - 1)];

  double get _farePerPassenger {
    final raw = _selectedBus['price'] ?? _selectedBus['fare'] ?? 0;
    return double.tryParse('$raw') ?? 0;
  }

  double get _totalFare => _farePerPassenger * _passengers;
  String _date(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickTravelDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _travelDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null && mounted) setState(() => _travelDate = date);
  }

  void _changePassengers(int value) {
    final next = value.clamp(1, 6) as int;
    setState(() {
      _passengers = next;
      while (_selectedSeats.length > _passengers) {
        _selectedSeats.remove(_selectedSeats.last);
      }
      var seat = 1;
      while (_selectedSeats.length < _passengers) {
        if (!_selectedSeats.contains(seat)) _selectedSeats.add(seat);
        seat++;
      }
    });
  }

  void _toggleSeat(int seat) {
    setState(() {
      if (_selectedSeats.contains(seat)) {
        if (_selectedSeats.length > 1) _selectedSeats.remove(seat);
      } else if (_selectedSeats.length < _passengers) {
        _selectedSeats.add(seat);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Select only $_passengers seat${_passengers == 1 ? '' : 's'}.')));
      }
    });
  }

  Future<void> _bookTicket() async {
    if (_departure.text.trim().isEmpty || _destination.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter departure and destination locations.')));
      return;
    }
    if (_boarding.text.trim().isEmpty || _dropoff.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter boarding and drop-off points.')));
      return;
    }
    if (_selectedSeats.length != _passengers) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Select $_passengers seat${_passengers == 1 ? '' : 's'} before booking.')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final boot = await _api.bootstrap();
      final zone = boot['selected_zone'];
      final zoneId = zone is Map ? int.tryParse('${zone['id']}') : null;
      if (zoneId == null) throw Exception('No active SYF Market zone is configured.');
      final result = await _api.createOrder(
        zoneId: zoneId,
        serviceType: 'bus',
        customerName: 'SYF Market Customer',
        pickupAddress: _departure.text.trim(),
        deliveryAddress: _destination.text.trim(),
        metadata: {
          'bus_id': _selectedBus['id'],
          'bus_name': _selectedBus['title'] ?? _selectedBus['name'],
          'operator': _selectedBus['operator'] ?? _selectedBus['company'],
          'bus_category': _categories[_categoryIndex].name,
          'travel_date': _travelDate.toIso8601String(),
          'passenger_count': _passengers,
          'boarding_point': _boarding.text.trim(),
          'dropoff_point': _dropoff.text.trim(),
          'selected_seats': _selectedSeats.toList()..sort(),
          'fare_per_passenger': _farePerPassenger,
          'estimated_total': _totalFare,
          if (_promo.text.trim().isNotEmpty) 'promo_code': _promo.text.trim(),
        },
      );
      if (!mounted) return;
      final ref = result['order_number'] ?? result['id'] ?? 'created';
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          icon: const Icon(Icons.confirmation_number_rounded, color: marketGreen, size: 56),
          title: const Text('Ticket booked'),
          content: Text('Reference: $ref\nYour bus ticket request has been submitted.'),
          actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))],
        ),
      );
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[_home(), const MarketExplorePage(), const MarketOrdersPage(), const MarketAccountPage()];
    return Scaffold(
      backgroundColor: marketSurface,
      body: IndexedStack(index: _pageIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pageIndex,
        indicatorColor: const Color(0xFFDDF6E8),
        onDestinationSelected: (value) => setState(() => _pageIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.confirmation_number_outlined), selectedIcon: Icon(Icons.confirmation_number_rounded), label: 'Tickets'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Account'),
        ],
      ),
    );
  }

  Widget _home() => SafeArea(
    child: RefreshIndicator(
      color: marketGreen,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          _header(),
          _locationField(_departure, 'Departure location', Icons.trip_origin_rounded),
          _locationField(_destination, 'Destination', Icons.location_on_rounded),
          _travelDateCard(),
          _passengerCard(),
          if (_buses.isNotEmpty) ...[
            _title('Bus categories'),
            _categoryRow(),
            _title('Available buses'),
            _availableBuses(),
            _title('Boarding and drop-off points'),
            _locationField(_boarding, 'Boarding point', Icons.directions_walk_rounded),
            _locationField(_dropoff, 'Drop-off point', Icons.flag_rounded),
            _title('Seat selection'),
            _seatSelection(),
            _fareSummary(),
            _promoField(),
            _bookButton(),
          ],
          if (_bookings.isNotEmpty) ...[
            _title('Recent bookings'),
            _recentBookings(),
          ],
        ],
      ),
    ),
  );

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 14, 12, 8),
    child: Row(children: [
      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('SYF Market', style: TextStyle(color: Colors.black54, fontSize: 12)),
        Text('Bus Tickets', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      ])),
      IconButton(onPressed: () => setState(() => _pageIndex = 2), icon: const Icon(Icons.history_rounded)),
      IconButton(onPressed: () => setState(() => _pageIndex = 3), icon: const Icon(Icons.person_outline_rounded)),
    ]),
  );

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
    child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
  );

  Widget _locationField(TextEditingController controller, String label, IconData icon) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
    child: TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: marketGreen),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _travelDateCard() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: _pickTravelDate,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          const CircleAvatar(backgroundColor: Color(0xFFE4F7EC), child: Icon(Icons.calendar_month_rounded, color: marketGreen)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Travel date', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(_date(_travelDate), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          ])),
          const Icon(Icons.edit_calendar_rounded),
        ]),
      ),
    ),
  );

  Widget _passengerCard() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        const CircleAvatar(backgroundColor: Color(0xFFE4F7EC), child: Icon(Icons.groups_rounded, color: marketGreen)),
        const SizedBox(width: 12),
        const Expanded(child: Text('Passenger count', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
        IconButton(onPressed: () => _changePassengers(_passengers - 1), icon: const Icon(Icons.remove_circle_outline_rounded)),
        Text('$_passengers', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        IconButton(onPressed: () => _changePassengers(_passengers + 1), icon: const Icon(Icons.add_circle_rounded, color: marketGreen)),
      ]),
    ),
  );

  Widget _categoryRow() => SizedBox(
    height: 104,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      itemCount: _categories.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, i) {
        final selected = i == _categoryIndex;
        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() { _categoryIndex = i; _busIndex = 0; }),
          child: Container(
            width: 108,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: selected ? marketGreen : Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(_categories[i].icon, color: selected ? Colors.white : marketGreen, size: 31),
              const SizedBox(height: 8),
              Text(_categories[i].name, style: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w900)),
            ]),
          ),
        );
      },
    ),
  );

  Widget _availableBuses() {
    final buses = _displayBuses;
    if (_loading) return const Padding(padding: EdgeInsets.all(28), child: Center(child: CircularProgressIndicator(color: marketGreen)));
    return SizedBox(
      height: 200,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: buses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final bus = buses[i];
          final selected = i == _busIndex;
          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _busIndex = i),
            child: Container(
              width: 250,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: selected ? marketGreen : Colors.transparent, width: 2)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const CircleAvatar(radius: 25, backgroundColor: Color(0xFFE4F7EC), child: Icon(Icons.directions_bus_filled_rounded, color: marketGreen, size: 29)),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${bus['title'] ?? bus['name'] ?? 'Available bus'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    Text('${bus['operator'] ?? bus['company'] ?? 'SYF Bus Partner'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54)),
                  ])),
                ]),
                const Spacer(),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('${bus['departure_time'] ?? '--:--'} → ${bus['arrival_time'] ?? '--:--'}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text('${bus['currency_code'] ?? 'USD'} ${bus['price'] ?? bus['fare'] ?? 0}', style: const TextStyle(color: marketDark, fontWeight: FontWeight.w900)),
                ]),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _seatSelection() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Front of bus', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w800)),
          Row(children: [
            Container(width: 16, height: 16, decoration: BoxDecoration(color: const Color(0xFFE4F7EC), borderRadius: BorderRadius.circular(4))),
            const SizedBox(width: 5),
            const Text('Available', style: TextStyle(fontSize: 12)),
            const SizedBox(width: 12),
            Container(width: 16, height: 16, decoration: BoxDecoration(color: marketGreen, borderRadius: BorderRadius.circular(4))),
            const SizedBox(width: 5),
            const Text('Selected', style: TextStyle(fontSize: 12)),
          ]),
        ]),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 9, crossAxisSpacing: 9, childAspectRatio: 1.3),
          itemCount: 24,
          itemBuilder: (_, index) {
            final seat = index + 1;
            final selected = _selectedSeats.contains(seat);
            final unavailable = seat % 7 == 0;
            return InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: unavailable ? null : () => _toggleSeat(seat),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: unavailable ? Colors.black12 : (selected ? marketGreen : const Color(0xFFE4F7EC)),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text('$seat', style: TextStyle(color: selected ? Colors.white : (unavailable ? Colors.black38 : marketDark), fontWeight: FontWeight.w900)),
              ),
            );
          },
        ),
      ]),
    ),
  );

  Widget _fareSummary() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [marketDark, marketGreen]), borderRadius: BorderRadius.circular(22)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Fare per passenger', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
          Text('${_selectedBus['currency_code'] ?? 'USD'} ${_farePerPassenger.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ]),
        const Divider(color: Colors.white24, height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('$_passengers passenger${_passengers == 1 ? '' : 's'} total', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
          Text('${_selectedBus['currency_code'] ?? 'USD'} ${_totalFare.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
        ]),
      ]),
    ),
  );

  Widget _promoField() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
    child: TextField(
      controller: _promo,
      textCapitalization: TextCapitalization.characters,
      decoration: InputDecoration(
        hintText: 'Promo code',
        prefixIcon: const Icon(Icons.local_offer_rounded, color: marketGreen),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _bookButton() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
    child: FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: marketGreen, padding: const EdgeInsets.symmetric(vertical: 17), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
      onPressed: (_submitting || _buses.isEmpty) ? null : _bookTicket,
      icon: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.confirmation_number_rounded),
      label: const Text('Book ticket', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
    ),
  );

  Widget _recentBookings() {
    if (_loading) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: marketGreen)));
    if (_bookings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 18),
        child: _StateCard(icon: Icons.confirmation_number_outlined, title: 'No recent bookings', subtitle: 'Your booked bus tickets will appear here.', button: 'Find a bus'),
      );
    }
    return Column(
      children: _bookings.take(5).map((booking) => Card(
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
        child: ListTile(
          contentPadding: const EdgeInsets.all(14),
          leading: const CircleAvatar(backgroundColor: Color(0xFFE4F7EC), child: Icon(Icons.directions_bus_rounded, color: marketGreen)),
          title: Text('${booking['metadata'] is Map ? (booking['metadata']['bus_name'] ?? 'Bus ticket') : 'Bus ticket'}', style: const TextStyle(fontWeight: FontWeight.w900)),
          subtitle: Text('${booking['status'] ?? 'Pending'} • ${booking['order_number'] ?? booking['id'] ?? ''}'),
          trailing: TextButton(onPressed: () => setState(() => _pageIndex = 2), child: const Text('View')),
        ),
      )).toList(),
    );
  }
}

class MarketServiceHubPage extends StatefulWidget {
  const MarketServiceHubPage({super.key, required this.service});
  final MarketServiceDefinition service;

  @override
  State<MarketServiceHubPage> createState() => _MarketServiceHubPageState();
}

class _MarketServiceHubPageState extends State<MarketServiceHubPage> {
  final MarketApiService _api = MarketApiService();
  final TextEditingController _search = TextEditingController();
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load([String? query]) async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await _api.listings(serviceType: widget.service.key, search: query);
      final source = data['data'] ?? data['value'] ?? data;
      final list = source is Map ? source['data'] : source;
      if (!mounted) return;
      setState(() {
        _items = list is List ? list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = e.toString(); });
    }
  }

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  void _openPrimaryFlow() {
    final page = switch (widget.service.key) {
      'ride' => const RideBookingPage(),
      'parcel' => const ParcelBookingPage(),
      'car_rental' => const CarRentalBookingPage(),
      'bus' => const BusTicketSearchPage(),
      _ => MarketCatalogPage(service: widget.service),
    };
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: marketSurface,
      appBar: AppBar(
        leadingWidth: 78,
        leading: TextButton(
          onPressed: () => exitSyfMarket(context),
          child: const Text('Back', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        title: Text(widget.service.title),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const MarketOrdersPage())), icon: const Icon(Icons.receipt_long_rounded)),
        ],
      ),
      body: RefreshIndicator(
        color: marketGreen,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            TextField(
              controller: _search,
              onSubmitted: _load,
              decoration: InputDecoration(
                hintText: 'Search ${widget.service.title.toLowerCase()}',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(onPressed: () => _load(_search.text), icon: const Icon(Icons.tune_rounded)),
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 10),
            MarketServiceNavigationBar(activeServiceKey: widget.service.key),
            const SizedBox(height: 18),
            _Hero(service: widget.service, onTap: _openPrimaryFlow),
            const SizedBox(height: 18),
            Wrap(spacing: 10, runSpacing: 10, children: widget.service.features.map((e) => ActionChip(avatar: const Icon(Icons.check_circle_rounded, color: marketGreen, size: 18), label: Text(e), onPressed: _openPrimaryFlow)).toList()),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Available now', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              TextButton(onPressed: _openPrimaryFlow, child: const Text('See all')),
            ]),
            if (_loading) const Padding(padding: EdgeInsets.all(36), child: Center(child: CircularProgressIndicator(color: marketGreen)))
            else if (_error != null) _StateCard(icon: Icons.cloud_off_rounded, title: 'Unable to load live listings', subtitle: 'Pull down to retry. Your service screens are still available.', button: 'Retry', onTap: _load)
            else if (_items.isEmpty) _StateCard(icon: widget.service.icon, title: 'No active listings yet', subtitle: 'Listings approved in the ${widget.service.title} admin module will appear here automatically.', button: 'Open service', onTap: _openPrimaryFlow)
            else ..._items.map((item) => _ListingCard(item: item, service: widget.service)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(backgroundColor: marketGreen, foregroundColor: Colors.white, onPressed: _openPrimaryFlow, icon: Icon(widget.service.icon), label: Text(_actionLabel(widget.service.key))),
    );
  }

  String _actionLabel(String key) => switch (key) {
    'ride' => 'Book ride', 'parcel' => 'Send parcel', 'car_rental' => 'Rent a car', 'bus' => 'Buy ticket', 'food' => 'Order food', _ => 'Shop now'
  };
}

class MarketCatalogPage extends StatefulWidget {
  const MarketCatalogPage({super.key, required this.service});
  final MarketServiceDefinition service;
  @override State<MarketCatalogPage> createState() => _MarketCatalogPageState();
}
class _MarketCatalogPageState extends State<MarketCatalogPage> {
  final MarketApiService _api = MarketApiService();
  bool loading = true; List<Map<String,dynamic>> items=[]; String? error;
  @override void initState(){super.initState(); _load();}
  Future<void> _load() async { try { final d=await _api.listings(serviceType: widget.service.key); final raw=d['data']??d; final list=raw is Map?raw['data']:raw; if(mounted)setState((){items=list is List?list.whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList():[];loading=false;}); } catch(e){if(mounted)setState((){error='$e';loading=false;});}}
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: marketSurface,
    appBar: AppBar(
      leadingWidth: 78,
      leading: TextButton(onPressed: () => exitSyfMarket(context), child: const Text('Back', style: TextStyle(fontWeight: FontWeight.w800))),
      title: Text(widget.service.title),
      backgroundColor: Colors.white,
    ),
    body: Column(
      children: [
        MarketServiceNavigationBar(activeServiceKey: widget.service.key),
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator(color: marketGreen))
              : error != null
                  ? _StateCard(icon: Icons.cloud_off, title: 'Could not load', subtitle: error!, button: 'Retry', onTap: _load)
                  : items.isEmpty
                      ? _StateCard(icon: widget.service.icon, title: 'Nothing published yet', subtitle: 'Approved admin listings will show here.', button: 'Refresh', onTap: _load)
                      : GridView.builder(
                          padding: const EdgeInsets.all(14),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .72, crossAxisSpacing: 12, mainAxisSpacing: 12),
                          itemCount: items.length,
                          itemBuilder: (_, i) => _ProductTile(item: items[i], service: widget.service),
                        ),
        ),
      ],
    ),
  );
}

class RideBookingPage extends StatelessWidget { const RideBookingPage({super.key}); @override Widget build(BuildContext context)=>_BookingFormPage(title:'Book a ride',serviceType:'ride',icon:Icons.local_taxi_rounded,fields:const [
  _Field('pickup_address','Pickup location',Icons.my_location_rounded), _Field('delivery_address','Destination',Icons.location_on_rounded), _Field('ride_type','Ride category',Icons.directions_car_rounded), _Field('passengers','Passengers',Icons.people_rounded,keyboard:TextInputType.number), _Field('note','Driver note',Icons.notes_rounded,required:false)
],metadataKeys:const ['ride_type','passengers','note'],submitLabel:'Request ride'); }

class ParcelBookingPage extends StatelessWidget { const ParcelBookingPage({super.key}); @override Widget build(BuildContext context)=>_BookingFormPage(title:'Send a parcel',serviceType:'parcel',icon:Icons.inventory_2_rounded,fields:const [
  _Field('pickup_address','Pickup address',Icons.my_location_rounded), _Field('delivery_address','Delivery address',Icons.location_on_rounded), _Field('recipient_name','Recipient name',Icons.person_rounded), _Field('recipient_phone','Recipient phone',Icons.phone_rounded,keyboard:TextInputType.phone), _Field('parcel_type','Parcel type',Icons.category_rounded), _Field('weight','Weight (kg)',Icons.scale_rounded,keyboard:TextInputType.number), _Field('instructions','Delivery instructions',Icons.notes_rounded,required:false)
],metadataKeys:const ['recipient_name','recipient_phone','parcel_type','weight','instructions'],submitLabel:'Create delivery'); }

class CarRentalBookingPage extends StatelessWidget { const CarRentalBookingPage({super.key}); @override Widget build(BuildContext context)=>_BookingFormPage(title:'Rent a car',serviceType:'car_rental',icon:Icons.directions_car_filled_rounded,fields:const [
  _Field('pickup_address','Pickup location',Icons.my_location_rounded), _Field('delivery_address','Return location',Icons.location_on_rounded), _Field('vehicle_category','Vehicle category',Icons.directions_car_rounded), _Field('rental_mode','Self-drive or with driver',Icons.badge_rounded), _Field('pickup_date','Pickup date and time',Icons.calendar_month_rounded), _Field('return_date','Return date and time',Icons.event_available_rounded), _Field('note','Special request',Icons.notes_rounded,required:false)
],metadataKeys:const ['vehicle_category','rental_mode','pickup_date','return_date','note'],submitLabel:'Check availability'); }

class BusTicketSearchPage extends StatelessWidget { const BusTicketSearchPage({super.key}); @override Widget build(BuildContext context)=>_BookingFormPage(title:'Buy bus ticket',serviceType:'bus',icon:Icons.directions_bus_filled_rounded,fields:const [
  _Field('pickup_address','Departure station',Icons.trip_origin_rounded), _Field('delivery_address','Destination station',Icons.location_on_rounded), _Field('travel_date','Travel date',Icons.calendar_month_rounded), _Field('trip_type','One way or return',Icons.swap_horiz_rounded), _Field('passengers','Passengers',Icons.people_rounded,keyboard:TextInputType.number), _Field('seat_preference','Seat preference',Icons.event_seat_rounded,required:false)
],metadataKeys:const ['travel_date','trip_type','passengers','seat_preference'],submitLabel:'Search trips'); }

class _BookingFormPage extends StatefulWidget {
  const _BookingFormPage({required this.title,required this.serviceType,required this.icon,required this.fields,required this.metadataKeys,required this.submitLabel});
  final String title,serviceType,submitLabel; final IconData icon; final List<_Field> fields; final List<String> metadataKeys;
  @override State<_BookingFormPage> createState()=>_BookingFormPageState();
}
class _BookingFormPageState extends State<_BookingFormPage>{
  final formKey=GlobalKey<FormState>(); final api=MarketApiService(); final Map<String,TextEditingController> c={}; bool submitting=false;
  @override void initState(){super.initState(); for(final f in widget.fields)c[f.key]=TextEditingController();}
  @override void dispose(){for(final x in c.values)x.dispose();super.dispose();}
  Future<void> submit()async{if(!formKey.currentState!.validate())return;setState(()=>submitting=true);try{final boot=await api.bootstrap(); final zone=boot['selected_zone']; final zoneId=zone is Map?int.tryParse('${zone['id']}'):null; if(zoneId==null)throw Exception('No active SYF Market zone is configured.'); final metadata=<String,dynamic>{for(final k in widget.metadataKeys)k:c[k]?.text.trim()}; final result=await api.createOrder(zoneId:zoneId,serviceType:widget.serviceType,customerName:'SYF Market Customer',pickupAddress:c['pickup_address']?.text.trim(),deliveryAddress:c['delivery_address']?.text.trim(),metadata:metadata); if(!mounted)return; final number=result['order_number']??result['id']??'created'; await showDialog<void>(context:context,builder:(_)=>AlertDialog(icon:const Icon(Icons.check_circle_rounded,color:marketGreen,size:58),title:const Text('Request submitted'),content:Text('Reference: $number\n\nYou can follow it from Market Orders.'),actions:[FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('Done'))])); if(mounted)Navigator.pop(context);} on DioException catch(e){_error(e.message??'Unable to submit request.');}catch(e){_error('$e');}finally{if(mounted)setState(()=>submitting=false);}}
  void _error(String m)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(m)));
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:marketSurface,appBar:AppBar(leadingWidth:78,leading:TextButton(onPressed:()=>exitSyfMarket(context),child:const Text('Back',style:TextStyle(fontWeight:FontWeight.w800))),title:Text(widget.title),backgroundColor:Colors.white),body:Form(key:formKey,child:ListView(padding:const EdgeInsets.all(18),children:[MarketServiceNavigationBar(activeServiceKey:widget.serviceType),const SizedBox(height:18),Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[marketDark,marketGreen]),borderRadius:BorderRadius.circular(24)),child:Row(children:[CircleAvatar(radius:30,backgroundColor:Colors.white.withOpacity(.18),child:Icon(widget.icon,color:Colors.white,size:34)),const SizedBox(width:16),Expanded(child:Text(widget.title,style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w900)))])),const SizedBox(height:20),...widget.fields.map((f)=>Padding(padding:const EdgeInsets.only(bottom:14),child:TextFormField(controller:c[f.key],keyboardType:f.keyboard,maxLines:f.key.contains('note')||f.key.contains('instructions')?3:1,validator:(v)=>f.required&&(v==null||v.trim().isEmpty)?'This field is required':null,decoration:InputDecoration(labelText:f.label,prefixIcon:Icon(f.icon,color:marketGreen),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none))))),const SizedBox(height:8),FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:marketGreen,padding:const EdgeInsets.symmetric(vertical:16)),onPressed:submitting?null:submit,icon:submitting?const SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)):const Icon(Icons.arrow_forward_rounded),label:Text(widget.submitLabel,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:16)))])));
}

class MarketOrdersPage extends StatefulWidget {
  const MarketOrdersPage({super.key});
  @override
  State<MarketOrdersPage> createState() => _MarketOrdersPageState();
}

class _MarketOrdersPageState extends State<MarketOrdersPage> {
  final api = MarketApiService();
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> orders = [];

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final d = await api.myOrders();
      final raw = d['data'] ?? d;
      final list = raw is Map ? raw['data'] : raw;
      if (!mounted) return;
      setState(() {
        orders = list is List ? list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : [];
        loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { loading = false; error = '$e'; });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: marketSurface,
    appBar: AppBar(title: const Text('Market Orders'), backgroundColor: Colors.white),
    body: RefreshIndicator(
      onRefresh: load,
      color: marketGreen,
      child: loading
          ? const Center(child: CircularProgressIndicator(color: marketGreen))
          : error != null
              ? ListView(children: [_StateCard(icon: Icons.cloud_off, title: 'Unable to load orders', subtitle: error!, button: 'Retry', onTap: load)])
              : orders.isEmpty
                  ? ListView(children: [_StateCard(icon: Icons.receipt_long_rounded, title: 'No market orders yet', subtitle: 'Your shopping, food, parcel, ride, rental and bus requests will appear here.', button: 'Browse services', onTap: () => Navigator.pop(context))])
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: orders.length,
                      itemBuilder: (_, i) {
                        final o = orders[i];
                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: const CircleAvatar(backgroundColor: Color(0xFFE4F7EC), child: Icon(Icons.receipt_long_rounded, color: marketGreen)),
                            title: Text('${o['order_number'] ?? 'Order'}', style: const TextStyle(fontWeight: FontWeight.w900)),
                            subtitle: Text('${o['service_type'] ?? ''} • ${o['status'] ?? 'pending'}'),
                            trailing: Text('${o['currency_code'] ?? ''} ${o['total'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w900)),
                          ),
                        );
                      },
                    ),
    ),
  );
}

class MarketExplorePage extends StatelessWidget {
  const MarketExplorePage({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Explore SYF Market', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Every service in one place.', style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 20),
        ...marketServices.map((service) => Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: CircleAvatar(backgroundColor: const Color(0xFFE4F7EC), child: Icon(service.icon, color: marketGreen)),
            title: Text(service.title, style: const TextStyle(fontWeight: FontWeight.w900)),
            subtitle: Text(service.subtitle),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => buildMarketServicePage(service))),
          ),
        )),
      ],
    ),
  );
}

class MarketAccountPage extends StatelessWidget { const MarketAccountPage({super.key}); @override Widget build(BuildContext context)=>SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[const Text('Market Account',style:TextStyle(fontSize:28,fontWeight:FontWeight.w900)),const SizedBox(height:18),...['Saved addresses','Payment methods','Favourites','Partner applications','Notifications','Help and support','Terms and privacy'].map((x)=>Card(elevation:0,child:ListTile(leading:const CircleAvatar(backgroundColor:Color(0xFFE4F7EC),child:Icon(Icons.settings_rounded,color:marketGreen)),title:Text(x,style:const TextStyle(fontWeight:FontWeight.w800)),trailing:const Icon(Icons.chevron_right_rounded))))])); }
class MarketCartPage extends StatelessWidget { const MarketCartPage({super.key}); @override Widget build(BuildContext context)=>const SafeArea(child:_StateCard(icon:Icons.shopping_cart_rounded,title:'Your cart is empty',subtitle:'Add products or food items from approved SYF Market listings.',button:'Explore services')); }

class _Hero extends StatelessWidget { const _Hero({required this.service,required this.onTap});final MarketServiceDefinition service;final VoidCallback onTap;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[marketDark,marketGreen]),borderRadius:BorderRadius.circular(26)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(service.icon,color:Colors.white,size:48),const SizedBox(height:15),Text(service.title,style:const TextStyle(color:Colors.white,fontSize:27,fontWeight:FontWeight.w900)),const SizedBox(height:7),Text(service.subtitle,style:const TextStyle(color:Colors.white70,height:1.4)),const SizedBox(height:18),FilledButton(style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:marketDark),onPressed:onTap,child:const Text('Get started',style:TextStyle(fontWeight:FontWeight.w900))) ]));}
class _ListingCard extends StatelessWidget{const _ListingCard({required this.item,required this.service});final Map<String,dynamic>item;final MarketServiceDefinition service;@override Widget build(BuildContext context)=>Card(elevation:0,margin:const EdgeInsets.only(bottom:12),child:ListTile(contentPadding:const EdgeInsets.all(14),leading:CircleAvatar(backgroundColor:const Color(0xFFE4F7EC),child:Icon(service.icon,color:marketGreen)),title:Text('${item['title']??service.title}',style:const TextStyle(fontWeight:FontWeight.w900)),subtitle:Text('${item['category']??''}'),trailing:Text('${item['currency_code']??''} ${item['price']??''}',style:const TextStyle(fontWeight:FontWeight.w900))));}
class _ProductTile extends StatelessWidget{const _ProductTile({required this.item,required this.service});final Map<String,dynamic>item;final MarketServiceDefinition service;String? get image{for(final k in const ['image_url','image','thumbnail_url']){final v=item[k]?.toString().trim();if(v!=null&&v.isNotEmpty)return v;}return null;}@override Widget build(BuildContext context)=>Card(elevation:0,clipBehavior:Clip.antiAlias,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:image==null?Container(color:const Color(0xFFEAF8F0),width:double.infinity,child:Icon(service.icon,size:60,color:marketGreen)):Image.network(image!,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(color:const Color(0xFFEAF8F0),child:Icon(service.icon,size:60,color:marketGreen)))),Padding(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${item['title']??service.title}',maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w900)),const SizedBox(height:6),Text('${item['currency_code']??''} ${item['price']??''}',style:const TextStyle(color:marketDark,fontWeight:FontWeight.w900))]))]));}
class _StateCard extends StatelessWidget{const _StateCard({required this.icon,required this.title,required this.subtitle,this.button,this.onTap});final IconData icon;final String title,subtitle;final String?button;final VoidCallback?onTap;@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(24),child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[CircleAvatar(radius:42,backgroundColor:const Color(0xFFE4F7EC),child:Icon(icon,size:42,color:marketGreen)),const SizedBox(height:16),Text(title,textAlign:TextAlign.center,style:const TextStyle(fontSize:21,fontWeight:FontWeight.w900)),const SizedBox(height:8),Text(subtitle,textAlign:TextAlign.center,style:const TextStyle(color:Colors.black54,height:1.4)),if(button!=null)...[const SizedBox(height:18),FilledButton(style:FilledButton.styleFrom(backgroundColor:marketGreen),onPressed:onTap,child:Text(button!))]])));}
class _Field{const _Field(this.key,this.label,this.icon,{this.required=true,this.keyboard});final String key,label;final IconData icon;final bool required;final TextInputType?keyboard;}
