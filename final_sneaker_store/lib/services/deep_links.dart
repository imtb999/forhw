/// Turns narxoz://store/product/7 into the GoRouter location /product/7.
/// Returns null for any link the app does not understand.
String? locationForDeepLink(Uri uri) {
  if (uri.scheme != 'narxoz' || uri.host != 'store') return null;
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.length == 2 && segments.first == 'product') {
    final id = int.tryParse(segments[1]);
    if (id != null && id > 0) return '/product/$id';
  }
  if (segments.isEmpty) return '/shop';
  if (segments.length == 1 && segments.first == 'cart') return '/cart';
  return null;
}
