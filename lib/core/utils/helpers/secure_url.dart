/// Upgrades `http://` API/media URLs to `https://`, except for local
/// development servers, which only speak plain http.
extension SecureUrl on String {
  static final RegExp _localHost = RegExp(
    r'^(localhost|127\.0\.0\.1|10\.\d+\.\d+\.\d+|192\.168\.\d+\.\d+)$',
  );

  String toSecureUrl() {
    if (!startsWith('http://')) return this;
    final host = Uri.tryParse(this)?.host ?? '';
    if (_localHost.hasMatch(host)) return this;
    return replaceFirst('http://', 'https://');
  }
}
