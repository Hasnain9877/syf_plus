import 'dart:io';

import 'package:dio/dio.dart';

import '../../utils/constant.dart';
import '../../core/network/api_client.dart';
import '../../core/network/upload/upload_service.dart';
import '../models/event_model.dart';
import '../models/event_banner.dart';

class EventApiService {
  EventApiService({Dio? dio})
    : _dio = dio ?? ApiClient.create(baseUrl: Constant.eventsBaseUrl).dio;

  final Dio _dio;

  Options get _options => Options(
    headers: {
      'Accept': 'application/json',
      'X-Social-User-ID': Constant.userID ?? 'guest',
      'X-Social-User-Name': Constant.fullName ?? 'Guest',
      'X-Social-User-Email': Constant.email ?? '',
    },
  );


  Future<List<EventBanner>> banners() async {
    try {
      final response=await _dio.get('banners',options:_options);
      final raw=response.data is Map ? (response.data['data']??[]) : response.data;
      return (raw as List).map((e)=>EventBanner.fromJson(Map<String,dynamic>.from(e))).toList();
    } catch (_) { return const []; }
  }

  Future<List<EventModel>> events({
    String? query,
    String? category,
    double? latitude,
    double? longitude,
    double? radiusKm,
  }) async {
    try {
      final response = await _dio.get(
        '',
        queryParameters: {
          if (query?.isNotEmpty == true) 'search': query,
          if (category?.isNotEmpty == true && category != 'All')
            'category': category,
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
          if (latitude != null && longitude != null)
            'radius_km': radiusKm ?? 25,
        },
        options: _options,
      );
      final raw = response.data is Map
          ? (response.data['data'] ?? response.data['events'])
          : response.data;
      return (raw as List)
          .map((item) => EventModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> details(int id) async {
    final response = await _dio.get('$id', options: _options);
    return Map<String, dynamic>.from(
      response.data is Map && response.data['data'] != null
          ? response.data['data']
          : response.data,
    );
  }

  Future<List<String>> categories() async {
    try {
      final response = await _dio.get('categories', options: _options);
      final raw = response.data is Map
          ? (response.data['data'] ?? [])
          : response.data;
      return [
        'All',
        ...(raw as List).map(
          (item) => item is Map ? '${item['name']}' : '$item',
        ),
      ];
    } catch (_) {
      return const ['All'];
    }
  }

  Future<Map<String, dynamic>> checkout({
    required int eventId,
    required int ticketTierId,
    required int quantity,
  }) async {
    final response = await _dio.post(
      'orders',
      data: {
        'event_id': eventId,
        'ticket_tier_id': ticketTierId,
        'quantity': quantity,
      },
      options: _options,
    );
    return Map<String, dynamic>.from(
      response.data is Map && response.data['data'] != null
          ? response.data['data']
          : response.data,
    );
  }

  Future<Map<String, dynamic>> confirmOrder(int orderId) async {
    final response=await _dio.post('orders/$orderId/confirm',options:_options);
    return Map<String,dynamic>.from(response.data is Map && response.data['data']!=null?response.data['data']:response.data);
  }

  Future<Map<String, dynamic>> orderStatus(int orderId) async {
    final response = await _dio.get(
      'orders/$orderId/status',
      options: _options,
    );
    return Map<String, dynamic>.from(
      response.data is Map && response.data['data'] != null
          ? response.data['data']
          : response.data,
    );
  }

  Future<List<Map<String, dynamic>>> myTickets() async {
    try {
      final response = await _dio.post('my-tickets', options: _options);
      final raw = response.data is Map
          ? (response.data['data'] ?? [])
          : response.data;
      return (raw as List)
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> createEvent({
    required String title,
    required String category,
    required DateTime startsAt,
    required String venue,
    required String city,
    required String description,
    required double ticketPrice,
    required int capacity,
    File? cover,
    ProgressCallback? onProgress,
    String? ticketTypesJson,
    String? speakersJson,
    String? sponsorsJson,
  }) async {
    final fields = <String, dynamic>{
      'title': title,
      'category': category,
      'starts_at': startsAt.toIso8601String(),
      'venue_name': venue,
      'city': city,
      'description': description,
      'ticket_price': ticketPrice,
      'capacity': capacity,
      if (ticketTypesJson != null) 'ticket_types': ticketTypesJson,
      if (speakersJson != null) 'speakers': speakersJson,
      if (sponsorsJson != null) 'sponsors': sponsorsJson,
      'country_iso': 'KE',
      'currency': 'KES',
      'timezone': 'Africa/Nairobi',
      'event_type': 'physical',
    };
    if (cover == null) {
      await _dio.post('create', data: fields, options: _options);
      return;
    }
    await UploadService(dio: _dio).uploadImage(
      endpoint: 'create',
      image: cover,
      field: 'cover',
      fields: fields,
      onProgress: onProgress,
    );
  }

  static final _samples = [
    EventModel(
      id: 1,
      title: 'Nairobi Creators Summit',
      organizerName: 'SYF Events',
      category: 'Business',
      startsAt: DateTime.now().add(const Duration(days: 12)),
      venue: 'KICC',
      city: 'Nairobi',
      coverUrl: '',
      minPrice: 1500,
      currency: 'KES',
      featured: true,
      description:
          'Meet creators, founders and brands for a full day of networking and learning.',
    ),
    EventModel(
      id: 2,
      title: 'Afrobeats Night Live',
      organizerName: 'Pulse Africa',
      category: 'Music',
      startsAt: DateTime.now().add(const Duration(days: 20)),
      venue: 'The Waterfront',
      city: 'Nairobi',
      coverUrl: '',
      minPrice: 2500,
      currency: 'KES',
      featured: true,
      description:
          'A premium live music experience featuring leading African artists.',
    ),
    EventModel(
      id: 3,
      title: 'Tech & Innovation Expo',
      organizerName: 'Future Kenya',
      category: 'Technology',
      startsAt: DateTime.now().add(const Duration(days: 30)),
      venue: 'Sarit Expo Centre',
      city: 'Nairobi',
      coverUrl: '',
      minPrice: 500,
      currency: 'KES',
      description:
          'Explore emerging technology, startups and investment opportunities.',
    ),
  ];

  Future<Map<String,dynamic>> organizerStatus() async {
    final r=await _dio.get('organizer/status', queryParameters: {'user_id': Constant.userID ?? ''}, options:_options);
    return Map<String,dynamic>.from(r.data['data']??{});
  }
  Future<void> applyOrganizer(Map<String,dynamic> data) async { await _dio.post('organizer/apply',data:data,options:_options); }
  Future<Map<String,dynamic>> organizerDashboard() async {
    final r=await _dio.get('organizer/dashboard', queryParameters: {'user_id': Constant.userID ?? ''}, options:_options);
    return Map<String,dynamic>.from(r.data['data']??{});
  }
  Future<void> savePayoutMethod(String method,Map<String,dynamic> details) async {await _dio.post('organizer/payout-method',data:{'payout_method':method,'payout_details':details},options:_options);}
  Future<void> requestEventWithdrawal(double amount) async {await _dio.post('organizer/withdrawals',data:{'amount':amount},options:_options);}
  Future<void> saveOrganizerRole(String name,List<String> permissions) async {await _dio.post('organizer/roles',data:{'name':name,'permissions':permissions},options:_options);}
  Future<List<Map<String,dynamic>>> searchStaffUsers(String q) async {final r=await _dio.get('organizer/staff/search',queryParameters:{'q':q},options:_options);return (r.data['data'] as List).map((e)=>Map<String,dynamic>.from(e)).toList();}
  Future<void> assignOrganizerStaff(int userId,int roleId) async {await _dio.post('organizer/staff',data:{'user_id':userId,'role_id':roleId},options:_options);}
  Future<void> removeOrganizerStaff(int id) async {await _dio.delete('organizer/staff/$id',options:_options);}
  Future<Map<String,dynamic>> scanEventTicket(String code) async {final r=await _dio.post('organizer/scan',data:{'ticket_code':code},options:_options);return Map<String,dynamic>.from(r.data);}

}
