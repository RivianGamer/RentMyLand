import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'main.dart';


class BuyPage extends StatefulWidget {
  final Listing listing;

  const BuyPage({super.key, required this.listing});

  @override
  State<BuyPage> createState() => _BuyPageState();
}

class _BuyPageState extends State<BuyPage> {
  String _selectedMethod = 'UPI';
  bool _isFavorite = false;

  double get _commission => widget.listing.price * 0.05;
  double get _total => widget.listing.price + _commission;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  /// Returns the local file that stores favorites
  Future<File> _getFavFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/favorite_listings.json');
  }

  /// Checks if this listing is already favorited
  Future<void> _checkIfFavorite() async {
    final file = await _getFavFile();
    if (!file.existsSync()) return;

    try {
      final data = json.decode(await file.readAsString());
      if (data is List) {
        setState(() {
          _isFavorite = data.any((e) => e['id'] == widget.listing.id);
        });
      }
    } catch (_) {}
  }

  /// Toggles the favorite state
  Future<void> _toggleFavorite() async {
    final file = await _getFavFile();
    List<dynamic> favs = [];

    if (file.existsSync()) {
      try {
        favs = json.decode(await file.readAsString());
      } catch (_) {}
    }

    if (_isFavorite) {
      favs.removeWhere((e) => e['id'] == widget.listing.id);
      setState(() => _isFavorite = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Removed from favorites')),
      );
    } else {
      favs.add({
        'id': widget.listing.id,
        'title': widget.listing.title,
        'price': widget.listing.price,
        'location': widget.listing.location,
        'type': widget.listing.type,
        'duration': widget.listing.duration,
        'description': widget.listing.description,
        'images': widget.listing.images,
      });
      setState(() => _isFavorite = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to favorites')),
      );
    }

    await file.writeAsString(json.encode(favs), flush: true);
  }

  /// Saves the purchase info into bookings file
  Future<void> _saveOrder() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/purchased_orders.json');

      List<dynamic> orders = [];
      if (file.existsSync()) {
        final content = await file.readAsString();
        if (content.trim().isNotEmpty) {
          orders = json.decode(content);
        }
      }

      final newOrder = {
        'id': widget.listing.id,
        'title': widget.listing.title,
        'price': _total.toStringAsFixed(0),
        'paymentMethod': _selectedMethod,
        'timestamp': DateTime.now().toIso8601String(),
      };

      orders.add(newOrder);
      await file.writeAsString(json.encode(orders), flush: true);

      debugPrint('✅ Order saved to ${file.path}');
    } catch (e) {
      debugPrint('❌ Failed to save order: $e');
    }
  }

  void _confirmPurchase() async {
    await _saveOrder();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Purchase Successful'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Plot: ${widget.listing.title}'),
            const SizedBox(height: 6),
            Text('Base Price: ₹${widget.listing.price}'),
            Text('Commission (5%): ₹${_commission.toStringAsFixed(0)}'),
            const Divider(),
            Text('Total Paid: ₹${_total.toStringAsFixed(0)}'),
            const SizedBox(height: 8),
            Text('Payment Method: $_selectedMethod'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _paymentMethodTile(String label, IconData icon) {
    return RadioListTile<String>(
      title: Text(label),
      secondary: Icon(icon, color: Colors.teal),
      value: label,
      groupValue: _selectedMethod,
      onChanged: (v) => setState(() => _selectedMethod = v!),
      activeColor: Colors.teal,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buy Plot'),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : const Color.fromARGB(255, 49, 47, 47),
            ),
            onPressed: _toggleFavorite,
            tooltip: 'Add to Favorites',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (l.images.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  l.images.first,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              l.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              '${l.location} • ${l.type} (${l.duration})',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 14),
            Text(l.description, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Base Price:',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                Text('₹${l.price}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Commission (5%):',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                Text('₹${_commission.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 24, thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Payable:',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('₹${_total.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal)),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Select Payment Method',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            _paymentMethodTile('UPI', Icons.qr_code),
            _paymentMethodTile('Credit/Debit Card', Icons.credit_card),
            _paymentMethodTile('Bank Transfer', Icons.account_balance),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.payment),
                label: const Text('Confirm Purchase'),
                onPressed: _confirmPurchase,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}