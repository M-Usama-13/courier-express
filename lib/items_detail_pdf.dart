import 'package:pdf/widgets.dart' as pw;
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ItemsPDFGenerator {
  final Map<String, dynamic>? orderData;

  ItemsPDFGenerator({required this.orderData});

  Future<void> generatePDF(BuildContext context) async {
    if (orderData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No order data available to download!")),
      );
      return;
    }

    try {
      final pdf = pw.Document();

      // Load the image from assets
      final ByteData imageData =
          await rootBundle.load('assets/images/banner.png');
      final Uint8List imageBytes = imageData.buffer.asUint8List();
      final image =
          pw.MemoryImage(imageBytes); // Convert image into MemoryImage

      // Debugging: Check the raw value of 'netWeight'
      final rawNetWeight = orderData!['netWeight'];
      print("Raw Net Weight: $rawNetWeight");

      final netWeight = _parseNumeric(orderData!['netWeight']);

      // Debugging: Check the parsed 'netWeight' value
      print("Parsed Net Weight: $netWeight");

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Image(image,
                    width: 500,
                    height: 100), // Adjust width & height for the image

                pw.SizedBox(height: 10),

                // Row for Ref No, Tracking ID, Date, and Service
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  children: [
                    pw.Text(
                      "Ref No: ${orderData!['refNo'] ?? 'N/A'}",
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      "Duration: ${orderData!['duration'] ?? 'N/A'}",
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Date: ${orderData!['date'] ?? 'N/A'}",
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 10),
                        pw.Text(
                          "Service: ${orderData!['service'] ?? 'N/A'}",
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),

                // From Section
                pw.Text(
                  "From:",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text("Name: ${orderData!['from']?['name'] ?? 'N/A'}"),
                pw.Text("Address: ${orderData!['from']?['address'] ?? 'N/A'}"),
                pw.Text("CNIC: ${orderData!['from']?['cnic'] ?? 'N/A'}"),
                pw.Text("Mobile: ${orderData!['from']?['mobile'] ?? 'N/A'}"),
                pw.SizedBox(height: 10),

                // itemsDetail Section
                pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      pw.Text(
                        "Items Detail:",
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      ...List.generate(
                        (orderData!['itemsDetail'] as List<dynamic>).length,
                        (index) =>
                            pw.Text("- ${orderData!['itemsDetail'][index]}"),
                      ),
                    ]),
                pw.SizedBox(height: 10),
              ],
            );
          },
        ),
      );

      // Convert the PDF to bytes
      final pdfBytes = await pdf.save();

      // Create a Blob from the PDF bytes for web download
      final blob = html.Blob([pdfBytes], 'application/pdf');

      // Create a URL for the Blob
      final url = html.Url.createObjectUrlFromBlob(blob);

      // Create an anchor element to trigger the download
      final anchor = html.AnchorElement(href: url)
        ..target = 'blank'
        ..download = "Order_${orderData!['refNo'] ?? 'Order'}.pdf"
        ..click();

      // Revoke the Blob URL to free up memory
      html.Url.revokeObjectUrl(url);

      // Show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("PDF downloaded successfully!")),
      );
    } catch (e, stackTrace) {
      // Handle any errors
      print("Error generating PDF: $e");
      print("Stack trace: $stackTrace");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error generating PDF: $e")),
      );
    }
  }

  // Utility function to safely parse numeric values
  num _parseNumeric(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    if (value is String) {
      final parsed = num.tryParse(value);
      return parsed ?? 0;
    }
    return 0;
  }
}
