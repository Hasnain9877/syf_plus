import '../utils/constant.dart';

class SyfEvent {
  final int id;
  final String title,
      description,
      countryIso,
      currency,
      timezone,
      coverImage,
      city,
      venue,
      organizer;
  final DateTime? startsAt;
  final List<SyfEventTicketType> tickets;
  const SyfEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.countryIso,
    required this.currency,
    required this.timezone,
    required this.coverImage,
    required this.city,
    required this.venue,
    required this.organizer,
    required this.startsAt,
    required this.tickets,
  });
  factory SyfEvent.fromJson(Map<String, dynamic> j) {
    final v = j['venue'] is Map
        ? Map<String, dynamic>.from(j['venue'])
        : <String, dynamic>{};
    final o = j['organizer'] is Map
        ? Map<String, dynamic>.from(j['organizer'])
        : <String, dynamic>{};
    return SyfEvent(
      id: int.tryParse('${j['id'] ?? 0}') ?? 0,
      title: '${j['title'] ?? ''}',
      description: '${j['description'] ?? ''}',
      countryIso: '${j['country_iso'] ?? ''}',
      currency: '${j['currency'] ?? ''}',
      timezone: '${j['timezone'] ?? 'UTC'}',
      coverImage: _syfEventMediaUrl(j['cover_url'] ?? j['cover_image']),
      city: '${v['city'] ?? ''}',
      venue: '${v['name'] ?? ''}',
      organizer: '${o['display_name'] ?? ''}',
      startsAt: DateTime.tryParse('${j['starts_at'] ?? ''}'),
      tickets: (j['ticket_types'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => SyfEventTicketType.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class SyfEventTicketType {
  final int id;
  final String name, type, currency;
  final double price;
  final int quantity, sold;
  const SyfEventTicketType({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.price,
    required this.quantity,
    required this.sold,
  });
  factory SyfEventTicketType.fromJson(Map<String, dynamic> j) =>
      SyfEventTicketType(
        id: int.tryParse('${j['id'] ?? 0}') ?? 0,
        name: '${j['name'] ?? ''}',
        type: '${j['type'] ?? ''}',
        currency: '${j['currency'] ?? ''}',
        price: double.tryParse('${j['price'] ?? 0}') ?? 0,
        quantity: int.tryParse('${j['quantity'] ?? 0}') ?? 0,
        sold: int.tryParse('${j['sold'] ?? 0}') ?? 0,
      );
}


String _syfEventMediaUrl(dynamic value) {
  final raw = '${value ?? ''}'.trim();
  if (raw.isEmpty || raw == 'null') return '';
  if (raw.startsWith('http://') || raw.startsWith('https://') || raw.startsWith('data:')) return raw;
  if (raw.startsWith('//')) return 'https:$raw';
  final mediaBase = Constant.baseurl.replaceFirst(RegExp(r'api/?$'), '');
  return '${mediaBase.replaceFirst(RegExp(r'/+$'), '')}/${raw.replaceFirst(RegExp(r'^/+'), '')}';
}
