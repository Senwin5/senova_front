import 'package:senova_front/services/api_service.dart';

class BlueprintService {
  // GET ALL ACTIVE BLUEPRINT QUESTIONS
  static Future<dynamic> getQuestions() async {
    return await ApiService.get(
      '/api/senova/blueprint/questions/',
      authenticated: true,
    );
  }

  // GET THE LOGGED-IN USER'S SAVED BLUEPRINT
  static Future<dynamic> getMyBlueprint() async {
    return await ApiService.get(
      '/api/senova/blueprint/me/',
      authenticated: true,
    );
  }

  // SAVE BLUEPRINT ANSWERS
  static Future<dynamic> saveAnswers({
    required List<Map<String, dynamic>> answers,
  }) async {
    return await ApiService.post(
      '/api/senova/blueprint/me/',
      {
        'answers': answers,
      },
      authenticated: true,
    );
  }

  // GET COMPATIBILITY WITH ANOTHER PROFILE
  static Future<dynamic> getCompatibility(String profileId) async {
    return await ApiService.get(
      '/api/senova/blueprint/compatibility/$profileId/',
      authenticated: true,
    );
  }
}