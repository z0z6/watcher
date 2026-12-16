import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';
import 'store.dart';

/// Pobieranie feedu. Zapytanie warunkowe (ETag / If-None-Match): gdy feed się nie zmienił, serwer odpowiada 304
/// bez treści - aplikacja otwarta przez cały dzień nie ściąga ~100 kB co 3 minuty, a zadanie w tle co 15 minut.
class FeedService {
  static const maxBytes = 5 * 1024 * 1024;   // feed to ~100 kB; większa odpowiedź to błąd albo podmiana
  static Feed? _mem;                          // ostatni sparsowany feed (304 = bez ponownego parsowania)

  static Future<Feed> fetch(String url) async {
    final uri = checkedFeedUri(url);
    final etag = await Store.loadFeedEtag(url);
    final cached = _mem ?? await FeedService.cached();
    final r = await http.get(uri, headers: {
      if (etag != null && cached != null) 'If-None-Match': etag,
    }).timeout(const Duration(seconds: 20));
    if (r.statusCode == 304 && cached != null) return _mem = cached;
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    if (r.bodyBytes.length > maxBytes) throw Exception('Feed za duży (${r.bodyBytes.length} B)');
    final body = utf8.decode(r.bodyBytes);
    final feed = Feed.fromJson(jsonDecode(body) as Map<String, dynamic>);   // walidacja przed zapisem
    await Store.saveFeedCache(body);
    await Store.saveFeedEtag(url, r.headers['etag']);
    return _mem = feed;
  }

  static Future<Feed?> cached() async {
    try {
      final raw = await Store.loadFeedCache();
      return raw == null ? null : Feed.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;   // uszkodzona kopia nie może zablokować startu aplikacji
    }
  }
}

/// Feed musi przyjść przez HTTPS: po zwykłym HTTP ktoś w tej samej sieci (np. publiczne Wi-Fi) mógłby
/// podmienić alerty. Wyjątek: adresy lokalne do testów backendu na własnym komputerze.
Uri checkedFeedUri(String url) {
  final u = Uri.tryParse(url.trim());
  if (u == null || u.host.isEmpty) throw const FormatException('Niepoprawny adres feedu');
  final local = u.host == 'localhost' || u.host == '127.0.0.1';
  if (u.scheme != 'https' && !(u.scheme == 'http' && local)) {
    throw const FormatException('Adres feedu musi zaczynać się od https://');
  }
  return u;
}
