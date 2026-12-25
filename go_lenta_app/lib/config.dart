/// Настройки сервера заявок.
///
/// Адрес и ключ задаются при сборке приложения:
/// flutter build apk --dart-define=ORDER_API=https://адрес --dart-define=ORDER_API_KEY=ключ
///
/// Если адрес не задан, приложение работает по-старому: открывает WhatsApp.
class AppConfig {
  const AppConfig._();

  static const String orderApi = String.fromEnvironment('ORDER_API');
  static const String orderApiKey = String.fromEnvironment('ORDER_API_KEY');

  /// Метка сборки. Видна в форме заявки: по ней понятно, какая версия стоит.
  static const String buildStamp = String.fromEnvironment('BUILD_STAMP');

  static bool get orderApiReady =>
      orderApi.isNotEmpty && orderApiKey.isNotEmpty;
}
