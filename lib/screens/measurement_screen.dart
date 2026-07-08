import 'package:flutter/material.dart';
import '../services/database_service.dart';
import 'order_list_screen.dart';


class MeasurementScreen extends StatefulWidget {
  final String orderId;

  const MeasurementScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<MeasurementScreen> createState() => _MeasurementScreenState();
}

class _MeasurementScreenState extends State<MeasurementScreen> {
  final TextEditingController chestController = TextEditingController();
  final TextEditingController waistController = TextEditingController();
  final TextEditingController shoulderController = TextEditingController();
  final TextEditingController sleeveController = TextEditingController();
  final TextEditingController lengthController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Measurements"),
        backgroundColor: Colors.pink,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: chestController,
              decoration: const InputDecoration(labelText: "Chest"),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: waistController,
              decoration: const InputDecoration(labelText: "Waist"),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: shoulderController,
              decoration: const InputDecoration(labelText: "Shoulder"),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: sleeveController,
              decoration: const InputDecoration(labelText: "Sleeve"),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: lengthController,
              decoration: const InputDecoration(labelText: "Length"),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
             onPressed: () {
  DatabaseService.getMeasurementBox().put(widget.orderId, {
    "orderId": widget.orderId,
    "chest": chestController.text,
    "waist": waistController.text,
    "shoulder": shoulderController.text,
    "sleeve": sleeveController.text,
    "length": lengthController.text,
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Measurements Saved"),
    ),
  );

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const OrderListScreen(),
    ),
  );
},
child: const Text("SAVE"),
              ),
            )
          ],
        ),
      ),
    );
  }
}