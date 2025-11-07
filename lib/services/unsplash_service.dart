import 'dart:convert';
import 'package:http/http.dart' as http;

class UnsplashService {
  // Access key dari unsplash
  static const String _accessKey = 'epBHn0v0CBLDmhOBOYJS4gtE5sZurWFX0BTJoghx9dM'; // 🔹 Ganti dengan API Key kamu
  static const String _baseUrl = 'https://api.unsplash.com/search/photos';

  static Future<String> getImageUrl(String query) async {
    try {
      final url = Uri.parse("$_baseUrl?query=$query&client_id=$_accessKey&per_page=1");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          return data['results'][0]['urls']['regular'];
        }
      }
      return 'https://upload.wikimedia.org/wikipedia/commons/1/14/No_Image_Available.jpg'; // fallback image
    } catch (e) {
      print("❌ Unsplash error: $e");
      return 'https://upload.wikimedia.org/wikipedia/commons/1/14/No_Image_Available.jpg';
    }
  }
}
