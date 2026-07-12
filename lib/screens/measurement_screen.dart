import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/measurement_model.dart';

class MeasurementScreen extends StatefulWidget {
  final String orderId;
  final String customerMobile;

  const MeasurementScreen({
    Key? key,
    required this.orderId,
    required this.customerMobile,
  }) : super(key: key);

  @override
  _MeasurementScreenState createState() => _MeasurementScreenState();
}

class _MeasurementScreenState extends State<MeasurementScreen> {
  final _formKey = GlobalKey<FormState>();
  late Box _measurementBox;
  bool _isLoading = true;
  bool _hasPastMeasurements = false;

  // Exact 7 Garments requested by you
  String _selectedGarment = 'Kurti';
  bool _includeSalwar = false; 

  // Color Palette (Premium Dark Theme)
  static const Color goldColor = Color(0xFFD4AF37);
  static const Color darkBg = Color(0xFF121212);
  static const Color cardBg = Color(0xFF1E1E1E);

  // Controllers [UPDATED WITH ALL CORRECT SPELLINGS & COLUMNS] ✓
  final Map<String, TextEditingController> _controllers = {
    'length': TextEditingController(),
    'chest': TextEditingController(),
    'waist': TextEditingController(),
    'hip': TextEditingController(),
    'bottomWidth': TextEditingController(),
    'armHole': TextEditingController(),
    'sleeves': TextEditingController(),
    'neck': TextEditingController(),
    'dartPoint': TextEditingController(),
    'salwarLength': TextEditingController(),
    'salwarWaist': TextEditingController(),
    'salwarBottomWidth': TextEditingController(),
    'notes': TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    _measurementBox = await Hive.openBox('measurements');
    final existingData = _measurementBox.get(widget.orderId);
    final pastData = _measurementBox.get('customer_${widget.customerMobile}');

    if (existingData != null) {
      _loadMapData(Map<dynamic, dynamic>.from(existingData));
    } else if (pastData != null) {
      setState(() => _hasPastMeasurements = true);
    }

    setState(() => _isLoading = false);
  }

  void _loadMapData(Map<dynamic, dynamic> map) {
    setState(() {
      _selectedGarment = map['garmentType'] ?? 'Kurti';
      _includeSalwar = map['includeSalwar'] ?? false;
      _controllers['length']?.text = map['length']?.toString() ?? '';
      _controllers['chest']?.text = map['chest']?.toString() ?? '';
      _controllers['waist']?.text = map['waist']?.toString() ?? '';
      _controllers['hip']?.text = map['hip']?.toString() ?? '';
      _controllers['bottomWidth']?.text = map['bottomWidth']?.toString() ?? '';
      _controllers['armHole']?.text = map['armHole']?.toString() ?? '';
      _controllers['sleeves']?.text = map['sleeves']?.toString() ?? '';
      _controllers['neck']?.text = map['neck']?.toString() ?? '';
      _controllers['dartPoint']?.text = map['dartPoint']?.toString() ?? '';
      _controllers['salwarLength']?.text = map['salwarLength']?.toString() ?? '';
      _controllers['salwarWaist']?.text = map['salwarWaist']?.toString() ?? '';
      _controllers['salwarBottomWidth']?.text = map['salwarBottomWidth']?.toString() ?? '';
      _controllers['notes']?.text = map['notes'] ?? '';
    });
  }

  void _loadAutofill() {
    final pastData = _measurementBox.get('customer_${widget.customerMobile}');
    if (pastData != null) {
      _loadMapData(Map<dynamic, dynamic>.from(pastData));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✨ Loaded customer\'s last saved measurements!'),
          backgroundColor: Colors.indigo,
        ),
      );
    }
  }

  // Returns list of visible fields based on garment selection
  List<Map<String, String>> _getFieldsForGarment(String garment) {
    switch (garment) {
      case 'Kurti':
        return [
          {'label': 'Length', 'key': 'length'},
          {'label': 'Chest', 'key': 'chest'},
          {'label': 'Waist', 'key': 'waist'},
          {'label': 'Hip', 'key': 'hip'},
          {'label': 'Bottom Width', 'key': 'bottomWidth'},
          {'label': 'Armhole', 'key': 'armHole'},
          {'label': 'Sleeves', 'key': 'sleeves'},
          {'label': 'Neck', 'key': 'neck'},
        ];
      case 'Blouse':
        return [
          {'label': 'Length', 'key': 'length'},
          {'label': 'Chest', 'key': 'chest'},
          {'label': 'Waist', 'key': 'waist'},
          {'label': 'Armhole', 'key': 'armHole'},
          {'label': 'Sleeves', 'key': 'sleeves'},
          {'label': 'Neck', 'key': 'neck'},
          {'label': 'Dart Point', 'key': 'dartPoint'},
        ];
      case 'Suit':
        return [
          {'label': 'Length', 'key': 'length'},
          {'label': 'Chest', 'key': 'chest'},
          {'label': 'Waist', 'key': 'waist'},
          {'label': 'Hip', 'key': 'hip'},
          {'label': 'Bottom Width', 'key': 'bottomWidth'},
          {'label': 'Armhole', 'key': 'armHole'},
          {'label': 'Sleeves', 'key': 'sleeves'},
          {'label': 'Neck', 'key': 'neck'},
        ];
      case 'Saree':
      case 'Lehenga':
        return [
          {'label': 'Length', 'key': 'length'},
          {'label': 'Waist', 'key': 'waist'},
        ];
      case 'Pant':
      case 'Plazo (Palazzo)':
        return [
          {'label': 'Length', 'key': 'length'},
          {'label': 'Waist', 'key': 'waist'},
          {'label': 'Bottom Width', 'key': 'bottomWidth'},
        ];
      default:
        return [];
    }
  }
  Future<void> _saveMeasurements() async {
    if (!_formKey.currentState!.validate()) return;

    final dataMap = {
      'garmentType': _selectedGarment,
      'includeSalwar': _includeSalwar,
      'length': double.tryParse(_controllers['length']?.text ?? ''),
      'chest': double.tryParse(_controllers['chest']?.text ?? ''),
      'waist': double.tryParse(_controllers['waist']?.text ?? ''),
      'hip': double.tryParse(_controllers['hip']?.text ?? ''),
      'bottomWidth': double.tryParse(_controllers['bottomWidth']?.text ?? ''),
      'armHole': double.tryParse(_controllers['armHole']?.text ?? ''),
      'sleeves': double.tryParse(_controllers['sleeves']?.text ?? ''),
      'neck': double.tryParse(_controllers['neck']?.text ?? ''),
      'dartPoint': double.tryParse(_controllers['dartPoint']?.text ?? ''),
      'salwarLength': double.tryParse(_controllers['salwarLength']?.text ?? ''),
      'salwarWaist': double.tryParse(_controllers['salwarWaist']?.text ?? ''),
      'salwarBottomWidth': double.tryParse(_controllers['salwarBottomWidth']?.text ?? ''),
      'notes': _controllers['notes']?.text,
    };

    await _measurementBox.put(widget.orderId, dataMap);
    await _measurementBox.put('customer_${widget.customerMobile}', dataMap);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎉 Measurements saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context, true);
  }

  Widget _buildInputField(String label, String key, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: TextFormField(
        controller: _controllers[key],
        style: const TextStyle(color: Colors.white),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: '$label (in)',
          labelStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          prefixIcon: Icon(icon, color: goldColor, size: 20),
          filled: true,
          fillColor: cardBg,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: goldColor.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: goldColor, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: darkBg,
        body: Center(child: CircularProgressIndicator(color: goldColor)),
      );
    }

    final activeFields = _getFieldsForGarment(_selectedGarment);

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: const Text('Premium Measurement Deck', style: TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
        backgroundColor: cardBg,
        iconTheme: const IconThemeData(color: goldColor),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_hasPastMeasurements)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: ElevatedButton.icon(
                    onPressed: _loadAutofill,
                    icon: const Icon(Icons.history_toggle_off),
                    label: const Text('Load Customer\'s Last Saved Measurements'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: goldColor,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),

              const Text(
                'Select Garment Category',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: _selectedGarment,
                dropdownColor: cardBg,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: cardBg,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: goldColor.withOpacity(0.4)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: goldColor),
                  ),
                ),
                items: ['Kurti', 'Blouse', 'Suit', 'Saree', 'Lehenga', 'Pant', 'Plazo (Palazzo)']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedGarment = value!;
                  });
                },
              ),
              const SizedBox(height: 24),

              Text(
                '$_selectedGarment Parameters',
                style: const TextStyle(color: goldColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 4,
                  childAspectRatio: 2.3,
                ),
                itemCount: activeFields.length,
                itemBuilder: (context, index) {
                  final field = activeFields[index];
                  return _buildInputField(field['label']!, field['key']!, Icons.straighten);
                },
              ),

              if (_selectedGarment == 'Suit') ...[
                const SizedBox(height: 12),
                Theme(
                  data: ThemeData(unselectedWidgetColor: goldColor.withOpacity(0.6)),
                  child: CheckboxListTile(
                    title: const Text('Include Salwar Measurements', style: TextStyle(color: Colors.white)),
                    value: _includeSalwar,
                    activeColor: goldColor,
                    checkColor: Colors.black,
                    onChanged: (val) => setState(() => _includeSalwar = val ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                if (_includeSalwar) ...[
                  const SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 4,
                    childAspectRatio: 2.3,
                    children: [
                      _buildInputField('Salwar Length', 'salwarLength', Icons.gavel),
                      _buildInputField('Salwar Waist', 'salwarWaist', Icons.line_weight),
                      _buildInputField('Salwar Bottom W.', 'salwarBottomWidth', Icons.width_full),
                    ],
                  ),
                ],
              ],

              const SizedBox(height: 20),

              const Text('Special Notes / Custom Instructions', style: TextStyle(color: Colors.white, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _controllers['notes'],
                style: const TextStyle(color: Colors.white),
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Type styling instructions or adjustments here...',
                  hintStyle: TextStyle(color: Colors.grey.shade600),
                  filled: true,
                  fillColor: cardBg,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: goldColor.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: goldColor),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveMeasurements,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: goldColor,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('SAVE TO DECK', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }
}
