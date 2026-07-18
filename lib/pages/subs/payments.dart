import 'package:flutter/material.dart';

class PaymentsPage extends StatefulWidget {
  const PaymentsPage({super.key});

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  String selectedPayment = "MTN Mobile Money";
  TextEditingController phoneController = TextEditingController();

  // Example transaction history (from backend in real app)
  final List<Map<String, String>> transactions = [
    {
      "method": "MTN Mobile Money",
      "amount": "UGX 20,000",
      "status": " Success",
      "date": "2025-08-20"
    },
    {
      "method": "Airtel Money",
      "amount": "UGX 35,000",
      "status": " Failed",
      "date": "2025-08-18"
    },
    {
      "method": "MTN Mobile Money",
      "amount": "UGX 40,000",
      "status": " Success",
      "date": "2025-08-15"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text("Payments",style:TextStyle(color:Colors.white)),
          centerTitle: true,
          backgroundColor: Color.fromARGB(255, 169, 97, 14),
        ),
        body: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/background.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
            //  color: Colors.white.withOpacity(0.85),
                   decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/background.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Current Selection Widget
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:
                            Color.fromARGB(255, 169, 97, 14).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.payment,
                              color: Color.fromARGB(255, 169, 97, 14),
                              size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Current Payment: $selectedPayment",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Payment Options
                    const Text(
                      "Select Payment Method",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    RadioListTile(
                      title: const Text("MTN Mobile Money"),
                      value: "MTN Mobile Money",
                      groupValue: selectedPayment,
                      onChanged: (value) {
                        setState(() {
                          selectedPayment = value.toString();
                        });
                      },
                    ),
                    RadioListTile(
                      title: const Text("Airtel Money"),
                      value: "Airtel Money",
                      groupValue: selectedPayment,
                      onChanged: (value) {
                        setState(() {
                          selectedPayment = value.toString();
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    // Phone Number Input
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.all(10),
                        labelText: "Enter Mobile Number",
                        prefixIcon: const Icon(Icons.phone_android),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Pay Button
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          String number = phoneController.text.trim();
                          if (number.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text("Please enter a mobile number")),
                            );
                            return;
                          }

                          // TODO: integrate with real payment API here
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  "Initiating payment via $selectedPayment for number $number..."),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 169, 97, 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text("Pay Now",
                            style:
                                TextStyle(fontSize: 18, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Previous Transactions
                    const Text(
                      "Previous Transactions",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final tx = transactions[index];
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: Icon(
                                tx["method"] == "MTN Mobile Money"
                                    ? Icons.sim_card
                                    : Icons.phone_iphone,
                                color: Color.fromARGB(255, 169, 97, 14),
                              ),
                              title: Text("${tx["amount"]} - ${tx["method"]}"),
                              subtitle: Text(tx["date"] ?? ""),
                              trailing: Text(
                                tx["status"] ?? "",
                                style: TextStyle(
                                  color: tx["status"]!.contains("Success")
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  ],
                ),
              ),
            )));
  }
}
