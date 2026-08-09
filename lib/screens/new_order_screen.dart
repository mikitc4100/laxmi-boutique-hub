import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/order_model.dart';
import '../services/database_service.dart';
import '../utils/id_generator.dart';
import '../utils/design_number_generator.dart';

class NewOrderScreen extends StatefulWidget {
  final Map<String, dynamic>? order;

  const NewOrderScreen({
    super.key,
    this.order,
  });

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  final customerNameController = TextEditingController();
  final mobileController = TextEditingController();
  final addressController = TextEditingController();
  final discountController = TextEditingController(text: "0");
  final advanceController = TextEditingController(text: "0");
  final simpleAmountController = TextEditingController();
  final ImagePicker _clothPicker = ImagePicker();

  String? _clothImagePath;

  void loadCustomerByMobile(String mobile) {
    if (mobile.length < 10) return;

    final customer = DatabaseService.getCustomerByMobile(mobile);

    if (customer != null) {
      setState(() {
        customerNameController.text = customer["name"] ?? "";
        addressController.text = customer["address"] ?? "";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Customer Found ✓"),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  final List<Map<String, dynamic>> allDesigns = [];
  final List<Map<String, dynamic>> selectedDesigns = [];
  final List<String> statuses = ["Pending", "Ready", "Delivered"];
  final List<String> categories = [
    "Sarees",
    "Suits",
    "Lehengas",
    "Neck Designs",
    "Collar Designs",
    "Pant Designs",
    "Sleeves",
    "New Collection",
  ];
  final List<String> fitTypes = ["Regular", "Slim", "Loose"];
  final List<Map<String, String>> measurementFields = [
    {"label": "Chest", "key": "chest"},
    {"label": "Waist", "key": "waist"},
    {"label": "Hip", "key": "hip"},
    {"label": "Length", "key": "length"},
    {"label": "Neck", "key": "neck"},
    {"label": "Sleeve", "key": "sleeve"},
  ];

  late String orderId;
  late DateTime orderDate;
  late DateTime deliveryDate;
  String status = "Pending";

  bool get isEditing => widget.order != null;

 double get subtotal {
  if (selectedDesigns.isEmpty) {
    return double.tryParse(simpleAmountController.text) ?? 0;
  }

  return selectedDesigns.fold(
    0,
    (sum, design) {
      final price = double.tryParse(design["price"].toString()) ?? 0;
      final quantity =
          int.tryParse(design["quantity"].toString()) ?? 1;

      return sum + (price * quantity);
    },
  );
}

  double get discount => double.tryParse(discountController.text) ?? 0;
  double get advance => double.tryParse(advanceController.text) ?? 0;
  double get balance => subtotal - discount - advance;

  @override
  void initState() {
    super.initState();

    orderId = IdGenerator.generateOrderId();
    orderDate = DateTime.now();
    deliveryDate = DateTime.now().add(const Duration(days: 7));

    loadDesigns();
    loadExistingOrder();
  }

  void loadDesigns() {
    final box = DatabaseService.getDesignBox();
    allDesigns
      ..clear()
      ..addAll(
        box.values.whereType<Map>().map((design) => Map<String, dynamic>.from(design)),
      );
  }

  Map<String, dynamic> _buildItemMap({
    required String name,
    String path = "",
    double price = 0,
    int quantity = 1,
    String category = "",
    bool isCustomStitching = false,
    Map<String, dynamic>? measurement,
    String fitType = "Regular",
    String notes = "",
  }) {
    return {
      "name": name,
      "path": path,
      "price": price,
      "quantity": quantity,
      "category": category,
      "measurement": Map<String, dynamic>.from(measurement ?? {}),
      "fitType": fitType,
      "notes": notes,
      "isCustomStitching": isCustomStitching,
    };
  }

  void _addGalleryItem(Map<String, dynamic> design) {
    final path = design["path"]?.toString() ?? "";
    final existingIndex = selectedDesigns.indexWhere(
      (item) => item["path"]?.toString() == path && item["isCustomStitching"] != true,
    );

    if (existingIndex >= 0) {
      setState(() {
        selectedDesigns[existingIndex]["quantity"] = (selectedDesigns[existingIndex]["quantity"] as int) + 1;
      });
      return;
    }

    setState(() {
      selectedDesigns.add(
        _buildItemMap(
          name: design["name"]?.toString() ?? "",
          path: path,
          price: double.tryParse(design["price"]?.toString() ?? "") ?? 0,
          quantity: 1,
          category: design["category"]?.toString() ?? "",
        ),
      );
    });
  }

  void _addCustomItem({required String name, required double price, required int quantity}) {
    if (name.trim().isEmpty) return;
    setState(() {
      selectedDesigns.add(
        _buildItemMap(
          name: name.trim(),
          price: price,
          quantity: quantity,
          category: "Custom Stitching",
          isCustomStitching: true,
        ),
      );
    });
  }

  void _copyPreviousMeasurement(int index) {
    if (index <= 0 || selectedDesigns.length <= index - 1) return;

    final previousItem = selectedDesigns[index - 1];
    setState(() {
      selectedDesigns[index]["measurement"] = Map<String, dynamic>.from(previousItem["measurement"] ?? {});
      selectedDesigns[index]["fitType"] = previousItem["fitType"]?.toString() ?? "Regular";
      selectedDesigns[index]["notes"] = previousItem["notes"]?.toString() ?? "";
    });
  }

  void loadExistingOrder() {
    final rawOrder = widget.order;
    if (rawOrder == null) return;

    final order = OrderModel.fromMap(rawOrder);
    orderId = order.orderId;
    customerNameController.text = order.customerName;
    mobileController.text = order.mobile;
    addressController.text = order.address;
    discountController.text = order.discount.toStringAsFixed(0);
    advanceController.text = order.advance.toStringAsFixed(0);
    orderDate = order.orderDate;
    deliveryDate = order.deliveryDate;
    status = statuses.contains(order.status) ? order.status : "Pending";

    _clothImagePath = rawOrder['clothImagePath']?.toString();

    selectedDesigns
      ..clear()
      ..addAll(
        order.designs.map((design) {
          return _buildItemMap(
            name: design.name,
            path: design.path,
            price: design.price,
            quantity: design.quantity,
            category: design.category,
            measurement: design.measurement,
            fitType: design.fitType,
            notes: design.notes,
            isCustomStitching: design.isCustomStitching,
          );
        }),
      );
  }

  @override
  void dispose() {
    customerNameController.dispose();
    mobileController.dispose();
    addressController.dispose();
    discountController.dispose();
    advanceController.dispose();
    super.dispose();
  }

  Future<void> pickDate({
    required DateTime initialDate,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        onPicked(picked);
      });
    }
  }

  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, "0")}/${date.month.toString().padLeft(2, "0")}/${date.year}";
  }

  Future<void> _pickClothImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _clothPicker.pickImage(source: source, imageQuality: 85);
      if (pickedFile != null) {
        setState(() {
          _clothImagePath = pickedFile.path;
        });
      }
    } catch (e) {
      debugPrint("Camera selection cancelled or failed: $e");
    }
  }

  Future<void> showDesignPicker() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            bool galleryMode = true;
            String category = categories.first;
            final customNameController = TextEditingController();
            final customPriceController = TextEditingController(text: "0");
            final customQuantityController = TextEditingController(text: "1");

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.85,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              "Add Order Item",
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ToggleButtons(
                        isSelected: [galleryMode, !galleryMode],
                        borderRadius: BorderRadius.circular(8),
                        onPressed: (index) {
                          setSheetState(() {
                            galleryMode = index == 0;
                          });
                        },
                        children: const [
                          Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Gallery Design")),
                          Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Custom Stitching")),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (galleryMode) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: categories.map((item) {
                            final selected = item == category;
                            return ChoiceChip(
                              label: Text(item),
                              selected: selected,
                              onSelected: (_) {
                                setSheetState(() {
                                  category = item;
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: allDesigns.isEmpty
                            ? const Center(child: Text("No designs found"))
                            : ListView.builder(
                                itemCount: allDesigns
                                    .where((design) {
                                      final designCategory = design["category"]?.toString() ?? "";
                                      return designCategory.isEmpty || designCategory == category;
                                    })
                                    .length,
                                itemBuilder: (context, index) {
                                  final filteredDesigns = allDesigns.where((design) {
                                    final designCategory = design["category"]?.toString() ?? "";
                                    return designCategory.isEmpty || designCategory == category;
                                  }).toList();
                                  final design = filteredDesigns[index];
                                  final path = design["path"]?.toString() ?? "";

                                  return ListTile(
                                    leading: _DesignThumb(path: path),
                                    title: Text(design["name"]?.toString() ?? "", maxLines: 1, overflow: TextOverflow.ellipsis),
                                    subtitle: Text("Base Price: ₹ ${design["price"] ?? 0}"),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.add_circle_outline),
                                      onPressed: () {
                                        _addGalleryItem(design);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text("Added ${design["name"]}")),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                      ),
                    ] else ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            TextField(
                              controller: customNameController,
                              decoration: const InputDecoration(labelText: "Item Name", border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: customPriceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: "Price", border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: customQuantityController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: "Quantity", border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                final price = double.tryParse(customPriceController.text) ?? 0;
                                final quantity = int.tryParse(customQuantityController.text) ?? 1;
                                _addCustomItem(name: customNameController.text, price: price, quantity: quantity);
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.add),
                              label: const Text("Add Custom Stitching"),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> saveOrder() async {
    if (customerNameController.text.trim().isEmpty ||
        mobileController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Name and Mobile are required!")));
      return;
    }

    // Generate design numbers (if missing) before mapping
    final designs = await Future.wait(selectedDesigns.map((d) async {
      final String designNumber = d['designNumber']?.toString() ??
          await DesignNumberGenerator.generate(
              d['category']?.toString() ?? "Others");
      final measurement = d['measurement'];
      return {
        'name': d['name']?.toString() ?? '',
        'path': d['path']?.toString() ?? '',
        'price': double.tryParse(d['price']?.toString() ?? '') ?? 0,
        'quantity': int.tryParse(d['quantity']?.toString() ?? '') ?? 1,
        'category': d['category']?.toString() ?? '',
        'designNumber': designNumber,
        'measurement': measurement is Map
            ? Map<String, dynamic>.from(measurement)
            : <String, dynamic>{},
        'fitType': d['fitType']?.toString() ?? 'Regular',
        'notes': d['notes']?.toString() ?? '',
        'isCustomStitching': d['isCustomStitching'] == true,
      };
    }).toList());

    final orderMapPayload = {
      'orderId': orderId,
      'customerName': customerNameController.text.trim(),
      'mobile': mobileController.text.trim(),
      'address': addressController.text.trim(),
      'orderDate': orderDate.toIso8601String(),
      'deliveryDate': deliveryDate.toIso8601String(),
      'status': status,
      'discount': discount,
      'advance': advance,
      'subtotal': subtotal,
      'balance': balance,
      'clothImagePath': _clothImagePath,
      'designs': designs,
    };

    await DatabaseService.getOrderBox().put(orderId, orderMapPayload);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Order" : "New Order"),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Capture Customer Cloth Photo", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.pink.withOpacity(0.3)),
              ),
              child: _clothImagePath != null && File(_clothImagePath!).existsSync()
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        children: [
                          Image.file(File(_clothImagePath!), fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                          Positioned(
                            right: 8,
                            top: 8,
                            child: CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.white, size: 20),
                                onPressed: () => setState(() => _clothImagePath = null),
                              ),
                            ),
                          )
                        ],
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _pickClothImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text("Live Camera"),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, foregroundColor: Colors.white),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _pickClothImage(ImageSource.gallery),
                          icon: const Icon(Icons.image),
                          label: const Text("Gallery Logs"),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade800, foregroundColor: Colors.white),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: mobileController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: "Customer Mobile", border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)),
              onChanged: loadCustomerByMobile,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: customerNameController,
              decoration: const InputDecoration(labelText: "Customer Name", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(labelText: "Address (Optional)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.home)),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => pickDate(initialDate: orderDate, onPicked: (date) => setState(() => orderDate = date)),
                    icon: const Icon(Icons.calendar_today),
                    label: Text("Order: ${formatDate(orderDate)}"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => pickDate(initialDate: deliveryDate, onPicked: (date) => setState(() => deliveryDate = date)),
                    icon: const Icon(Icons.local_shipping),
                    label: Text("Delivery: ${formatDate(deliveryDate)}"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Order Items", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                OutlinedButton.icon(
                  onPressed: showDesignPicker,
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text("Add Item"),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.pink),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (selectedDesigns.isEmpty) ...[
  const SizedBox(height: 12),

  TextField(
    controller: simpleAmountController,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: "Order Amount",
      prefixText: "₹ ",
      border: OutlineInputBorder(),
    ),
    onChanged: (_) {
      setState(() {});
    },
  ),

  const SizedBox(height: 12),
],
           
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: selectedDesigns.length,
              itemBuilder: (context, index) {
                final item = selectedDesigns[index];
                final measurement = Map<String, dynamic>.from(item["measurement"] ?? {});
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            item["isCustomStitching"] == true
                                ? const Icon(Icons.content_cut, color: Colors.pink)
                                : _DesignThumb(path: item["path"]?.toString() ?? ""),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextFormField(
                                    initialValue: item["name"]?.toString() ?? "",
                                    decoration: const InputDecoration(labelText: "Item Name", border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8)),
                                    onChanged: (value) {
                                      setState(() {
                                        selectedDesigns[index]["name"] = value;
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  if (item["category"]?.toString().isNotEmpty == true)
                                    Text(item["category"].toString(), style: const TextStyle(color: Colors.pink, fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: item["price"].toString(),
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(prefixText: "₹ ", labelText: "Rate", border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8)),
                                onChanged: (value) {
                                  setState(() {
                                    selectedDesigns[index]["price"] = double.tryParse(value) ?? 0;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, size: 20),
                                  onPressed: () {
                                    if ((item["quantity"] as int) > 1) {
                                      setState(() {
                                        selectedDesigns[index]["quantity"] = (item["quantity"] as int) - 1;
                                      });
                                    }
                                  },
                                ),
                                Text(item["quantity"].toString(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline, size: 20),
                                  onPressed: () {
                                    setState(() {
                                      selectedDesigns[index]["quantity"] = (item["quantity"] as int) + 1;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: item["fitType"]?.toString() ?? "Regular",
                          decoration: const InputDecoration(labelText: "Fit Type", border: OutlineInputBorder()),
                          items: fitTypes.map((fit) => DropdownMenuItem(value: fit, child: Text(fit))).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedDesigns[index]["fitType"] = value ?? "Regular";
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        if (index > 0)
                          OutlinedButton.icon(
                            onPressed: () => _copyPreviousMeasurement(index),
                            icon: const Icon(Icons.copy_all),
                            label: const Text("Copy Previous Measurement"),
                          ),
                        const SizedBox(height: 8),
                        Text("Measurements", style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: measurementFields.map((field) {
                            return SizedBox(
                              width: 140,
                              child: TextFormField(
                                initialValue: measurement[field["key"]]?.toString() ?? "",
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(labelText: field["label"], border: const OutlineInputBorder()),
                                onChanged: (value) {
                                  setState(() {
                                    selectedDesigns[index]["measurement"][field["key"]] = value;
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          initialValue: item["notes"]?.toString() ?? "",
                          maxLines: 2,
                          decoration: const InputDecoration(labelText: "Notes", border: OutlineInputBorder()),
                          onChanged: (value) {
                            setState(() {
                              selectedDesigns[index]["notes"] = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const Divider(height: 32),
            DropdownButtonFormField<String>(
              value: status,
              decoration: const InputDecoration(labelText: "Order Status", border: OutlineInputBorder()),
              items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) => setState(() => status = val!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Text("Discount Allowed:")),
                SizedBox(
                  width: 120,
                  height: 40,
                  child: TextField(
                    controller: discountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.all(8)),
                    onChanged: (v) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(child: Text("Advance Deposit Paid:")),
                SizedBox(
                  width: 120,
                  height: 40,
                  child: TextField(
                    controller: advanceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.all(8)),
                    onChanged: (v) => setState(() {}),
                  ),
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Final Balance Due:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text("₹ ${balance.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.pink)),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: saveOrder,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.pink, foregroundColor: Colors.white),
              child: Text(isEditing ? "Update Order Details" : "Create & Save Order", style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesignThumb extends StatelessWidget {
  final String path;
  const _DesignThumb({required this.path});

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: file.existsSync()
          ? Image.file(file, width: 50, height: 50, fit: BoxFit.cover)
          : Container(width: 50, height: 50, color: Colors.grey.shade200, child: const Icon(Icons.image, size: 20)),
    );
  }
}
