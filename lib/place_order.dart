import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class OrdersAdjustment extends StatefulWidget {
  const OrdersAdjustment({super.key});

  @override
  State<OrdersAdjustment> createState() => _OrdersAdjustmentState();
}

class _OrdersAdjustmentState extends State<OrdersAdjustment>
    with SingleTickerProviderStateMixin {
  // Firebase Realtime Database configuration
  Uri getDatabaseUri() {
    return Uri.parse(
        "https://hics-4d080-default-rtdb.firebaseio.com/orders.json");
  }

  List<Map<String, String>> itemsList = [];
  // Controllers for text fields
  final TextEditingController refNoController = TextEditingController();
  String? durationController;
  final TextEditingController dateController = TextEditingController();
  final TextEditingController serviceController = TextEditingController();
  final TextEditingController fromNameController = TextEditingController();
  final TextEditingController fromAddressController = TextEditingController();
  final TextEditingController fromCnicController = TextEditingController();
  final TextEditingController fromMobileController = TextEditingController();
  final TextEditingController toNameController = TextEditingController();
  final TextEditingController toAddressController = TextEditingController();
  final TextEditingController toPostalCodeController = TextEditingController();
  final TextEditingController toMobileController = TextEditingController();
  final TextEditingController itemsDetailController = TextEditingController();
  final TextEditingController noBoxesController = TextEditingController();
  final TextEditingController netWeightController = TextEditingController();
  final TextEditingController totalAmountController = TextEditingController();
  final TextEditingController freightChargesController =
      TextEditingController();
  final TextEditingController courierChargesController =
      TextEditingController();
  final TextEditingController boxChargesController = TextEditingController();
  final TextEditingController otherChargesController = TextEditingController();
  final TextEditingController itemQuantityController = TextEditingController();
  final TextEditingController shippersAccNumController =
      TextEditingController();
  final TextEditingController historyIDController = TextEditingController();

  final TextEditingController noOfDaysController = TextEditingController();
  final TextEditingController bookingDetailsController =
      TextEditingController();
  final TextEditingController staffController = TextEditingController();

  // Animation controllers
  late AnimationController _animationController;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    // Set current date as the default value for the Date field in "Day Month Year" format
    dateController.text = _formatDateTime(DateTime.now());

    // Initialize animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Define animations
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Start the animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Function to send data to Firebase
  Future<void> submitOrder() async {
    try {
      final response = await http.post(
        getDatabaseUri(),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "refNo": refNoController.text,
          "duration": durationController,
          "date": dateController.text,
          "service": serviceController.text,
          "from": {
            "name": fromNameController.text,
            "address": fromAddressController.text,
            "cnic": fromCnicController.text,
            "mobile": fromMobileController.text,
          },
          "to": {
            "name": toNameController.text,
            "address": toAddressController.text,
            "postalCode": toPostalCodeController.text,
            "mobile": toMobileController.text,
          },
          "itemsDetail": itemsList,
          "noBoxes": noBoxesController.text,
          "netWeight": netWeightController.text,
          "totalAmount": totalAmountController.text,
          "freightCharges": freightChargesController.text,
          "otherCharges": otherChargesController.text,
          "boxCharges": boxChargesController.text,
          "courierCharges": courierChargesController.text,
          "shippersAccNum": shippersAccNumController.text,
          "historyID": historyIDController.text,
          "noOfDays": noOfDaysController.text,
          "bookingDetails": bookingDetailsController.text,
          "staff": staffController.text,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Order submitted successfully!")),
        );
        clearTextFields();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to submit order: ${response.body}")),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $error")),
      );
    }
  }

  // Function to clear text fields after submission
  void clearTextFields() {
    refNoController.clear();
    durationController = null;
    dateController.clear();
    serviceController.clear();
    fromNameController.clear();
    fromAddressController.clear();
    fromCnicController.clear();
    fromMobileController.clear();
    toNameController.clear();
    toAddressController.clear();
    toPostalCodeController.clear();
    toMobileController.clear();
    itemsDetailController.clear();
    noBoxesController.clear();
    netWeightController.clear();
    totalAmountController.clear();
    freightChargesController.clear();
    otherChargesController.clear();
    itemQuantityController.clear();
    shippersAccNumController.clear();
    historyIDController.clear();
    boxChargesController.clear();
    noOfDaysController.clear();
    bookingDetailsController.clear();
    staffController.clear();
    courierChargesController.clear();
  }

  // Format date as "DD MMM YYYY" (e.g., 09 Feb 2025)
  String _formatDateTime(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _getMonthString(date.month);
    final year = date.year.toString();

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final second = date.second.toString().padLeft(2, '0');

    return "$day $month $year | $hour:$minute:$second";
  }

  // Helper method to get month abbreviation
  String _getMonthString(int month) {
    const monthNames = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];
    return (month >= 1 && month <= 12) ? monthNames[month - 1] : "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.black, // Background color
        title: const Center(
          child: Text(
            "Place Order",
            textAlign: TextAlign.center,
          ),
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
      body: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [
                  const Color.fromARGB(255, 191, 191, 191),
                  Colors.white,
                ],
                begin: AlignmentDirectional.topCenter,
                end: AlignmentDirectional.bottomCenter),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Card 1: Fade-In and Scale Animation
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _opacityAnimation.value,
                      child: Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Card(
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child:
                                      buildTextField('Ref No', refNoController),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 2,
                                  child: PopupMenuButton<String>(
                                    onSelected: (value) {
                                      setState(() {
                                        durationController = value;
                                      });
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 16),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(durationController ??
                                              "Select Duration"),
                                          Icon(Icons.arrow_drop_down),
                                        ],
                                      ),
                                    ),
                                    itemBuilder: (context) => [
                                      PopupMenuItem(
                                          value: "Urgent",
                                          child: Text("Urgent")),
                                      PopupMenuItem(
                                          value: "Normal",
                                          child: Text("Normal")),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 2,
                                  child: buildTextField(
                                      'Service', serviceController),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 2,
                                  child: buildTextField('Date',
                                      dateController), // Date is now auto-filled
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate()
                            .fade(duration: 1000.ms)
                            .scale(delay: 500.ms),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _opacityAnimation.value,
                      child: Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Card(
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: buildTextField(
                                      'No. of Days', noOfDaysController),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 2,
                                  child: buildTextField('Shipper\'s Acc Num',
                                      shippersAccNumController),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 2,
                                  child: buildTextField(
                                      'History ID', historyIDController),
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate()
                            .fade(duration: 1000.ms)
                            .scale(delay: 500.ms),
                      ),
                    );
                  },
                ),
                SizedBox(height: 20),
                // Card 2: Slide-In Animation
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return SlideTransition(
                      position: _slideAnimation,
                      child: Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: 500, // Set the width of the card
                          child: Card(
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("From:",
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  buildTextField("Name", fromNameController),
                                  buildTextField(
                                      "Address", fromAddressController),
                                  buildTextField("CNIC", fromCnicController),
                                  buildTextField(
                                      "Mobile", fromMobileController),
                                ],
                              ),
                            ),
                          )
                              .animate()
                              .fade(duration: 1000.ms)
                              .scale(delay: 500.ms),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Card 3: Slide-In Animation
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return SlideTransition(
                      position: _slideAnimation,
                      child: Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: 500, // Set the width of the card
                          child: Card(
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("To:",
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  buildTextField("Name", toNameController),
                                  buildTextField(
                                      "Address", toAddressController),
                                  buildTextField(
                                      "Postal Code", toPostalCodeController),
                                  buildTextField("Mobile", toMobileController),
                                ],
                              ),
                            ),
                          )
                              .animate()
                              .fade(duration: 1000.ms)
                              .scale(delay: 500.ms),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Card 4: Items Detail Section
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return SlideTransition(
                      position: _slideAnimation,
                      child: Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: 500, // Set the width of the card
                          child: Card(
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Items Detail',
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),

                                  // TextField with "Add Item" button
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: itemsDetailController,
                                          decoration: const InputDecoration(
                                            border: OutlineInputBorder(),
                                            labelText: 'Enter Item Name',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: itemQuantityController,
                                          decoration: const InputDecoration(
                                            border: OutlineInputBorder(),
                                            labelText: 'Quantity',
                                          ),
                                          keyboardType: TextInputType.number,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.black,
                                          foregroundColor: Colors.white,
                                        ),
                                        onPressed: () {
                                          if (itemsDetailController
                                                  .text.isNotEmpty &&
                                              itemQuantityController
                                                  .text.isNotEmpty) {
                                            setState(() {
                                              itemsList.add({
                                                "item": itemsDetailController
                                                    .text
                                                    .trim(),
                                                "quantity":
                                                    itemQuantityController.text
                                                        .trim(),
                                              });
                                              itemsDetailController.clear();
                                              itemQuantityController.clear();
                                            });
                                          }
                                        },
                                        child: const Text("Add"),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  // Display the added items as a list
                                  itemsList.isEmpty
                                      ? const Text("No items added yet.")
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: itemsList
                                              .map(
                                                (item) => ListTile(
                                                  title: Text(
                                                      "${item['item']} (Qty: ${item['quantity']})"),
                                                  trailing: IconButton(
                                                    icon: const Icon(
                                                        Icons.delete,
                                                        color: Colors.black),
                                                    onPressed: () {
                                                      setState(() {
                                                        itemsList.remove(item);
                                                      });
                                                    },
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                ],
                              ),
                            ),
                          )
                              .animate()
                              .fade(duration: 1000.ms)
                              .scale(delay: 500.ms),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 20),
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return SlideTransition(
                      position: _slideAnimation,
                      child: Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: 500, // Set the width of the card
                          child: Card(
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  buildTextField('Booking Details',
                                      bookingDetailsController),
                                  buildTextField('Staff', staffController),
                                ],
                              ),
                            ),
                          )
                              .animate()
                              .fade(duration: 1000.ms)
                              .scale(delay: 500.ms),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Card 5: Remaining Fields (Centered and with smaller width)
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return SlideTransition(
                      position: _slideAnimation,
                      child: Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: 500, // Set the width of the card
                          child: Card(
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  buildTextField(
                                      'No. of Boxes', noBoxesController),
                                  buildTextField(
                                      'Net Weight', netWeightController),
                                ],
                              ),
                            ),
                          )
                              .animate()
                              .fade(duration: 1000.ms)
                              .scale(delay: 500.ms),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Card 6: Charges Section
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return SlideTransition(
                      position: _slideAnimation,
                      child: Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: 500, // Set the width of the card
                          child: Card(
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  buildTextField('Courier Charges',
                                      courierChargesController),
                                  buildTextField('Freight Charges',
                                      freightChargesController),
                                  buildTextField(
                                      'Box Charges', boxChargesController),
                                  buildTextField(
                                      'Other Charges', otherChargesController),
                                  buildTextField(
                                      'Total Charges', totalAmountController),
                                ],
                              ),
                            ),
                          )
                              .animate()
                              .fade(duration: 1000.ms)
                              .scale(delay: 500.ms),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Card 7: Additional Fields (Shipper's Account Number, History ID, etc.)

                // Submit Button with Modern Design
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _opacityAnimation,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.black, // Button color
                          padding: const EdgeInsets.symmetric(
                              vertical: 20, horizontal: 30),
                          textStyle: const TextStyle(fontSize: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: submitOrder,
                        child: const Text("Submit Order"),
                      ).animate().fade(duration: 1000.ms).scale(delay: 500.ms),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          border: OutlineInputBorder(),
          labelText: label,
        ),
      ),
    );
  }
}
