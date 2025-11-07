import 'dart:convert';
import 'package:http/http.dart' as http;
import 'unsplash_service.dart';

class OverpassService {
  static const String _baseUrl = 'https://overpass-api.de/api/interpreter';

  static Future<List<Map<String, dynamic>>> fetchTouristPlaces() async {
    const query = '''
      [out:json];
      area["name"="Daerah Istimewa Yogyakarta"]->.a;
      (
        node["tourism"="attraction"](area.a);
        node["tourism"="museum"](area.a);
        node["tourism"="viewpoint"](area.a);
        node["tourism"="gallery"](area.a);
      );
      out center;
    ''';

    final response = await http
    .post(Uri.parse(_baseUrl), body: {'data': query})
    .timeout(const Duration(seconds: 30));


    if (response.statusCode != 200) {
      throw Exception("Failed to fetch data from Overpass API");
    }

    if (!response.body.trim().startsWith('{')) {
    print("⚠️ Response bukan JSON:\n${response.body}");
    throw Exception("Invalid JSON response from Overpass API");
    }

    


    final data = json.decode(response.body);
    final elements = (data['elements'] as List)
        .where((e) => e['tags'] != null && e['tags']['name'] != null)
        .map((e) => {
              'name': e['tags']['name'],
              'lat': e['lat'],
              'lon': e['lon'],
              'type': e['tags']['tourism'],
            })
        .toList();

    // 🔹 Tambahkan gambar otomatis dari Unsplash API
    for (var place in elements) {
      place['image'] = await UnsplashService.getImageUrl("${place['name']} Yogyakarta");
    }

    return elements;
  }
}
