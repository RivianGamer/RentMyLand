import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'main.dart';

class AddPlotPage extends StatefulWidget {
  const AddPlotPage({super.key});

  @override
  State<AddPlotPage> createState() => _AddPlotPageState();
}

class _AddPlotPageState extends State<AddPlotPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _desc = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final TextEditingController _location = TextEditingController();
  final TextEditingController _duration = TextEditingController();
  final TextEditingController _type = TextEditingController();
  final TextEditingController _amenities = TextEditingController();

  Future<void> _savePlot() async {
    if (!_formKey.currentState!.validate()) return;

    final newListing = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': _title.text.trim(),
      'description': _desc.text.trim(),
      'location': _location.text.trim(),
      'price': int.tryParse(_price.text.trim()) ?? 0,
      'type': _type.text.trim(),
      'duration': _duration.text.trim(),
      'amenities': _amenities.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      'images': ['assets/images/default_plot.jpg'], // placeholder image
    };

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/user_listings.json');
    List<dynamic> data = [];

    if (file.existsSync()) {
      try {
        data = json.decode(await file.readAsString());
      } catch (_) {}
    }

    data.add(newListing);
    await file.writeAsString(json.encode(data), flush: true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Plot added successfully!')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Plot Listing')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(_title, 'Title'),
              _buildTextField(_desc, 'Description', maxLines: 3),
              _buildTextField(_location, 'Location'),
              _buildTextField(_type, 'Type (e.g. Agricultural)'),
              _buildTextField(_duration, 'Duration (e.g. Monthly)'),
              _buildTextField(_price, 'Price (₹)', type: TextInputType.number),
              _buildTextField(_amenities,
                  'Amenities (comma separated, e.g. Water, Electricity)'),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Save Listing'),
                onPressed: _savePlot,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {int maxLines = 1, TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (val) =>
            (val == null || val.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }
}
