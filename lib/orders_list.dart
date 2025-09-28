import 'package:fast_express/items_detail_pdf.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'pdf_generator.dart'; // Import the new PDFGenerator class
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SearchOrdersScreen extends StatefulWidget {
  const SearchOrdersScreen({super.key});

  @override
  State<SearchOrdersScreen> createState() => _SearchOrdersScreenState();
}

class _SearchOrdersScreenState extends State<SearchOrdersScreen> {
  final String databaseUrl =
      "https://hics-4d080-default-rtdb.firebaseio.com/orders.json";

  final TextEditingController searchController = TextEditingController();
  Map<String, dynamic>? orderData;
  String? orderKey;
  bool isLoading = false;
  List<Map<String, dynamic>> recentOrders = [];

  @override
  void initState() {
    super.initState();
    fetchRecentOrders();
  }

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> searchOrder(String query) async {
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a search term!")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.get(Uri.parse(databaseUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        Map<String, dynamic>? foundOrder;

        data.forEach((key, value) {
          if (value["refNo"] == query ||
              value["from"]["name"]?.toString().toLowerCase().contains(
                        query.toLowerCase(),
                      ) ==
                  true ||
              value["to"]["name"]?.toString().toLowerCase().contains(
                        query.toLowerCase(),
                      ) ==
                  true) {
            foundOrder = value;
            orderKey = key;
          }
        });

        if (foundOrder != null) {
          setState(() => orderData = foundOrder);
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("No order found!")));
          setState(() => orderData = null);
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${response.body}")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _editOrder() {
    print("Order Data from Firebase: $orderData");

    final order = orderData ?? {};

    TextEditingController createController(String key) {
      var value = order[key]?.toString() ?? '';
      return TextEditingController(text: value);
    }

    TextEditingController createNestedController(
        String parentKey, String childKey) {
      var value = order[parentKey] != null
          ? (order[parentKey][childKey]?.toString() ?? '')
          : '';
      return TextEditingController(text: value);
    }

    final refNoController = createController('refNo');
    final durationController = createController('duration');
    final dateController = createController('date');
    final serviceController = createController('service');
    final noOfDaysController = createController('noOfDays');
    final shippersAccNumController = createController('shippersAccNum');
    final historyIDController = createController('historyID');
    final bookingDetailsController =
        createController('bookingDetailsController');
    final staffController = createController('staffController');

    // Extract items detail correctly
    List<Map<String, dynamic>> itemsList = (order['itemsDetail'] as List?)
            ?.map((item) => item is Map<String, dynamic>
                ? {
                    'item': item['item']?.toString() ?? '',
                    'quantity': item['quantity']?.toString() ?? '',
                  }
                : {'item': '', 'quantity': ''}) // Fallback for invalid data
            .toList() ??
        [];

    // Create controllers for item name and quantity
    List<TextEditingController> itemNameControllers = [];
    List<TextEditingController> itemQuantityControllers = [];

    for (var item in itemsList) {
      itemNameControllers.add(TextEditingController(text: item['item']));
      itemQuantityControllers
          .add(TextEditingController(text: item['quantity']));
    }

    final fromNameController = createNestedController('from', 'name');
    final fromAddressController = createNestedController('from', 'address');
    final fromCnicController = createNestedController('from', 'cnic');
    final fromMobileController = createNestedController('from', 'mobile');

    final toNameController = createNestedController('to', 'name');
    final toAddressController = createNestedController('to', 'address');
    final toPostalCodeController = createNestedController('to', 'postalCode');
    final toMobileController = createNestedController('to', 'mobile');

    final noBoxesController = createController('noBoxes');
    final netWeightController = createController('netWeight');
    final totalAmountController = createController('totalAmount');
    final freightChargesController = createController('freightCharges');
    final otherChargesController = createController('otherCharges');
    final courierChargesController = createController('otherCharges');
    final boxChargesController = createController('boxCharges');
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Order'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _buildTextField(refNoController, 'Ref No'),
                _buildTextField(durationController, 'Duration'),
                _buildTextField(noOfDaysController, 'Delivers with in'),
                _buildTextField(serviceController, 'Service'),
                _buildTextField(dateController, 'Date'),
                const SizedBox(height: 10),
                _buildTextField(shippersAccNumController, 'Shippers Acc Num'),
                _buildTextField(historyIDController, 'History ID'),
                const SizedBox(height: 10),
                // Items Detail Section
                const Text("Items Detail",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Column(
                  children: List.generate(itemsList.length, (index) {
                    return Row(
                      children: [
                        Expanded(
                            child: _buildTextField(
                                itemNameControllers[index], 'Item Name')),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _buildTextField(
                                itemQuantityControllers[index], 'Quantity')),
                      ],
                    );
                  }),
                ),

                const SizedBox(height: 10),
                const Text("From:",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                _buildTextField(fromNameController, 'From Name'),
                _buildTextField(fromAddressController, 'From Address'),
                _buildTextField(fromCnicController, 'From CNIC'),
                _buildTextField(fromMobileController, 'From Mobile'),

                const SizedBox(height: 10),
                const Text("To:",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                _buildTextField(toNameController, 'To Name'),
                _buildTextField(toAddressController, 'To Address'),
                _buildTextField(toPostalCodeController, 'To Postal Code'),
                _buildTextField(toMobileController, 'To Mobile'),

                const SizedBox(height: 10),
                _buildTextField(bookingDetailsController, 'Booking Details'),
                _buildTextField(staffController, 'Staff'),
                const SizedBox(height: 10),
                _buildTextField(noBoxesController, 'No. of Boxes'),
                _buildTextField(netWeightController, 'Net Weight'),
                const SizedBox(height: 10),
                _buildTextField(courierChargesController, 'Courier Charges'),
                _buildTextField(boxChargesController, 'Box Charges'),
                _buildTextField(freightChargesController, 'Freight Charges'),
                _buildTextField(otherChargesController, 'Other Charges'),
                _buildTextField(totalAmountController, 'Total Charges'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                // Capture updated item details in correct format
                List<Map<String, dynamic>> updatedItems =
                    List.generate(itemsList.length, (index) {
                  return {
                    'item': itemNameControllers[index].text.trim(),
                    'quantity': itemQuantityControllers[index].text.trim(),
                  };
                });

                await _updateOrderInDatabase({
                  'refNo': refNoController.text.trim(),
                  'duration': durationController.text.trim(),
                  'noOfDays': noOfDaysController.text.trim(),
                  'date': dateController.text.trim(),
                  'service': serviceController.text.trim(),
                  'shippersAccNum': shippersAccNumController.text.trim(),
                  'historyID': historyIDController.text.trim(),
                  'itemsDetail':
                      updatedItems, // ✅ Correct format: List<Map<String, dynamic>>
                  'from': {
                    'name': fromNameController.text.trim(),
                    'address': fromAddressController.text.trim(),
                    'cnic': fromCnicController.text.trim(),
                    'mobile': fromMobileController.text.trim(),
                  },
                  'to': {
                    'name': toNameController.text.trim(),
                    'address': toAddressController.text.trim(),
                    'postalCode': toPostalCodeController.text.trim(),
                    'mobile': toMobileController.text.trim(),
                  },
                  'bookingDetails': bookingDetailsController.text.trim(),
                  'staff': staffController.text.trim(),
                  'noBoxes': noBoxesController.text.trim(),
                  'netWeight': netWeightController.text.trim(),
                  'totalAmount': totalAmountController.text.trim(),
                  'freightCharges': freightChargesController.text.trim(),
                  'courierCharges': courierChargesController.text.trim(),
                  'boxCharges': boxChargesController.text.trim(),
                  'otherCharges': otherChargesController.text.trim(),
                });

                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Future<void> _updateOrderInDatabase(
    Map<String, dynamic> updatedFields,
  ) async {
    if (orderKey == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Order key is missing!")));
      return;
    }

    final url = Uri.parse(
      "https://hics-4d080-default-rtdb.firebaseio.com/orders/$orderKey.json",
    );

    try {
      final response = await http.patch(
        url,
        headers: {"Content-Type": "application/json"}, // ✅ Added header
        body: json.encode(updatedFields),
      );

      if (response.statusCode == 200) {
        setState(() {
          orderData!.addAll(updatedFields);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Order updated successfully!")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update order: ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> generatePDF() async {
    final pdfGenerator = PDFGenerator(orderData: orderData);
    await pdfGenerator.generatePDF(context);
  }

  Future<void> itemsDetailgeneratePDF() async {
    final pdfGenerator = ItemsPDFGenerator(orderData: orderData);
    await pdfGenerator.generatePDF(context);
  }

  Future<void> deleteOrder() async {
    if (orderData == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No order data to delete")));
      return;
    }

    if (orderKey == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Order key is missing!")));
      return;
    }

    final url = Uri.parse(
      "https://hics-4d080-default-rtdb.firebaseio.com/orders/$orderKey.json",
    );

    try {
      final response = await http.delete(url);

      if (response.statusCode == 200) {
        setState(() {
          orderData = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Order deleted successfully!")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to delete order: ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  DateTime _parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return DateTime(2000, 1, 1);
    try {
      return DateFormat("dd MMM yyyy").parse(dateString);
    } catch (e) {
      print("Error parsing date: $dateString");
      return DateTime(2000, 1, 1); // Fallback date
    }
  }

  Future<void> fetchRecentOrders() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse(databaseUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final List<Map<String, dynamic>> filteredOrders = [];
        final DateTime now = DateTime.now();

        data.forEach((key, value) {
          if (value['date'] != null && value['date'].toString().isNotEmpty) {
            try {
              final orderDate = DateFormat('dd MMM yyyy').parse(value['date']);
              if (now.difference(orderDate).inDays <= 7) {
                filteredOrders.add({
                  "key": key,
                  "refNo": value['refNo'] ?? 'N/A',
                  "name": value['from']?['name'] ?? 'N/A',
                  "date": value['date'] ?? 'N/A',
                });
              }
            } catch (e) {
              print("Error parsing date: ${value['date']} - $e");
            }
          }
        });

        // ✅ Sort orders by date (newest first)
        List<Map<String, dynamic>> sortedOrders = List.from(filteredOrders);
        sortedOrders.sort((a, b) {
          DateTime dateA = _parseDate(a['date']);
          DateTime dateB = _parseDate(b['date']);
          return dateB.compareTo(dateA); // Newest first
        });

        setState(() => recentOrders = sortedOrders);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.black, // Background color
        title: const Center(
          child: Text("Orders List", textAlign: TextAlign.center),
        ).animate().fade(duration: 1000.ms).slideY(begin: 1, end: 0),
        elevation: 20,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Image.asset(
              'assets/images/logo.png', // Replace with your image path
              height: 40, // Adjust size as needed
            ).animate().fade(duration: 1000.ms).slideY(begin: 1, end: 0),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color.fromARGB(255, 191, 191, 191), Colors.white],
            begin: AlignmentDirectional.topCenter,
            end: AlignmentDirectional.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Center(
                child: SizedBox(
                  width: 400,
                  child: TextField(
                    controller: searchController,
                    onSubmitted: (value) => searchOrder(value),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      hintText: "Enter Ref No / From Name / To Name",
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () => searchOrder(searchController.text),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
              ).animate().fade(duration: 1000.ms).scale(delay: 500.ms),
              const SizedBox(height: 20),
              isLoading
                  ? const CircularProgressIndicator()
                  : orderData != null
                      ? Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 250,
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: AssetImage(
                                          'assets/images/banner.png'),
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Text(
                                      "Ref No: ${orderData!['refNo'] ?? 'N/A'}",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "Service Type: ${orderData!['duration'] ?? 'N/A'}",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Column(
                                      children: [
                                        Text(
                                          "Date: ${orderData!['date'] ?? 'N/A'}",
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          "Service: ${orderData!['service'] ?? 'N/A'}",
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Text(
                                      "Delievers Within: ${orderData!['noOfDays'] ?? 'N/A'} Days",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "Shippers Acc Num: ${orderData!['shippersAccNum'] ?? 'N/A'}",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "History ID: ${orderData!['historyID'] ?? 'N/A'}",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Center(
                                  child: Column(
                                    children: [
                                      const Text(
                                        "From:",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        "Name: ${orderData!['from']?['name'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      Text(
                                        "Address: ${orderData!['from']?['address'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      Text(
                                        "CNIC: ${orderData!['from']?['cnic'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      Text(
                                        "Mobile: ${orderData!['from']?['mobile'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      const SizedBox(height: 10),
                                      const Text(
                                        "To:",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        "Name: ${orderData!['to']?['name'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      Text(
                                        "Address: ${orderData!['to']?['address'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      Text(
                                        "Postal Code: ${orderData!['to']?['postalCode'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      Text(
                                        "Mobile: ${orderData!['to']?['mobile'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      const SizedBox(height: 10),
                                      const Text(
                                        "Items Detail:",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (orderData!
                                              .containsKey('itemsDetail') &&
                                          orderData!['itemsDetail'] != null &&
                                          orderData!['itemsDetail'] is List)
                                        Column(
                                          children: (orderData!['itemsDetail']
                                                  as List)
                                              .map<Widget>(
                                                (item) => Text(
                                                  item.toString(),
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        )
                                      else
                                        const Text(
                                          "No items details available",
                                          style: TextStyle(fontSize: 16),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Text(
                                      "Booking Details: ${orderData!['bookingDetails'] ?? 'N/A'}",
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                    Text(
                                      "Staff: ${orderData!['staff'] ?? 'N/A'}",
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Text(
                                      "No of Boxes: ${orderData!['noBoxes'] ?? 'N/A'}",
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                    Text(
                                      "Net Weight: ${orderData!['netWeight'] ?? 'N/A'}",
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Center(
                                  child: Column(
                                    children: [
                                      const Text(
                                        "Charges:",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        "Courier Charges: ${orderData!['courierCharges'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      Text(
                                        "Box Charges: ${orderData!['boxCharges'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      Text(
                                        "Freight Charges: ${orderData!['freightCharges'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      Text(
                                        "Other Charges: ${orderData!['otherCharges'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      Text(
                                        "Total Charges: ${orderData!['totalAmount'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                              .animate()
                              .fade(duration: 1000.ms)
                              .scale(delay: 500.ms),
                        )
                      : Expanded(
                          child: recentOrders.isEmpty
                              ? const Center(
                                  child: Text(
                                    "No recent orders",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: recentOrders.length,
                                  itemBuilder: (context, index) {
                                    final order = recentOrders[index];
                                    return FractionallySizedBox(
                                      alignment: Alignment.center,
                                      widthFactor: 0.3,
                                      child: Card(
                                        color: Colors.white,
                                        margin: const EdgeInsets.symmetric(
                                          vertical: 8,
                                          horizontal: 5,
                                        ),
                                        elevation: 10,
                                        child: ListTile(
                                          title: Text(
                                            "Ref No: ${order['refNo']}",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          subtitle: Text(
                                            "Name: ${order['name']}\nDate: ${order['date']}",
                                            style: const TextStyle(
                                              fontSize: 16,
                                            ),
                                          ),
                                          trailing: const Icon(
                                            Icons.arrow_forward_ios,
                                          ),
                                          onTap: () =>
                                              searchOrder(order['refNo']),
                                        ),
                                      )
                                          .animate()
                                          .fade(duration: 1000.ms)
                                          .slideY(begin: 1, end: 0),
                                    );
                                  },
                                ),
                        ),
            ],
          ),
        ),
      ),
      floatingActionButton: orderData != null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FloatingActionButton(
                  onPressed: itemsDetailgeneratePDF,
                  backgroundColor: Colors.blueGrey,
                  child: const Icon(
                    Icons.menu_book_sharp,
                    color: Colors.white,
                  ),
                ).animate().fade(duration: 1000.ms).slideY(begin: 1, end: 0),
                const SizedBox(height: 30),
                FloatingActionButton(
                  onPressed: _editOrder,
                  backgroundColor: Colors.blue,
                  child: const Icon(Icons.edit, color: Colors.white),
                ).animate().fade(duration: 1000.ms).slideY(begin: 1, end: 0),
                const SizedBox(height: 30),
                FloatingActionButton(
                  onPressed: generatePDF,
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.download, color: Colors.white),
                ).animate().fade(duration: 1000.ms).slideY(begin: 1, end: 0),
                const SizedBox(height: 30),
                FloatingActionButton(
                  onPressed: deleteOrder,
                  backgroundColor: Colors.black,
                  child: const Icon(Icons.delete, color: Colors.white),
                ).animate().fade(duration: 1000.ms).slideY(begin: 1, end: 0),
                const SizedBox(height: 30),
              ],
            )
          : null,
    );
  }
}
