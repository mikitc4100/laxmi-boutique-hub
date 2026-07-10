import 'package:flutter/material.dart';

class DesignUploadCard extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController priceController;
  final String selectedCategory;
  final List<Map<String, dynamic>> categories;
  final ValueChanged<String?> onCategoryChanged;
  final VoidCallback onUploadPressed;

  const DesignUploadCard({
    super.key,
    required this.nameController,
    required this.priceController,
    required this.selectedCategory,
    required this.categories,
    required this.onCategoryChanged,
    required this.onUploadPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(15),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Upload New Design",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: const InputDecoration(
                labelText: "Category",
                border: OutlineInputBorder(),
              ),
              items: categories.map((item) {
                return DropdownMenuItem<String>(
                  value: item["title"] as String,
                  child: Text(item["title"] as String),
                );
              }).toList(),
              onChanged: onCategoryChanged,
            ),

            const SizedBox(height: 15),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Design Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Price",
                prefixText: "₹ ",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.upload),
                label: const Text(
                  "Upload Design",
                  style: TextStyle(
                    fontSize: 17,
                  ),
                ),
                onPressed: onUploadPressed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}