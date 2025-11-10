import 'package:flutter/material.dart';
import 'main.dart';
import 'purchase_summary_page.dart';

class ProductDetailPage extends StatelessWidget {
  final Listing listing;
  const ProductDetailPage({super.key, required this.listing});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plot Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (listing.images.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  listing.images.first,
                  height: 200, width: double.infinity, fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 12),
            Text(listing.title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text('${listing.location} • ${listing.type} (${listing.duration})',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 10),
            Text(listing.description),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: listing.amenities.map((a) => Chip(label: Text(a))).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Price', style: TextStyle(fontWeight: FontWeight.w600)),
                Text('₹${listing.price}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // NOTE: we DO NOT pass paymentMethod here. Summary page handles it.
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PurchaseSummaryPage(listing: listing),
                    ),
                  );
                },
                child: const Text('Proceed to Summary'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
