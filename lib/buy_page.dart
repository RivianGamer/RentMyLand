import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'main.dart';

class BuyPage extends StatefulWidget {
  final Listing listing;
  final String paymentMethod; // <-- required now

  const BuyPage({
    super.key,
    required this.listing,
    required this.paymentMethod,
  });

  @override
  State<BuyPage> createState() => _BuyPageState();
}

class _BuyPageState extends State<BuyPage> {
  bool _isFavorite = false;

  double get _commission => widget.listing.price * 0.05;
  double get _total => widget.listing.price + _commission;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  Future<File> _favFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/favorite_listings.json');
  }

  Future<void> _checkIfFavorite() async {
    final f = await _favFile();
    if (!f.existsSync()) return;
    try {
      final data = json.decode(await f.readAsString());
      if (data is List) {
        setState(() {
          _isFavorite = data.any((e) => e['id'] == widget.listing.id);
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleFavorite() async {
    final f = await _favFile();
    List<dynamic> favs = [];
    if (f.existsSync()) {
      try { favs = json.decode(await f.readAsString()); } catch (_) {}
    }
    if (_isFavorite) {
      favs.removeWhere((e) => e['id'] == widget.listing.id);
      setState(() => _isFavorite = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removed from favorites')));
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to favorites')));
    }
    await f.writeAsString(json.encode(favs), flush: true);
  }

  Future<void> _saveOrder() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/purchased_orders.json');
      List<dynamic> orders = [];
      if (file.existsSync()) {
        final content = await file.readAsString();
        if (content.trim().isNotEmpty) orders = json.decode(content);
      }

      orders.add({
        'id': widget.listing.id,
        'title': widget.listing.title,
        'price': _total.toStringAsFixed(0),
        'paymentMethod': widget.paymentMethod,
        'timestamp': DateTime.now().toIso8601String(),
      });

      await file.writeAsString(json.encode(orders), flush: true);
    } catch (e) {
      debugPrint('Failed saving order: $e');
    }
  }

  void _confirmPurchase() async {
    await _saveOrder();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Payment Complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Plot: ${widget.listing.title}'),
            Text('Payment Method: ${widget.paymentMethod}'),
            const SizedBox(height: 8),
            Text('Base Price: ₹${widget.listing.price}'),
            Text('Commission (5%): ₹${_commission.toStringAsFixed(0)}'),
            const Divider(),
            Text('Total Paid: ₹${_total.toStringAsFixed(0)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.pop(context); // back past summary to details/home
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pay & Confirm'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.redAccent : Colors.teal,
              ),
              onPressed: _toggleFavorite,
              tooltip: 'Favorite',
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('${l.location} • ${l.type} (${l.duration})', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Total Payable:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('₹${_total.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
          ]),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.lock),
              label: Text('Pay via ${widget.paymentMethod}'),
              onPressed: _confirmPurchase,
            ),
          ),
        ]),
      ),
    );
  }
}
