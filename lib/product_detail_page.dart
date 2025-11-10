// lib/product_detail_page.dart
import 'package:flutter/material.dart';
import 'purchase_summary_page.dart';
import 'main.dart';

class ProductDetailPage extends StatelessWidget {
  final Listing listing;
  const ProductDetailPage({super.key, required this.listing});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plot Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ImagesCarousel(images: listing.images),
          const SizedBox(height: 12),
          Text(listing.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('${listing.location} • ${listing.type} (${listing.duration})',
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 10),
          Text(listing.description),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: listing.amenities
                .map((a) => Chip(label: Text(a)))
                .toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Price', style: TextStyle(fontWeight: FontWeight.w600)),
              Text('₹${listing.price}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PurchaseSummaryPage(listing: listing),
                ),
              );
            },
            child: const Text('Proceed to Summary'),
          )
        ],
      ),
    );
  }
}

class _ImagesCarousel extends StatefulWidget {
  final List<String> images;
  const _ImagesCarousel({required this.images});
  @override
  State<_ImagesCarousel> createState() => _ImagesCarouselState();
}

class _ImagesCarouselState extends State<_ImagesCarousel> {
  int index = 0;
  final controller = PageController();

  @override
  void dispose() { controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final imgs = widget.images;
    if (imgs.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.landscape, size: 64, color: Colors.white70),
      );
    }
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: controller,
            itemCount: imgs.length,
            onPageChanged: (i) => setState(() => index = i),
            itemBuilder: (_, i) => ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(imgs[i], fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(imgs.length, (i) {
            final active = i == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 12 : 8,
              height: active ? 12 : 8,
              decoration: BoxDecoration(
                color: active ? Colors.teal : Colors.grey.shade400,
                shape: BoxShape.circle,
              ),
            );
          }),
        )
      ],
    );
  }
}
