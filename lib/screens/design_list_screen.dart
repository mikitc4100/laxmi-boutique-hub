import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../services/database_service.dart';
import '../widgets/design_card.dart';

class DesignListScreen extends StatefulWidget {
  final String category;

  const DesignListScreen({
    super.key,
    required this.category,
  });

  @override
  State<DesignListScreen> createState() => _DesignListScreenState();
}

class _DesignListScreenState extends State<DesignListScreen> {
  List<Map<String, dynamic>> designs = [];
  List<Map<String, dynamic>> filteredDesigns = [];

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadImages();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void loadImages() {
    final box = DatabaseService.getDesignBox();

    designs.clear();

    for (var item in box.values) {
      if (item is Map) {
        final map = Map<String, dynamic>.from(item);

        if (map["category"] == widget.category) {
          designs.add(map);
        }
      }
    }

    final searchValue = searchController.text.toLowerCase();

    if (searchValue.isEmpty) {
      filteredDesigns = List.from(designs);
    } else {
      filteredDesigns = designs.where((design) {
        return design["name"]
            .toString()
            .toLowerCase()
            .contains(searchValue);
      }).toList();
    }

    setState(() {});
  }

  void searchDesign(String value) {
    setState(() {
      filteredDesigns = designs.where((design) {
        return design["name"]
            .toString()
            .toLowerCase()
            .contains(value.toLowerCase());
      }).toList();
    });
  }

  Future<void> toggleFavorite(int index) async {
    final box = DatabaseService.getDesignBox();
    final selectedDesign = filteredDesigns[index];

    for (int i = 0; i < box.length; i++) {
      final item = box.getAt(i);

      if (item is Map) {
        final map = Map<String, dynamic>.from(item);

        if (map["category"] == widget.category &&
            map["path"] == selectedDesign["path"]) {
          map["favorite"] = map["favorite"] != true;
          await box.putAt(i, map);
          break;
        }
      }
    }

    loadImages();
  }

  Future<void> shareDesign(int index) async {
    final design = filteredDesigns[index];
    final imagePath = design["path"].toString();
    final name = design["name"]?.toString() ?? "";
    final price = design["price"]?.toString() ?? "";

    await Share.shareXFiles(
      [XFile(imagePath)],
      text: "Design Name: $name\nPrice: \u20B9 $price",
    );
  }

  Future<void> generatePdfCatalogue() async {
    if (designs.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No designs available to create a catalogue"),
          ),
        );
      }
      return;
    }

    final pdf = pw.Document();
    final regularFont = await PdfGoogleFonts.notoSansRegular();
    final boldFont = await PdfGoogleFonts.notoSansBold();
    final catalogueItems = <Map<String, dynamic>>[];

    for (final design in designs) {
      final imagePath = design["path"]?.toString() ?? "";
      final imageFile = File(imagePath);
      final imageExists = await imageFile.exists();
      final imageBytes = imageExists ? await imageFile.readAsBytes() : null;

      catalogueItems.add({
        "name": design["name"]?.toString() ?? "",
        "price": design["price"]?.toString() ?? "",
        "image": imageBytes == null ? null : pw.MemoryImage(imageBytes),
      });
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
        ),
        build: (context) {
          return [
            pw.Center(
              child: pw.Text(
                "LAXMI BOUTIQUE",
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Center(
              child: pw.Text(
                "Category: ${widget.category}",
                style: const pw.TextStyle(fontSize: 16),
              ),
            ),
            pw.SizedBox(height: 24),
            ...catalogueItems.map((item) {
              final image = item["image"] as pw.MemoryImage?;

              return pw.Container(
                width: double.infinity,
                margin: const pw.EdgeInsets.only(bottom: 24),
                padding: const pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    if (image != null)
                      pw.Image(
                        image,
                        height: 260,
                        fit: pw.BoxFit.contain,
                      )
                    else
                      pw.Container(
                        height: 120,
                        alignment: pw.Alignment.center,
                        color: PdfColors.grey200,
                        child: pw.Text(
                          "Image not available",
                          style: const pw.TextStyle(
                            color: PdfColors.grey600,
                          ),
                        ),
                      ),
                    pw.SizedBox(height: 12),
                    pw.Text(
                      item["name"].toString(),
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 15,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      "\u20B9 ${item["price"]}",
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.green700,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ];
        },
      ),
    );

    final pdfBytes = await pdf.save();
    final tempDirectory = await getTemporaryDirectory();
    final safeCategory = widget.category.replaceAll(
      RegExp(r"[^A-Za-z0-9_-]+"),
      "_",
    );
    final fileName = "laxmi_boutique_${safeCategory}_catalogue.pdf";
    final file = File(
      "${tempDirectory.path}${Platform.pathSeparator}$fileName",
    );

    await file.writeAsBytes(pdfBytes, flush: true);
    await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
  }

  Future<void> deleteImage(int index) async {
    final box = DatabaseService.getDesignBox();

    for (int i = 0; i < box.length; i++) {
      final item = box.getAt(i);

      if (item is Map) {
        final map = Map<String, dynamic>.from(item);

        if (map["category"] == widget.category &&
            map["path"] == filteredDesigns[index]["path"]) {
          await box.deleteAt(i);
          break;
        }
      }
    }

    loadImages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        backgroundColor: Colors.pink,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            tooltip: "Share PDF Catalogue",
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: generatePdfCatalogue,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              onChanged: searchDesign,
              decoration: const InputDecoration(
                hintText: "Search Design...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: filteredDesigns.isEmpty
                ? const Center(
                    child: Text(
                      "No Designs Found",
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: filteredDesigns.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      return DesignCard(
                        design: filteredDesigns[index],
                        onFavoriteToggle: () {
                          toggleFavorite(index);
                        },
                        onShare: () {
                          shareDesign(index);
                        },
                        onEdit: () async {
                          final nameController = TextEditingController(
                            text:
                                filteredDesigns[index]["name"]?.toString() ??
                                    "",
                          );

                          final priceController = TextEditingController(
                            text:
                                filteredDesigns[index]["price"]?.toString() ??
                                    "",
                          );

                          await showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: const Text("Edit Design"),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextField(
                                      controller: nameController,
                                      decoration: const InputDecoration(
                                        labelText: "Design Name",
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    TextField(
                                      controller: priceController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: "Price",
                                      ),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text("Cancel"),
                                  ),
                                  ElevatedButton(
                                    onPressed: () async {
                                      final box =
                                          DatabaseService.getDesignBox();

                                      for (int i = 0; i < box.length; i++) {
                                        final item = box.getAt(i);

                                        if (item is Map) {
                                          final map =
                                              Map<String, dynamic>.from(item);

                                          if (map["category"] ==
                                                  widget.category &&
                                              map["path"] ==
                                                  filteredDesigns[index]
                                                      ["path"]) {
                                            map["name"] = nameController.text;
                                            map["price"] = priceController.text;

                                            await box.putAt(i, map);

                                            break;
                                          }
                                        }
                                      }

                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }

                                      loadImages();
                                    },
                                    child: const Text("Save"),
                                  ),
                                ],
                              );
                            },
                          );

                          nameController.dispose();
                          priceController.dispose();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
