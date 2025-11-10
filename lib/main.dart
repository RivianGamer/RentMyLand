// lib/main.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'search_page.dart';
import 'settings_page.dart';
import 'login_page.dart';
import 'buy_page.dart';
import 'add_plot_page.dart';
import 'bookings_page.dart';
import 'favorites_page.dart';
import 'profile_page.dart';
import 'product_detail_page.dart';


void main() {
  runApp(const LandRentApp());
}

class LandRentApp extends StatelessWidget {
  const LandRentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Land Rent',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedLabelStyle: TextStyle(fontSize: 11),
          unselectedLabelStyle: TextStyle(fontSize: 11),
          type: BottomNavigationBarType.fixed,
        ),
      ),
      home: const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Listing {
  final String id;
  final String title;
  final String description;
  final String location;
  final int price;
  final String type;
  final String duration;
  final List<String> amenities;
  final List<String> images;

  Listing({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.price,
    required this.type,
    required this.duration,
    required this.amenities,
    required this.images,
  });

  factory Listing.fromJson(Map<String, dynamic> j) {
    return Listing(
      id: j['id']?.toString() ?? '',
      title: j['title'] ?? '',
      description: j['description'] ?? '',
      location: j['location'] ?? '',
      price: (j['price'] is int)
          ? j['price']
          : int.tryParse(j['price']?.toString() ?? '') ?? 0,
      type: j['type'] ?? '',
      duration: j['duration'] ?? '',
      amenities: List<String>.from((j['amenities'] ?? []).map((e) => e.toString())),
      images: List<String>.from((j['images'] ?? []).map((e) => e.toString())),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 2; // default to Home in the center
  final TextEditingController _searchController = TextEditingController();

  // listings + carousel state
  List<Listing> _listings = [];
  bool _loadingListings = true;
  final PageController _pageController = PageController(viewportFraction: 0.88);
  int _carouselPage = 0;

  static const List<String> _pageTitles = [
    'Settings',
    'Bookings',
    'Home',
    'Favorites',
    'Profile',
  ];

  @override
  void initState() {
    super.initState();
    _loadListingsFromAssets();
    _pageController.addListener(() {
      final page = _pageController.page ?? 0.0;
      final round = page.round();
      if (round != _carouselPage) {
        setState(() => _carouselPage = round);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadListingsFromAssets() async {
    setState(() => _loadingListings = true);
    try {
      final raw = await rootBundle.loadString('assets/data/listings.json');
      final list = json.decode(raw) as List<dynamic>;
      _listings = list.map((e) => Listing.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('Error loading listings: $e');
      _listings = [];
    } finally {
      setState(() => _loadingListings = false);
    }
  }

  void _onNavTapped(int idx) {
  if (idx == 0) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage()));
    return;
  } else if (idx == 1) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const BookingsPage()));
    return;
  } else if (idx == 3) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesPage()));
    return;
  } else if (idx == 4) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
  return;
}

  setState(() {
    _selectedIndex = idx;
  });
}

  Widget _buildTopSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search land...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  FocusScope.of(context).unfocus(); // hide keyboard
                  Navigator.push(context, MaterialPageRoute(builder: (_) => SearchPage(query: value.trim())));
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarousel() {
    if (_loadingListings) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_listings.isEmpty) {
      return SizedBox(
        height: 180,
        child: Center(child: Text('No offers available', style: TextStyle(color: Colors.grey[700]))),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _listings.length,
            itemBuilder: (context, index) {
              final listing = _listings[index];
              final image = (listing.images.isNotEmpty && listing.images.first.startsWith('assets/'))
                  ? listing.images.first
                  : null;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 6),
                child: GestureDetector(
                  onTap: () {
                    // Quick navigation: show search page with listing title as query
                    Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => ProductDetailPage(listing: listing)),
);

                  },
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      children: [
                        // Left thumbnail
                        if (image != null)
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(14),
                              bottomLeft: Radius.circular(14),
                            ),
                            child: Image.asset(
                              image,
                              width: 140,
                              height: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Container(
                            width: 140,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(14),
                                bottomLeft: Radius.circular(14),
                              ),
                              color: Colors.grey[300],
                            ),
                            child: const Icon(Icons.landscape, size: 48, color: Colors.white70),
                          ),

                        // Right content
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(listing.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 6),
                                Text('${listing.location} • ${listing.type}', style: TextStyle(color: Colors.grey[700])),
                                const SizedBox(height: 8),
                                Text(listing.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                                const SizedBox(height: 8),
                                Text('₹${listing.price}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Page indicator (dots)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_listings.length, (i) {
              final active = i == _carouselPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 12 : 8,
                height: active ? 12 : 8,
                decoration: BoxDecoration(
                  color: active ? Colors.teal : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(6),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildBlankMainArea() {
    return Expanded(
      child: Center(
        child: Opacity(
          opacity: 0.5,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              SizedBox(height: 8),
              
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _pageTitles[_selectedIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
        elevation: 0.5,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopSearchBar(context),
            const SizedBox(height: 8),
            _buildCarousel(), // ← swipeable carousel of pre-made listings
            const SizedBox(height: 12),
            _buildBlankMainArea(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
          BottomNavigationBarItem(icon: Icon(Icons.event_note), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Fav'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddPlotPage()),
    );
  },
  backgroundColor: Colors.teal,
  child: const Icon(Icons.add),
),
    );
  }
}
