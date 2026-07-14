import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // [IMPORT] Camera use karne ke liye
import '../models/order_model.dart';
import '../services/database_service.dart';
import '../utils/id_generator.dart';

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
  final ImagePicker _clothPicker = ImagePicker();

  // Cloth image path track karne ke liye naya variable 📸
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

  late String orderId;
  late DateTime orderDate;
  late DateTime deliveryDate;
  String status = "Pending";

  bool get isEditing => widget.order != null;

  double get subtotal {
    return selectedDesigns.fold<double>(
      0,
      (sum, design) {
        final price = double.tryParse(design["price"].toString()) ?? 0;
        final quantity = int.tryParse(design["quantity"].toString()) ?? 1;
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
    
    // Existing cloth image load configuration
    _clothImagePath = rawOrder['clothImagePath']?.toString();

    selectedDesigns
      ..clear()
      ..addAll(
        order.designs.map((design) {
          return {
            "name": design.name,
            "path": design.path,
            "price": design.price,
            "quantity": design.quantity,
          };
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

  void toggleDesign(Map<String, dynamic> design, bool selected) {
    final path = design["path"]?.toString() ?? "";

    setState(() {
      if (selected) {
        final alreadySelected = selectedDesigns.any((item) => item["path"]?.toString() == path);

        if (!alreadySelected) {
          selectedDesigns.add({
            "name": design["name"]?.toString() ?? "",
            "path": path,
            "price": double.tryParse(design["price"]?.toString() ?? "") ?? 0,
            "quantity": 1,
          });
        }
      } else {
        selectedDesigns.removeWhere((item) => item["path"]?.toString() == path);
      }
    });
  }
  // Function: Camera ya Gallery se cloth ki live photo select karne ke liye 📸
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
    final temporarySelection = selectedDesigns.map((design) => design["path"]?.toString() ?? "").toSet();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Expanded(child: Text("Select Designs", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: allDesigns.isEmpty
                          ? const Center(child: Text("No designs found"))
                          : ListView.builder(
                              itemCount: allDesigns.length,
                              itemBuilder: (context, index) {
                                final design = allDesigns[index];
                                final path = design["path"]?.toString() ?? "";
                                final selected = temporarySelection.contains(path);

                                return CheckboxListTile(
                                  value: selected,
                                  secondary: _DesignThumb(path: path),
                                  title: Text(design["name"]?.toString() ?? "", maxLines: 1, overflow: TextOverflow.ellipsis),
                                  subtitle: Text("Base Price: \u20B9 ${design["price"] ?? 0}"),
                                  onChanged: (value) {
                                    setSheetState(() {
                                      if (value == true) {
                                        temporarySelection.add(path);
                                      } else {
                                        temporarySelection.remove(path);
                                      }
                                    });
                                    toggleDesign(design, value == true);
                                  },
                                );
                              },
                            ),
                    ),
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
    if (customerNameController.text.trim().isEmpty || mobileController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Name and Mobile are required!")));
      return;
    }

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
      'clothImagePath': _clothImagePath, // Save cloth image to Hive safely 📁
      'designs': selectedDesigns.map((d) {
        return {
          'name': d["name"]?.toString() ?? "",
          'path': d["path"]?.toString() ?? "",
          'price': double.tryParse(d["price"].toString()) ?? 0,
          'quantity': int.tryParse(d["quantity"].toString()) ?? 1,
        };
      }).toList(),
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
            // 📸 PREMIUM LIVE CLOTH CAPTURE CONTAINER VIEW SETUP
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
                            right: 8, top: 8,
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
                const Text("Selected Garments / Designs", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                OutlinedButton.icon(
                  onPressed: showDesignPicker,
                  icon: const Icon(Icons.add_photo_alternate, size: 18),
                  label: const Text("Select"),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.pink),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: selectedDesigns.length,
              itemBuilder: (context, index) {
                final item = selectedDesigns[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        _DesignThumb(path: item["path"]?.toString() ?? ""),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item["name"]?.toString() ?? "Design", style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 100,
                                    height: 40,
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
                            ],
                          ),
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
