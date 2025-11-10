import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'main.dart';
import 'product_detail_page.dart'; // 👈 go to details first

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<Listing> _favorites = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _loading = true);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/favorite_listings.json');

    if (file.existsSync()) {
      try {
        final data = json.decode(await file.readAsString());
        _favorites = (data as List)
            .map((e) => Listing.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } catch (e) {
        debugPrint('❌ Failed to load favorites: $e');
        _favorites = [];
      }
    } else {
      _favorites = [];
    }

    setState(() => _loading = false);
  }

  Future<void> _openDetails(Listing l) async {
    // Navigate to details; when we come back, refresh in case favorite was toggled.
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailPage(listing: l)),
    );
    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Favorites')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
              ? const Center(child: Text('No favorites yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _favorites.length,
                  itemBuilder: (_, i) {
                    final l = _favorites[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: (l.images.isNotEmpty)
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  l.images.first,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Icon(Icons.landscape, color: Colors.teal),
                        title: Text(l.title),
                        subtitle: Text('${l.location} • ₹${l.price}'),
                        onTap: () => _openDetails(l),
                        trailing: IconButton(
                          tooltip: 'Remove',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            // quick remove from favorites
                            final dir = await getApplicationDocumentsDirectory();
                            final file = File('${dir.path}/favorite_listings.json');
                            if (file.existsSync()) {
                              try {
                                final raw = await file.readAsString();
                                final list = (raw.trim().isEmpty)
                                    ? <dynamic>[]
                                    : (json.decode(raw) as List);
                                list.removeWhere((e) => e['id'] == l.id);
                                await file.writeAsString(json.encode(list), flush: true);
                              } catch (e) {
                                debugPrint('Failed removing favorite: $e');
                              }
                            }
                            await _loadFavorites();
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
