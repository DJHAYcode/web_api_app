import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const WebApiApp());
}

class WebApiApp extends StatelessWidget {
  const WebApiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WebApiScreen(),
    );
  }
}

class WebApiScreen extends StatefulWidget {
  const WebApiScreen({super.key});

  @override
  State<WebApiScreen> createState() => _WebApiScreenState();
}

class _WebApiScreenState extends State<WebApiScreen> {
  List<dynamic> regions = [];
  List<dynamic> provinces = [];
  List<dynamic> cities = [];
  List<dynamic> barangays = [];

  @override
  void initState() {
    super.initState();
    fetchRegions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PH Address Selector'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// REGION
            DropdownMenu(
              hintText: "Select Region",
              onSelected: (value) {
                if (value != null) {
                  setState(() {
                    provinces = [];
                    cities = [];
                    barangays = [];
                  });
                  fetchProvinces(value as String);
                }
              },
              dropdownMenuEntries: regions
                  .map((item) => DropdownMenuEntry(
                        value: item['code'],
                        label: item['regionName'],
                      ))
                  .toList(),
            ),

            const SizedBox(height: 10),

            /// PROVINCE
            DropdownMenu(
              hintText: "Select Province",
              onSelected: (value) {
                if (value != null) {
                  setState(() {
                    cities = [];
                    barangays = [];
                  });
                  fetchCities(value as String);
                }
              },
              dropdownMenuEntries: provinces
                  .map((item) => DropdownMenuEntry(
                        value: item['code'],
                        label: item['name'],
                      ))
                  .toList(),
            ),

            const SizedBox(height: 10),

            DropdownMenu(
              hintText: "Select City / Municipality",
              onSelected: (value) {
                if (value != null) {
                  setState(() {
                    barangays = [];
                  });
                  fetchBarangays(value as String);
                }
              },
              dropdownMenuEntries: cities
                  .map((item) => DropdownMenuEntry(
                        value: item['code'],
                        label: item['name'],
                      ))
                  .toList(),
            ),

            const SizedBox(height: 10),

            /// BARANGAY
            DropdownMenu(
              hintText: "Select Barangay",
              dropdownMenuEntries: barangays
                  .map((item) => DropdownMenuEntry(
                        value: item['code'],
                        label: item['name'],
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// FETCH REGIONS
  void fetchRegions() async {
    var url = Uri.parse('https://psgc.gitlab.io/api/regions/');
    var response = await http.get(url);

    if (response.statusCode != 200) return;

    setState(() {
      regions = jsonDecode(response.body) as List;
    });
  }

  /// FETCH PROVINCES
  void fetchProvinces(String regionCode) async {
    var url =
        Uri.parse('https://psgc.gitlab.io/api/regions/$regionCode/provinces/');
    var response = await http.get(url);

    if (response.statusCode != 200) return;

    setState(() {
      provinces = jsonDecode(response.body) as List;
    });
  }

  /// FETCH CITIES / MUNICIPALITIES
  void fetchCities(String provinceCode) async {
    var url = Uri.parse(
        'https://psgc.gitlab.io/api/provinces/$provinceCode/cities-municipalities/');
    var response = await http.get(url);

    if (response.statusCode != 200) return;

    setState(() {
      cities = jsonDecode(response.body) as List;
      barangays = [];
    });
  }

  /// FETCH BARANGAYS
  void fetchBarangays(String cityCode) async {
    var url = Uri.parse(
        'https://psgc.gitlab.io/api/cities-municipalities/$cityCode/barangays/');
    var response = await http.get(url);

    if (response.statusCode != 200) return;

    setState(() {
      barangays = jsonDecode(response.body) as List;
    });
  }
}