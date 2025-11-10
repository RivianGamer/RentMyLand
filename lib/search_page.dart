import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'buy_page.dart'; // to open the buy screen
import 'main.dart'; // for Listing model
import 'product_detail_page.dart';
class SearchPage extends StatefulWidget {
  final String query;
  const SearchPage({super.key, required this.query});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  List<Listing> _allListings = [];
  List<Listing> _results = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadListings();
  }

  /// Loads both built-in (assets) and user-created listings from local storage.
  Future<void> _loadListings() async {
    setState(() => _loading = true);
    try {
      // Load built-in listings
      final raw = await rootBundle.loadString('assets/data/listings.json');
      final List<dynamic> builtIn = json.decode(raw);

      // Load locally created listings
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/user_listings.json');
      List<dynamic> userListings = [];
      if (file.existsSync()) {
        try {
          userListings = json.decode(await file.readAsString());
          debugPrint('Loaded ${userListings.length} user listings');
        } catch (e) {
          debugPrint('Error reading user listings: $e');
        }
      } else {
        debugPrint('No user_listings.json found.');
      }

      final all = [...builtIn, ...userListings];
      _allListings =
          all.map((e) => Listing.fromJson(e as Map<String, dynamic>)).toList();
      _applySearch();
    } catch (e) {
      debugPrint('Error loading listings: $e');
      _allListings = [];
      _results = [];
    } finally {
      setState(() => _loading = false);
    }
  }

  void _applySearch() {
    final q = widget.query.trim().toLowerCase();
    if (q.isEmpty) {
      _results = _allListings;
    } else {
      _results = _allListings
          .where((l) =>
              l.title.toLowerCase().contains(q) ||
              l.description.toLowerCase().contains(q) ||
              l.location.toLowerCase().contains(q))
          .toList();
    }
    setState(() {});
  }

  Widget _listingThumbnail(Listing l) {
    final hasImage = l.images.isNotEmpty;
    final imgPath = hasImage ? l.images.first : null;

    if (imgPath != null && imgPath.startsWith('assets/')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          imgPath,
          width: 88,
          height: 64,
          fit: BoxFit.cover,
        ),
      );
    }

    // fallback placeholder
    return Container(
      width: 88,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[300],
      ),
      child: const Icon(Icons.landscape, size: 36, color: Colors.white70),
    );
  }

  Widget _buildResultCard(Listing l) {
    return InkWell(
      onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ProductDetailPage(listing: l)),
  );
},
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _listingThumbnail(l),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(
                      '${l.location} • ${l.type} • ${l.duration}',
                      style: TextStyle(color: Colors.grey[700], fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text('₹${l.price}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsList() {
    if (_loading) {
      return const Expanded(child: Center(child: CircularProgressIndicator()));
    }
    if (_results.isEmpty) {
      return Expanded(
        child: Center(
          child: Text('No results found for "${widget.query}"',
              style: const TextStyle(fontSize: 16)),
        ),
      );
    }
    return Expanded(
      child: ListView.builder(
        itemCount: _results.length,
        itemBuilder: (_, i) => _buildResultCard(_results[i]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Results for "${widget.query}"')),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildResultsList(),
          ],
        ),
      ),
    );
  }
}
