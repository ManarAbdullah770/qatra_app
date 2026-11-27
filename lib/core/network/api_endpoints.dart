class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://qatra-api.runasp.net';
  static const String neighborhoods = '/api/Neighborhoods';
  static const String reports = '/api/reports';
  static const String incidents = '/api/incidents';

  static String reportFollowup(int id) => '/api/reports/$id/followup';
}
