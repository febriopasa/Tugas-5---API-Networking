import 'dart:convert';
import 'package:http/http.dart' as http;
import '/models/country_model.dart';

class CountryAPIService {
  // URL utama dari API dengan field tertentu (nama, ibu kota, bendera, wilayah, populasi)
  static const String baseURL = 'https://restcountries.com/v3.1/all?fields=name,capital,flags,region,population';

  // Method untuk mengambil data pengguna dari API
  static Future<List<Country>> fetchCountries() async {
    try {
      final response = await http.get(
        Uri.parse(baseURL),
        headers: {
          // Tambahkan header agar request tidak diblokir oleh Cloudflare
          'User-Agent': 'Mozilla/5.0 (compatible; FlutterApp/1.0; +https://example.com)',
          'Accept': 'application/json',
        },
      );

      print('Status code: ${response.statusCode}');

      // Jika berhasil (status code 200), ubah JSON menjadi daftar objek Country
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((item) => Country.fromJson(item)).toList();
      } else {
        // Jika gagal, lempar exception dengan kode status
        throw Exception(
            'Gagal mengambil data negara (status: ${response.statusCode})');
      }
    } catch (e) {
      // Tangani error yang mungkin terjadi selama proses pengambilan data
      throw Exception('Terjadi kesalahan saat mengambil data: $e');
    }
  }
}
