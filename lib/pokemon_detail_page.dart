import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PokemonDetailPage extends StatefulWidget {
  const PokemonDetailPage({super.key, required this.name});

  final String name;

  @override
  State<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends State<PokemonDetailPage> {
  late Future<Map<String, dynamic>> _detail;

  @override
  void initState() {
    super.initState();
    _detail = _fetchDetail();
  }

  Future<Map<String, dynamic>> _fetchDetail() async {
    final response = await http
        .get(Uri.parse('https://pokeapi.co/api/v2/pokemon/${widget.name}/'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil detail Pokémon');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _detail,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Gagal memuat detail Pokémon.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _detail = _fetchDetail();
                      });
                    },
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!;
          final imageUrl = data['sprites']['front_default'] as String?;
          final types = data['types'] as List<dynamic>;
          final stats = data['stats'] as List<dynamic>;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (imageUrl != null)
                Image.network(
                  imageUrl,
                  height: 160,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 160,
                    child: Icon(Icons.image_not_supported_outlined, size: 64),
                  ),
                )
              else
                const SizedBox(
                  height: 160,
                  child: Icon(Icons.image_not_supported_outlined, size: 64),
                ),
              Text(
                '#${data['id']} ${data['name']}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: types.map((type) {
                  return Chip(label: Text(type['type']['name'] as String));
                }).toList(),
              ),
              const SizedBox(height: 20),
              // PokéAPI menyimpan tinggi dalam desimeter dan berat dalam hektogram.
              Text('Tinggi: ${data['height'] / 10} m'),
              const SizedBox(height: 8),
              Text('Berat: ${data['weight'] / 10} kg'),
              const SizedBox(height: 24),
              Text('Statistik', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ...stats.map((stat) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(stat['stat']['name'] as String),
                  trailing: Text('${stat['base_stat']}'),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
