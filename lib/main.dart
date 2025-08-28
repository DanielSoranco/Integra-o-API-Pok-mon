import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() {
  runApp(const PokedexApp());
}

class PokedexApp extends StatelessWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokédex Flutter',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: const HomePage(),
    );
  }
}

class Pokemon {
  final String name;
  final int id;
  final String imageUrl;

  Pokemon({required this.name, required this.id, required this.imageUrl});

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    final url = json['url'] as String;
    final id = int.parse(url.split('/')[6]);
    final imageUrl =
        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';

    return Pokemon(
      name: json['name'],
      id: id,
      imageUrl: imageUrl,
    );
  }

  String get formattedName =>
      name[0].toUpperCase() + name.substring(1);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Dio _dio = Dio();
  List<Pokemon> allPokemons = [];
  List<Pokemon> filteredPokemons = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPokemons();
  }

  Future<void> fetchPokemons() async {
    try {
      final response = await _dio.get('https://pokeapi.co/api/v2/pokemon?limit=150');
      final List results = response.data['results'];

      final pokemons = results.map((e) => Pokemon.fromJson(e)).toList();

      setState(() {
        allPokemons = List<Pokemon>.from(pokemons);
        filteredPokemons = allPokemons;
        isLoading = false;
      });
    } catch (e) {
      print('Erro ao buscar dados: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  void filterPokemons(String query) {
    final result = allPokemons.where((pokemon) {
      return pokemon.name.toLowerCase().contains(query.toLowerCase());
    }).toList();
    setState(() {
      filteredPokemons = result;
    });
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Pokédex Flutter'),
    ),
    body: isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  onChanged: filterPokemons,
                  decoration: const InputDecoration(
                    labelText: 'Buscar Pokémon',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(
                child: filteredPokemons.isEmpty
                    ? const Center(
                        child: Text(
                          'Nenhum Pokémon encontrado 😢',
                          style: TextStyle(fontSize: 18),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 3 / 4,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: filteredPokemons.length,
                        itemBuilder: (context, index) {
                          final pokemon = filteredPokemons[index];
                          return Card(
                            elevation: 4,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('#${pokemon.id}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                Image.network(
                                  pokemon.imageUrl,
                                  height: 100,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  pokemon.formattedName,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
  );
}
}