//Deklarasi atribut dari data yang akan digunakan dalam aplikasi
class Country {
  final String name;
  final String capital;
  final String flag;
  final String region;
  final int population;

  // Konstruktor untuk inisialisasi objek Country
  Country({
    required this.name,
    required this.capital,
    required this.flag,
    required this.region,
    required this.population,
  });

  // Membuat objek Country dari data JSON. (mengubah bentuk JSON ke dalam format model)
  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      name: json['name']['common'] ?? 'Tidak diketahui',
      capital: (json['capital'] != null && json['capital'].isNotEmpty)
          ? json['capital'][0]
          : 'Tidak ada',
      flag: json['flags']['png'] ?? '',
      region: json['region'] ?? 'Tidak diketahui',
      population: json['population'] ?? 0,
    );
  }
}
