import 'dart:convert';

import 'package:final_sneaker_store/app.dart';
import 'package:final_sneaker_store/providers/theme_provider.dart';
import 'package:final_sneaker_store/services/local_storage.dart';
import 'package:final_sneaker_store/services/product_api.dart';
import 'package:final_sneaker_store/services/secure_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sampleJson = [
  {
    'id': 1,
    'title': 'Nike Air Everyday',
    'price': 54990,
    'description': 'Everyday sneaker.',
    'category': 'Lifestyle',
    'image': '',
    'rating': {'rate': 4.8, 'count': 214},
  },
  {
    'id': 2,
    'title': 'Cloud Runner',
    'price': 47990.5,
    'description': 'Daily trainer.',
    'category': 'Running',
    'image': '',
    'rating': {'rate': 4.5, 'count': 163},
  },
  {
    'id': 3,
    'title': 'Forest Trail',
    'price': 69990,
    'description': 'Trail shoe.',
    'category': 'Trail',
    'image': '',
    'rating': {'rate': 4.6, 'count': 98},
  },
];

/// API whose responses are scripted per call: true = 200 OK, false = 503.
ProductApi scriptedApi(List<bool> results) {
  var call = 0;
  return ProductApi(
    client: MockClient((_) async {
      final ok = call < results.length ? results[call] : results.last;
      call++;
      return ok
          ? http.Response.bytes(utf8.encode(jsonEncode(sampleJson)), 200)
          : http.Response('down', 503);
    }),
  );
}

Future<LocalStorage> freshStorage([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return LocalStorage(await SharedPreferences.getInstance());
}

SneakerStoreApp buildApp({
  required LocalStorage storage,
  ProductApi? api,
  Stream<Uri>? deepLinks,
}) {
  FlutterSecureStorage.setMockInitialValues({});
  return SneakerStoreApp(
    storage: storage,
    themeProvider: ThemeProvider(storage),
    api: api ?? scriptedApi([true]),
    secureStore: SecureStore(),
    deepLinks: deepLinks ?? const Stream.empty(),
    searchDebounce: const Duration(milliseconds: 300),
  );
}
