// lib/purchase_summary_page.dart
import 'package:flutter/material.dart';
import 'buy_page.dart';
import 'main.dart';

class PurchaseSummaryPage extends StatefulWidget {
  final Listing listing;
  const PurchaseSummaryPage({super.key, required this.listing});

  @override
  State<PurchaseSummaryPage> createState() => _PurchaseSummaryPageState();
}

class _PurchaseSummaryPageState extends State<PurchaseSummaryPage> {
  String _method = 'UPI';
  bool _agreePay = false;
  bool _agreeNoDamage = false;
  bool _agreePurpose = false;
  final double finePercentPerWeek = 2.0; // you can change this

  double get _commission => widget.listing.price * 0.05;
  double get _total => widget.listing.price + _commission;

  bool get _allAgreed => _agreePay && _agreeNoDamage && _agreePurpose;

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;
    return Scaffold(
      appBar: AppBar(title: const Text('Purchase Summary')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('${l.location} • ${l.type} (${l.duration})', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          _row('Base Price', '₹${l.price}'),
          _row('Commission (5%)', '₹${_commission.toStringAsFixed(0)}'),
          const Divider(height: 24),
          _rowBold('Total Payable', '₹${_total.toStringAsFixed(0)}'),
          const SizedBox(height: 16),

          const Text('Select Payment Method', style: TextStyle(fontWeight: FontWeight.bold)),
          RadioListTile<String>(
            title: const Text('UPI'),
            value: 'UPI',
            groupValue: _method,
            onChanged: (v) => setState(() => _method = v!),
          ),
          RadioListTile<String>(
            title: const Text('Credit/Debit Card'),
            value: 'Credit/Debit Card',
            groupValue: _method,
            onChanged: (v) => setState(() => _method = v!),
          ),
          RadioListTile<String>(
            title: const Text('Bank Transfer'),
            value: 'Bank Transfer',
            groupValue: _method,
            onChanged: (v) => setState(() => _method = v!),
          ),

          const SizedBox(height: 12),
          const Text('Agreement', style: TextStyle(fontWeight: FontWeight.bold)),
          CheckboxListTile(
            value: _agreePay,
            onChanged: (v) => setState(() => _agreePay = v ?? false),
            title: const Text('I agree to pay the rent on time and in full.'),
            subtitle: Text('Late payments incur a ${finePercentPerWeek.toStringAsFixed(0)}% weekly fine.'),
          ),
          CheckboxListTile(
            value: _agreeNoDamage,
            onChanged: (v) => setState(() => _agreeNoDamage = v ?? false),
            title: const Text('I will not damage the land and accept liability for any damages.'),
          ),
          CheckboxListTile(
            value: _agreePurpose,
            onChanged: (v) => setState(() => _agreePurpose = v ?? false),
            title: const Text('I will use the land only for the stated purpose in the listing.'),
          ),

          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _allAgreed
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BuyPage(
                          listing: l,
                          initialPaymentMethod: _method, // pass into BuyPage
                        ),
                      ),
                    );
                  }
                : null,
            icon: const Icon(Icons.check),
            label: const Text('Continue to Payment'),
          ),
        ],
      ),
    );
  }

  Widget _row(String a, String b) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(a), Text(b, style: const TextStyle(fontWeight: FontWeight.w600))],
      );

  Widget _rowBold(String a, String b) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(a, style: const TextStyle(fontWeight: FontWeight.bold)), Text(b, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))],
      );
}
