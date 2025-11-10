import 'package:flutter/material.dart';
import 'main.dart';
import 'buy_page.dart';

class PurchaseSummaryPage extends StatelessWidget {
  final Listing listing;
  const PurchaseSummaryPage({super.key, required this.listing});

  double get _commission => listing.price * 0.05;
  double get _total => listing.price + _commission;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Purchase Summary')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(listing.title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('${listing.location} • ${listing.type} • ${listing.duration}',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Base Price'),
                Text('₹${listing.price}'),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Commission (5%)'),
                Text('₹${_commission.toStringAsFixed(0)}'),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('₹${_total.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal)),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.payment),
                label: const Text('Continue to Payment'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => BuyPage(listing: listing)),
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
