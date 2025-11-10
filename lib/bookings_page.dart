import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  List<dynamic> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/purchased_orders.json');
    if (file.existsSync()) {
      try {
        final data = json.decode(await file.readAsString());
        _orders = data is List ? data : [];
      } catch (_) {
        _orders = [];
      }
    } else {
      _orders = [];
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Bookings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _orders.isEmpty
              ? const Center(child: Text('No bookings yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _orders.length,
                  itemBuilder: (_, i) {
                    final o = _orders[i];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        title: Text(o['title'] ?? 'Unknown plot'),
                        subtitle: Text(
                          'Paid ₹${o['price']} via ${o['paymentMethod']}\n${o['timestamp']}',
                        ),
                        isThreeLine: true,
                        leading: const Icon(Icons.landscape, color: Colors.teal),
                      ),
                    );
                  },
                ),
    );
  }
}
