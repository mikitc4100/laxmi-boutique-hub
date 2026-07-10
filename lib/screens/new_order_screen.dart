import 'dart:io';

import 'package:flutter/material.dart';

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
  final addressController = TextEditingController();
  final discountController = TextEditingController(text: "0");
  final advanceController = TextEditingController(text: "0");

  final List<Map<String, dynamic>> allDesigns = [];
  final List<Map<String, dynamic>> selectedDesigns = [];
  final List<String> statuses = [
    "Pending",
    "Ready",
    "Delivered",
  ];

  late String orderId;
  late DateTime orderDate;
  late DateTime deliveryDate;

  String status = "Pending";

  bool get isEditing => widget.order != null;

  double get subtotal {
    return selectedDesigns.fold<double>(
      0,
      (sum, design) {
        final price =
            double.tryParse(design["price"].toString()) ?? 0;

        final quantity =
            int.tryParse(design["quantity"].toString()) ?? 1;

        return sum + (price * quantity);
      },
    );
  }

  double get discount =>
      double.tryParse(discountController.text) ?? 0;

  double get advance =>
      double.tryParse(advanceController.text) ?? 0;

  double get balance =>
      subtotal - discount - advance;

  @override
  void initState() {
    super.initState();

    orderId = IdGenerator.generateOrderId();

    orderDate = DateTime.now();

    deliveryDate =
        DateTime.now().add(const Duration(days: 7));

    loadDesigns();

    loadExistingOrder();
  }

  void loadDesigns() {
    final box = DatabaseService.getDesignBox();

    allDesigns
      ..clear()
      ..addAll(
        box.values.whereType<Map>().map(
          (design) {
            return Map<String, dynamic>.from(design);
          },
        ),
      );
  }

  void loadExistingOrder() {
    final rawOrder = widget.order;

    if (rawOrder == null) {
      return;
    }

    final order = OrderModel.fromMap(rawOrder);

    orderId = order.orderId;

    customerNameController.text =
        order.customerName;

    mobileController.text =
        order.mobile;

    addressController.text =
        order.address;

    discountController.text =
        order.discount.toStringAsFixed(0);

    advanceController.text =
        order.advance.toStringAsFixed(0);

    orderDate = order.orderDate;

    deliveryDate = order.deliveryDate;

    status = statuses.contains(order.status)
        ? order.status
        : "Pending";

    selectedDesigns
      ..clear()
      ..addAll(
        order.designs.map(
          (design) {
            return {
              "name": design.name,
              "path": design.path,
              "price": design.price,
              "quantity": design.quantity,
            };
          },
        ),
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
    return "${date.day.toString().padLeft(2, "0")}/"
        "${date.month.toString().padLeft(2, "0")}/${date.year}";
  }

  void toggleDesign(Map<String, dynamic> design, bool selected) {
    final path = design["path"]?.toString() ?? "";

    setState(() {
      if (selected) {
        final alreadySelected = selectedDesigns.any((item) {
          return item["path"]?.toString() == path;
        });

        if (!alreadySelected) {
          selectedDesigns.add({
            "name": design["name"]?.toString() ?? "",
            "path": path,
            "price": double.tryParse(design["price"]?.toString() ?? "") ?? 0,
            "quantity": 1,
          });
        }
      } else {
        selectedDesigns.removeWhere((item) {
          return item["path"]?.toString() == path;
        });
      }
    });
  }

  Future<void> showDesignPicker() async {
    final temporarySelection = selectedDesigns.map((design) {
      return design["path"]?.toString() ?? "";
    }).toSet();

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
                          const Expanded(
                            child: Text(
                              "Select Designs",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: allDesigns.isEmpty
                          ? const Center(
                              child: Text("No designs found"),
                            )
                          : ListView.builder(
                              itemCount: allDesigns.length,
                              itemBuilder: (context, index) {
                                final design = allDesigns[index];
                                final path = design["path"]?.toString() ?? "";
                                final selected =
                                    temporarySelection.contains(path);

                                return CheckboxListTile(
                                  value: selected,
                                  onChanged: (value) {
                                    setSheetState(() {
                                      if (value == true) {
                                        temporarySelection.add(path);
                                      } else {
                                        temporarySelection.remove(path);
                                      }
                                    });
                                  },
                                  secondary: _DesignThumb(path: path),
                                  title: Text(
                                    design["name"]?.toString() ?? "",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    "Price: \u20B9 ${design["price"]}",
                                  ),
                                  activeColor: Colors.pink,
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pink,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.check),
                          label: const Text("Add Selected Designs"),
                          onPressed: () {
                            setState(() {
                              selectedDesigns.removeWhere((design) {
                                final path = design["path"]?.toString() ?? "";
                                return !temporarySelection.contains(path);
                              });

                              for (final design in allDesigns) {
                                final path =
                                    design["path"]?.toString() ?? "";
                                final alreadySelected =
                                    selectedDesigns.any((item) {
                                  return item["path"]?.toString() == path;
                                });

                                if (temporarySelection.contains(path) &&
                                    !alreadySelected) {
                                  selectedDesigns.add({
                                    "name":
                                        design["name"]?.toString() ?? "",
                                    "path": path,
                                    "price": double.tryParse(
                                          design["price"]?.toString() ?? "",
                                        ) ??
                                        0,
                                    "quantity": 1,
                                  });
                                }
                              }
                            });
                            Navigator.pop(context);
                          },
                        ),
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

  void updateQuantity(int index, int quantity) {
    setState(() {
      selectedDesigns[index]["quantity"] = quantity < 1 ? 1 : quantity;
    });
  }

  Future<void> saveOrder() async {
    if (customerNameController.text.trim().isEmpty ||
        mobileController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter customer name and mobile number"),
        ),
      );
      return;
    }

    if (selectedDesigns.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select at least one design"),
        ),
      );
      return;
    }

    final order = OrderModel(
      orderId: orderId,
      customerName: customerNameController.text.trim(),
      mobile: mobileController.text.trim(),
      address: addressController.text.trim(),
      designs: selectedDesigns.map((design) {
        return OrderDesignItem.fromMap(design);
      }).toList(),
      subtotal: subtotal,
      discount: discount,
      advance: advance,
      balance: balance,
      orderDate: orderDate,
      deliveryDate: deliveryDate,
      status: status,
    );

    await DatabaseService.getOrderBox().put(orderId, order.toMap());
    await DatabaseService.getCustomerBox().put(
  mobileController.text.trim(),
  {
    "customerId": mobileController.text.trim(),
    "name": customerNameController.text.trim(),
    "mobile": mobileController.text.trim(),
    "address": addressController.text.trim(),
  },
);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEditing ? "Order updated successfully" : "Order created",
        ),
      ),
    );

    Navigator.pop(context, true);
  }

  InputDecoration fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget buildDateTile({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.calendar_today, color: Colors.pink),
      title: Text(label),
      subtitle: Text(formatDate(date)),
      trailing: const Icon(Icons.edit_calendar),
      onTap: onTap,
    );
  }

  Widget buildSelectedDesigns() {
    if (selectedDesigns.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text("No designs selected yet"),
      );
    }

    return Column(
      children: List.generate(selectedDesigns.length, (index) {
        final design = selectedDesigns[index];
        final path = design["path"]?.toString() ?? "";
        final price = double.tryParse(design["price"].toString()) ?? 0;
        final quantity = int.tryParse(design["quantity"].toString()) ?? 1;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _DesignThumb(path: path),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      design["name"]?.toString() ?? "",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text("\u20B9 ${price.toStringAsFixed(0)}"),
                  ],
                ),
              ),
              SizedBox(
                width: 74,
                child: TextFormField(
                  initialValue: quantity.toString(),
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    labelText: "Qty",
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    updateQuantity(index, int.tryParse(value) ?? 1);
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () {
                  setState(() {
                    selectedDesigns.removeAt(index);
                  });
                },
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget buildTotalsPanel() {
    Widget row(String label, double value, {bool bold = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            Text(
              "\u20B9 ${value.toStringAsFixed(0)}",
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.pink.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          row("Subtotal", subtotal),
          row("Discount", discount),
          row("Advance", advance),
          const Divider(),
          row("Remaining Balance", balance, bold: true),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Order" : "New Order"),
        backgroundColor: Colors.pink,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildSection(
              title: "Customer Details",
              children: [
                TextField(
                  controller: customerNameController,
                  decoration: fieldDecoration("Customer Name", Icons.person),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: mobileController,
                  keyboardType: TextInputType.phone,
                    onChanged: loadCustomerByMobile,
                  decoration: fieldDecoration("Mobile Number", Icons.phone),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressController,
                  minLines: 2,
                  maxLines: 3,
                  decoration: fieldDecoration(
                    "Address (optional)",
                    Icons.location_on,
                  ),
                ),
              ],
            ),
            buildSection(
              title: "Designs",
              children: [
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.checkroom),
                    label: const Text("Select Designs"),
                    onPressed: showDesignPicker,
                  ),
                ),
                const SizedBox(height: 12),
                buildSelectedDesigns(),
              ],
            ),
            buildSection(
              title: "Payment",
              children: [
                TextField(
                  controller: discountController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: fieldDecoration("Discount", Icons.discount),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: advanceController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: fieldDecoration("Advance", Icons.payments),
                ),
                const SizedBox(height: 12),
                buildTotalsPanel(),
              ],
            ),
            buildSection(
              title: "Order Schedule",
              children: [
                buildDateTile(
                  label: "Order Date",
                  date: orderDate,
                  onTap: () {
                    pickDate(
                      initialDate: orderDate,
                      onPicked: (date) => orderDate = date,
                    );
                  },
                ),
                const Divider(),
                buildDateTile(
                  label: "Delivery Date",
                  date: deliveryDate,
                  onTap: () {
                    pickDate(
                      initialDate: deliveryDate,
                      onPicked: (date) => deliveryDate = date,
                    );
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: fieldDecoration("Status", Icons.flag),
                  items: statuses.map((value) {
                    return DropdownMenuItem(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      status = value ?? "Pending";
                    });
                  },
                ),
              ],
            ),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.save),
                label: Text(isEditing ? "Update Order" : "Save Order"),
                onPressed: saveOrder,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _DesignThumb extends StatelessWidget {
  final String path;

  const _DesignThumb({
    required this.path,
  });

  @override
  Widget build(BuildContext context) {
    final file = File(path);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: file.existsSync()
          ? Image.file(
              file,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            )
          : Container(
              width: 56,
              height: 56,
              color: Colors.grey.shade200,
              child: const Icon(Icons.image_not_supported),
            ),
    );
  }
}
