/// Dónde está el servicio web de constancias (spec 006, D-040).
///
/// - Emulador Android: `http://10.0.2.2:3000` (la computadora de desarrollo).
/// - Teléfono físico: `flutter run --dart-define=API_URL=http://<IP-de-la-PC>:3000`.
/// - `URL_PUBLICA` (opcional): dirección que se imprime en el PDF para que el
///   cliente verifique el reporte. Sin ella, el PDF lleva solo el código
///   (una dirección como 10.0.2.2 no le sirve a nadie fuera de la demo).
abstract final class ApiConfig {
  static const baseUrl =
      String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:3000');

  static const _urlPublica = String.fromEnvironment('URL_PUBLICA');

  /// Para copiar el enlace desde la app (demo: la computadora de desarrollo).
  static String get urlVerificacion =>
      '${_urlPublica.isEmpty ? baseUrl : _urlPublica}/verificar';

  /// Para imprimir en el PDF; `null` si no hay dirección pública.
  static String? get urlVerificacionPublica =>
      _urlPublica.isEmpty ? null : '$_urlPublica/verificar';

  static const tiempoMaximo = Duration(seconds: 8);
}
