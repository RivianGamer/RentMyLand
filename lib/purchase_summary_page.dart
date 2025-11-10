import 'package:flutter/material.dart';
import 'main.dart';
import 'buy_page.dart';

class PurchaseSummaryPage extends StatefulWidget {
  final Listing listing;
  // Optional initial method to avoid “required argument” errors.
  final String initialPaymentMethod;
  const PurchaseSummaryPage({
    super.key,
    required this.listing,
    this.initialPaymentMethod = 'UPI',
  });

  @override
  State<PurchaseSummaryPage> createState() => _PurchaseSummaryPageState();
}

class _PurchaseSummaryPageState extends State<PurchaseSummaryPage> {
  late String _method = widget.initialPaymentMethod;
  bool _agreed = false;

  double get _commission => widget.listing.price * 0.05;
  double get _total => widget.listing.price + _commission;

  Widget _methodTile(String label, IconData icon) {
    return RadioListTile<String>(
      value: label,
      groupValue: _method,
      onChanged: (v) => setState(() => _method = v!),
      title: Text(label),
      secondary: Icon(icon, color: Colors.teal),
      activeColor: Colors.teal,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;

    return Scaffold(
      appBar: AppBar(title: const Text('Purchase Summary')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('${l.location} • ${l.type} (${l.duration})', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),

          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Base Price:', style: TextStyle(fontWeight: FontWeight.w500)),
            Text('₹${l.price}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Commission (5%):', style: TextStyle(fontWeight: FontWeight.w500)),
            Text('₹${_commission.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ]),
          const Divider(height: 22),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Total Payable:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('₹${_total.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
          ]),

          const SizedBox(height: 18),
          const Text('Select Payment Method',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          _methodTile('UPI', Icons.qr_code),
          _methodTile('Credit/Debit Card', Icons.credit_card),
          _methodTile('Bank Transfer', Icons.account_balance),

          const SizedBox(height: 12),
          const Text('Agreement', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text(
            'By proceeding, you agree to:\n'
            '• Pay the full amount on time.\n'
            '• Not damage or alter the land.\n'
            '• Use the land strictly for the stated purpose.\n'
            '• If rent is delayed, a late fee/fine may apply.',
          ),
          CheckboxListTile(
            value: _agreed,
            onChanged: (v) => setState(() => _agreed = v ?? false),
            title: const Text('I understand and agree to the above terms.'),
            controlAffinity: ListTileControlAffinity.leading,
          ),

          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _agreed
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BuyPage(
                            listing: l,
                            paymentMethod: _method,   // <-- pass chosen method
                          ),
                        ),
                      );
                    }
                  : null,
              child: const Text('Proceed to Payment'),
            ),
          ),
        ]),
      ),
    );
  }
}
