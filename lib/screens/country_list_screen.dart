import 'package:flutter/material.dart';
import '/models/country_model.dart';
import '/services/country_api_service.dart';
import 'package:intl/intl.dart';

// Widget utama untuk menampilkan daftar negara dengan fitur pencarian dan filter region
class CountryListScreen extends StatefulWidget {
  const CountryListScreen({super.key});

  @override
  State<CountryListScreen> createState() => _CountryListScreenState();
}

// State utama yang mengatur logika data dan tampilan daftar negara
class _CountryListScreenState extends State<CountryListScreen> {
  // Future untuk mengambil data negara dari API
  late Future<List<Country>> countriesFuture;

  // List untuk menyimpan semua data negara dan hasil filter
  List<Country> allCountries = [];
  List<Country> filteredCountries = [];

  // Controller untuk input teks pencarian
  final TextEditingController searchController = TextEditingController();

  // Formatter angka untuk menampilkan populasi dalam format ribuan (Indonesia)
  final NumberFormat formatter = NumberFormat.decimalPattern('id');

  // Variabel untuk menyimpan region yang dipilih
  String selectedRegion = 'Semua';

  // Inisialisasi awal: memanggil API untuk ambil data negara
  @override
  void initState() {
    super.initState();
    countriesFuture = CountryAPIService.fetchCountries();
  }

  // Fungsi untuk memfilter negara berdasarkan nama, ibu kota, dan region
  void _filterCountries(String query) {
    final keyword = query.toLowerCase();
    setState(() {
      filteredCountries = allCountries.where((country) {
        final matchSearch = country.name.toLowerCase().contains(keyword) ||
            country.capital.toLowerCase().contains(keyword);
        final matchRegion = selectedRegion == 'Semua' ||
            country.region.toLowerCase() == selectedRegion.toLowerCase();
        return matchSearch && matchRegion;
      }).toList();
    });
  }

  // Fungsi untuk mengganti filter region
  void _filterByRegion(String region) {
    setState(() {
      selectedRegion = region;
      _filterCountries(searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar Negara Dunia',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
      ),

      // FutureBuilder Menunggu data dari API
      body: FutureBuilder<List<Country>>(
        future: countriesFuture,
        builder: (context, snapshot) {
          // Jika data masih dimuat
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Jika terjadi error
          else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          // jika data kosong
          else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada data'));
          }
          // Jika data berhasil dimuat
          else {
            allCountries = snapshot.data!;
            final countries =
            filteredCountries.isEmpty ? allCountries : filteredCountries;

            // Membuat daftar region unik untuk dropdown filter
            final regions = [
              'Semua',
              ...{for (var c in allCountries) c.region}.where((r) => r.isNotEmpty)
            ];

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          onChanged: _filterCountries,
                          decoration: InputDecoration(
                            hintText: 'Cari negara atau ibu kota...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(
                                  color: Colors.grey.shade300, width: 1),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Dropdown Untuk memilih region
                      DropdownButton<String>(
                        value: selectedRegion,
                        items: regions
                            .map((region) => DropdownMenuItem(
                          value: region,
                          child: Text(region),
                        ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) _filterByRegion(value);
                        },
                        style: const TextStyle(fontSize: 14, color: Colors.black87),
                        underline: Container(),
                        icon: const Icon(Icons.filter_list, color: Colors.blueAccent),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    itemCount: countries.length,
                    itemBuilder: (context, index) {
                      final country = countries[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              country.flag,
                              width: 55,
                              height: 35,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(
                            country.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            '${country.capital} • ${country.region}\n'
                                'Populasi: ${formatter.format(country.population)} jiwa',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                          ),
                          isThreeLine: true,
                          trailing:
                          const Icon(Icons.public, color: Colors.blueAccent),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}
