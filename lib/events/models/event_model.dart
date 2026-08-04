import '../../utils/constant.dart';

class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.organizerName,
    required this.category,
    required this.startsAt,
    required this.venue,
    required this.city,
    required this.coverUrl,
    required this.minPrice,
    required this.currency,
    this.description = '',
    this.isOnline = false,
    this.featured = false,
    this.soldOut = false,
    this.latitude,
    this.longitude,
  });
  final int id;
  final String title,
      organizerName,
      category,
      venue,
      city,
      coverUrl,
      currency,
      description;
  final DateTime startsAt;
  final double minPrice;
  final bool isOnline, featured, soldOut;
  final double? latitude, longitude;
  factory EventModel.fromJson(Map<String, dynamic> j) => EventModel(
    id: int.tryParse('${j['id']}') ?? 0,
    title: '${j['title'] ?? ''}',
    organizerName:
        '${j['organizer_name'] ?? j['organizer']?['name'] ?? 'SYF Organizer'}',
    category: '${j['category']?['name'] ?? j['category_name'] ?? 'Events'}',
    startsAt: DateTime.tryParse('${j['starts_at'] ?? ''}') ?? DateTime.now(),
    venue:
        '${j['venue_name'] ?? (j['is_online'] == true ? 'Online event' : 'Venue TBA')}',
    city: '${j['city'] ?? ''}',
    coverUrl: _eventMediaUrl(j['cover_url'] ?? j['cover_image']),
    minPrice: double.tryParse('${j['min_price'] ?? 0}') ?? 0,
    currency: '${j['currency'] ?? 'KES'}',
    description: '${j['description'] ?? ''}',
    isOnline: j['is_online'] == true || j['is_online'] == 1,
    featured: j['is_featured'] == true || j['is_featured'] == 1,
    soldOut: j['sold_out'] == true || j['sold_out'] == 1,
    latitude: double.tryParse('${j['latitude'] ?? j['venue']?['latitude'] ?? ''}'),
    longitude: double.tryParse('${j['longitude'] ?? j['venue']?['longitude'] ?? ''}'),
  );
}

class TicketTier {
  const TicketTier({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.available,
    this.description = '',
  });
  final int id, available;
  final String name, currency, description;
  final double price;
  factory TicketTier.fromJson(Map<String, dynamic> j) => TicketTier(
    id: int.tryParse('${j['id']}') ?? 0,
    name: '${j['name'] ?? 'General Admission'}',
    price: double.tryParse('${j['price'] ?? 0}') ?? 0,
    currency: '${j['currency'] ?? 'KES'}',
    available:
        int.tryParse('${j['available'] ?? j['remaining_quantity'] ?? 0}') ?? 0,
    description: '${j['description'] ?? ''}',
  );
}


String _eventMediaUrl(dynamic value) {
  final raw = '${value ?? ''}'.trim();
  if (raw.isEmpty || raw == 'null') return '';
  if (raw.startsWith('http://') || raw.startsWith('https://') || raw.startsWith('data:')) return raw;
  if (raw.startsWith('//')) return 'https:$raw';

  final mediaBase = Constant.baseurl.replaceFirst(RegExp(r'api/?$'), '');
  return '${mediaBase.replaceFirst(RegExp(r'/+$'), '')}/${raw.replaceFirst(RegExp(r'^/+'), '')}';
}
