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
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  listing.images.first,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(listing.title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('${listing.location} • ${listing.type} • ${listing.duration}',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            Text(listing.description, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: -6,
              children: listing.amenities.map((a) =>
                  Chip(label: Text(a), backgroundColor: Colors.teal.shade50)).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Price',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                Text('₹${listing.price}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.receipt_long),
                label: const Text('Proceed to Summary'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PurchaseSummaryPage(listing: listing),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
