
import 'package:senova_front/services/api_service.dart';

class DiscoveryService {
  static const String endpoint = '/api/senova/discover/';

  static Future<List<Map<String, dynamic>>> getProfiles({
    int limit = 10,
    int offset = 0,
  }) async {
    final response = await ApiService.get(
      '$endpoint?limit=$limit&offset=$offset',
      authenticated: true,
    );

    if (response is! Map) {
      throw Exception('Invalid discovery response from server.');
    }

    final results = response['results'];

    if (results is! List) {
      throw Exception('Discovery response does not contain a results list.');
    }

    return results
        .whereType<Map>()
        .map((profile) => Map<String, dynamic>.from(profile))
        .toList();
  }
}
