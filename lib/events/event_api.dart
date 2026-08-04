import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../utils/constant.dart';
import 'event_models.dart';

class EventApi {
  final Dio dio;
  EventApi({Dio? dio}) : dio = dio ?? ApiClient.instance.dio;
  String get base => '${Constant.baseurl}events/';
  Options get options => Options(
    headers: {
      'Accept': 'application/json',
      if ((Constant.webToken ?? '').isNotEmpty)
        'Authorization': 'Bearer ${Constant.webToken}',
    },
  );
  Future<Map<String, dynamic>> home() async => Map<String, dynamic>.from(
    (await dio.get('${base}home', options: options)).data as Map,
  );
  Future<SyfEvent> detail(int id) async {
    final b = Map<String, dynamic>.from(
      (await dio.get('$base$id', options: options)).data as Map,
    );
    return SyfEvent.fromJson(Map<String, dynamic>.from(b['data'] as Map));
  }

  Future<void> save(int id) async {
    await dio.post(
      '${base}save',
      data: {'user_id': Constant.userID, 'event_id': id},
      options: options,
    );
  }

  Future<void> order(int eventId, int ticketTypeId, int qty) async {
    await dio.post(
      '${base}orders',
      data: {
        'user_id': Constant.userID,
        'event_id': eventId,
        'items': [
          {'ticket_type_id': ticketTypeId, 'quantity': qty},
        ],
      },
      options: options,
    );
  }

  Future<List<Map<String, dynamic>>> myTickets() async {
    final b = Map<String, dynamic>.from(
      (await dio.post(
            '${base}my-tickets',
            data: {'user_id': Constant.userID},
            options: options,
          )).data
          as Map,
    );
    return (b['data'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
