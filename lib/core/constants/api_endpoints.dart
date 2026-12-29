class ApiEndpoints {
  static const String baseUrl = 'http://192.168.31.123:8000/api/v1';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';

  // Users
  static const String me = '/users/me';

  // AI
  static const String aiTextQuery = '/ai/text-query';
  static const String textQuery = '/ai/text-query';
  static const String voiceQuery = '/ai/voice-query';

  // Devices
  static const String devices = '/devices';

  // Reminders
  static const String reminders = '/reminders';

  // Memory
  static const String memory = '/memory';
}
