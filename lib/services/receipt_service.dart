import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/order_model.dart';

class ReceiptService {
  static Future<Uint8List> generateReceiptPdf(Map<String, dynamic> orderData) async {
    final order = OrderModel.fromMap(orderData);
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Laxmi Boutique', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              pw.Text('Premium Receipt', style: pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 16),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(width: 1),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Order ID: ${order.orderId}'),
                    pw.Text('Customer: ${order.customerName}'),
                    pw.Text('Mobile: ${order.mobile}'),
                    pw.Text('Delivery: ${_formatDate(order.deliveryDate)}'),
                    pw.Text('Status: ${order.status}'),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Text('Items', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              ...order.designs.map((design) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 6),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(child: pw.Text('${design.name} x${design.quantity}')),
                        pw.Text('Rs ${design.total.toStringAsFixed(0)}'),
                      ],
                    ),
                  )),
              pw.SizedBox(height: 16),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal'),
                  pw.Text('Rs ${order.subtotal.toStringAsFixed(0)}'),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Advance'),
                  pw.Text('Rs ${order.advance.toStringAsFixed(0)}'),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Balance Due', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('Rs ${order.balance.toStringAsFixed(0)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text('Thank you for choosing Laxmi Boutique.', style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<void> shareReceipt(BuildContext context, Map<String, dynamic> orderData) async {
    final bytes = await generateReceiptPdf(orderData);
    final orderId = orderData['orderId']?.toString() ?? 'receipt';
    await Printing.sharePdf(bytes: bytes, filename: 'receipt_$orderId.pdf');
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
