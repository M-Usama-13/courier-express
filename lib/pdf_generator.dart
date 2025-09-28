import 'package:pdf/widgets.dart' as pw;
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PDFGenerator {
  final Map<String, dynamic>? orderData;

  PDFGenerator({required this.orderData});

  Future<void> generatePDF(BuildContext context) async {
    if (orderData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No order data available to download!")),
      );
      return;
    }

    try {
      final pdf = pw.Document();

      // Load the first image (Banner Image)
      final ByteData bannerData =
          await rootBundle.load('assets/images/banner.png');
      final Uint8List bannerBytes = bannerData.buffer.asUint8List();
      final bannerImage = pw.MemoryImage(bannerBytes);

      // Load the second image (New Image after "Remaining Amount")
      final ByteData extraImageData =
          await rootBundle.load('assets/images/rules.jpg'); // Change path
      final Uint8List extraImageBytes = extraImageData.buffer.asUint8List();
      final extraImage = pw.MemoryImage(extraImageBytes);

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header Image
                pw.Image(bannerImage, width: 500, height: 100),
                pw.SizedBox(height: 5),

                // Ref No, Duration, Date, and Service
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "Ref No: ${orderData!['refNo'] ?? 'N/A'}",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Service Type: ${orderData!['duration'] ?? 'N/A'}",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          "Delivery within: ${orderData!['noOfDays'] ?? 'N/A'} Days",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Date: ${orderData!['date'] ?? 'N/A'}",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          "Service: ${orderData!['service'] ?? 'N/A'}",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 5),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        "Shippers Acc Num: ${orderData!['shippersAccNum'] ?? 'N/A'}",
                      ),
                      pw.Text(
                        "History ID: ${orderData!['historyID'] ?? 'N/A'}",
                      ),
                    ]),

                // From Section
                pw.Text("From:",
                    style: pw.TextStyle(
                        fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.Text("Name: ${orderData!['from']?['name'] ?? 'N/A'}"),
                pw.Text("Address: ${orderData!['from']?['address'] ?? 'N/A'}"),
                pw.Text("CNIC: ${orderData!['from']?['cnic'] ?? 'N/A'}"),
                pw.Text("Mobile: ${orderData!['from']?['mobile'] ?? 'N/A'}"),
                pw.SizedBox(height: 5),

                // To Section
                pw.Text("To:",
                    style: pw.TextStyle(
                        fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.Text("Name: ${orderData!['to']?['name'] ?? 'N/A'}"),
                pw.Text("Address: ${orderData!['to']?['address'] ?? 'N/A'}"),
                pw.Text(
                    "Postal Code: ${orderData!['to']?['postalCode'] ?? 'N/A'}"),
                pw.Text("Mobile: ${orderData!['to']?['mobile'] ?? 'N/A'}"),
                pw.SizedBox(height: 5),

                // Order Details
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  children: [
                    pw.Text(
                        "Booking Details: ${orderData!['bookingDetails'] ?? 'N/A'}"),
                    pw.Text("Staff: ${orderData!['staff'] ?? 'N/A'}"),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  children: [
                    pw.Text("No of Boxes: ${orderData!['noBoxes'] ?? 'N/A'}"),
                    pw.Text("Net Weight: ${orderData!['netWeight'] ?? 'N/A'}"),
                  ],
                ),
                pw.SizedBox(height: 5),

                // Amount Details
                pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        mainAxisAlignment: pw.MainAxisAlignment.start,
                        children: [
                          pw.Text("Charges",
                              style:
                                  pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          pw.Text(
                              "Courier Charges: ${orderData!['courierCharges'] ?? 'N/A'}"),
                          pw.Text(
                              "Box Charges: ${orderData!['boxCharges'] ?? 'N/A'}"),
                          pw.Text(
                              "Freight Charges: ${orderData!['freightCharges'] ?? 'N/A'}"),
                          pw.Text(
                              "Other Charges: ${orderData!['otherCharges'] ?? 'N/A'}"),
                          pw.Text(
                              "Total Charges: ${orderData!['totalAmount'] ?? 'N/A'}"),
                          pw.Text(
                            "Items Detail:",
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          ...List.generate(
                            (orderData!['itemsDetail'] as List<dynamic>).length,
                            (index) => pw.Text(
                                "- ${orderData!['itemsDetail'][index]}"),
                          ),
                        ],
                      ),

                      // **New Image after "Remaining Amount"**

                      pw.Image(extraImage,
                          width: 700, height: 350), // Adjust size
                    ]),

                pw.SizedBox(height: 5),

                // Signature Section
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(
                      "I have read carefully the above details / rules  mentiond. And Agreed to,______________ ",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );

      // Convert PDF to bytes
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

      // Revoke the Blob URL to free memory
      html.Url.revokeObjectUrl(url);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("PDF downloaded successfully!")),
      );
    } catch (e, stackTrace) {
      // Handle errors
      print("Error generating PDF: $e");
      print("Stack trace: $stackTrace");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error generating PDF: $e")),
      );
    }
  }
}
