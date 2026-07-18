import 'package:flutter/material.dart';
import 'package:zcanopy/services/api_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:zcanopy/pages/broker_collection_page.dart';

class PaywallPage extends StatefulWidget {
  final Map<String, dynamic> property;
  final String sessionToken;

  const PaywallPage({
    super.key,
    required this.property,
    required this.sessionToken,
  });

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _careerCtrl = TextEditingController();
  final database = Hive.box('myStore');
  final _apiService = ApiService();

  bool _isLoading = false;
  bool _isPaying = false;
  String? _accessCode;
  String? _transactionId;

  @override
  void initState() {
    super.initState();
    _emailCtrl.text = database.get('email') ?? '';
    _phoneCtrl.text = database.get('phoneNumber') ?? '';
  }

  Future<void> _processPayment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isPaying = true;
    });

    try {
      final brokerCode = widget.property['brokersUniqueCode'] ?? '';
      final propertyId = widget.property['id'];
      final amount = widget.property['amount'] ?? 5000;

      final response = await _apiService.initiatePropertyAccessPayment(
        sessionToken: widget.sessionToken,
        brokerCode: brokerCode,
        propertyId: propertyId,
        amount: amount,
        customerEmail: _emailCtrl.text.isNotEmpty ? _emailCtrl.text : null,
        customerPhone: _phoneCtrl.text.isNotEmpty ? _phoneCtrl.text : null,
        customerName: database.get('username') ?? 'Customer',
        careerExamples: _careerCtrl.text.isNotEmpty ? _careerCtrl.text : null,
      );

      if (response['success'] == true) {
        setState(() {
          _accessCode = response['referenceNumber'];
          _transactionId = response['transactionId'];
        });

        _showSuccessDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Payment failed')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment error: $e')),
      );
    } finally {
      setState(() {
        _isPaying = false;
      });
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Payment Successful'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Access Code: $_accessCode'),
            const SizedBox(height: 8),
            const Text('You can now view all properties from this broker.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => BrokerCollectionPage(
                    brokerCode: widget.property['brokersUniqueCode'] ?? '',
                    sessionToken: widget.sessionToken,
                  ),
                ),
              );
            },
            child: const Text('View Properties'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final propertyTitle = widget.property['title'] ?? 'Property Access';
    final brokerCode = widget.property['brokersUniqueCode'] ?? '';
    final amount = widget.property['amount'] ?? 5000;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Unlock Property Access'),
        backgroundColor: const Color.fromARGB(255, 169, 97, 14),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.brown.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color.fromARGB(255, 169, 97, 14)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      propertyTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Broker: $brokerCode'),
                    Text('Access Fee: UGX ${amount.toStringAsFixed(0)}'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Contact Information (Optional)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty && !value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value != null && value.isNotEmpty && value.length < 10) {
                    return 'Please enter a valid phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _careerCtrl,
                decoration: const InputDecoration(
                  labelText: 'Career Examples / Notes (Optional)',
                  prefixIcon: Icon(Icons.work_outline),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isPaying ? null : _processPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 169, 97, 14),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: _isPaying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          'Pay UGX ${amount.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
