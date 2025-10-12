import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Country & Continent Search',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const CountryContinentNetworkPage(),
    );
  }
}

class CountryContinentNetworkPage extends StatefulWidget {
  const CountryContinentNetworkPage({super.key});

  @override
  State<CountryContinentNetworkPage> createState() =>
      _CountryContinentNetworkPageState();
}

class _CountryContinentNetworkPageState
    extends State<CountryContinentNetworkPage> {
  final TextEditingController _controller = TextEditingController();
  List<dynamic> displayCountries = [];
  bool isLoading = false;
  String? selectedFavorite;

  final List<String> continents = [
    "Africa",
    "Americas",
    "Asia",
    "Europe",
    "Oceania"
  ];
  final List<String> favoriteCountries = [
    "Ethiopia",
    "USA",
    "India",
    "Canada",
    "Japan",
    "Germany",
    "Australia"
  ];

  int? highlightedIndex;

  Future<void> search(String query) async {
    query = query.trim();
    if (query.isEmpty) {
      setState(() => displayCountries = []);
      return;
    }

    setState(() {
      isLoading = true;
      displayCountries = [];
    });

    String url = '';
    if (continents.map((e) => e.toLowerCase()).contains(query.toLowerCase())) {
      url = 'https://restcountries.com/v3.1/region/${query.toLowerCase()}';
    } else {
      url = 'https://restcountries.com/v3.1/name/${query.toLowerCase()}';
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() => displayCountries = data);
      } else {
        setState(() => displayCountries = []);
      }
    } catch (e) {
      setState(() => displayCountries = []);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget countryCard(dynamic country, int index) {
    final name = country['name']['common'] ?? '';
    final capital = country['capital'] != null
        ? (country['capital'] as List).join(', ')
        : 'N/A';
    final population = country['population'] ?? 'N/A';
    final languages = country['languages'] != null
        ? (country['languages'] as Map).values.join(', ')
        : 'N/A';
    final flag = country['flags'] != null ? country['flags']['png'] : null;

    final isHighlighted = highlightedIndex == index;
    bool isHovered = false;

    return StatefulBuilder(
      builder: (context, setHoverState) {
        return MouseRegion(
          onEnter: (_) {
            if (kIsWeb) setHoverState(() => isHovered = true);
          },
          onExit: (_) {
            if (kIsWeb) setHoverState(() => isHovered = false);
          },
          child: GestureDetector(
            onTap: () {
              setState(() {
                highlightedIndex = index;
              });
              Future.delayed(const Duration(milliseconds: 800), () {
                setState(() {
                  highlightedIndex = null;
                });
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              decoration: BoxDecoration(
                color: isHighlighted
                    ? Colors.blue[100]
                    : isHovered
                    ? Colors.blue[50]
                    : Colors.white,
                border: Border.all(
                  color: isHighlighted ? Colors.blue : Colors.grey.shade300,
                  width: isHighlighted ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (flag != null)
                    Image.network(
                      flag,
                      height: 40,
                      width: 60,
                      fit: BoxFit.contain,
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text('Capital: $capital',
                            style: const TextStyle(fontSize: 12)),
                        Text('Population: $population',
                            style: const TextStyle(fontSize: 12)),
                        Text('Languages: $languages',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = [...favoriteCountries, ...continents];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Center(child: Text("Explore Countries")),
        backgroundColor: Colors.blue,
        toolbarHeight: 60,
      ),
      body: Column(
        children: [
          Container(
            height: 20,
            width: double.infinity,
            color: Colors.blue,
          ),

          // Search Row
          Container(
            width: double.infinity,
            color: Colors.blue,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Search Field
                Container(
                  width: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<String>.empty();
                      }
                      return suggestions.where((option) => option
                          .toLowerCase()
                          .contains(textEditingValue.text.toLowerCase()));
                    },
                    fieldViewBuilder:
                        (context, controller, focusNode, onEditingComplete) {
                      _controller.text = controller.text;
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          labelText: "Search a country...",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      );
                    },
                    onSelected: (value) {
                      _controller.text = value;
                      search(value);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => search(_controller.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text("Search"),
                ),
                const SizedBox(width: 8),
                // Favorite Dropdown
                Container(
                  width: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selectedFavorite,
                    hint: const Center(child: Text("ALL")),
                    items: favoriteCountries
                        .map((e) => DropdownMenuItem(
                      value: e,
                      child: Center(child: Text(e)),
                    ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedFavorite = value;
                        if (value != null) {
                          _controller.text = value;
                          search(value);
                        }
                      });
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (isLoading)
            const CircularProgressIndicator(),
          if (!isLoading && displayCountries.isEmpty)
            const Text(
              "Failed to fetch countries.",
              textAlign: TextAlign.center,
              style:
              TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),

          if (!isLoading && displayCountries.isNotEmpty)
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: displayCountries.length,
                itemBuilder: (context, index) =>
                    countryCard(displayCountries[index], index),
              ),
            ),
        ],
      ),
    );
  }
}
