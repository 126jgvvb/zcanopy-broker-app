import 'package:flutter/material.dart';
import 'package:zcanopy/services/api_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:zcanopy/pages/itemDetails.dart';

class BrokerCollectionPage extends StatefulWidget {
  final String brokerCode;
  final String sessionToken;

  const BrokerCollectionPage({
    super.key,
    required this.brokerCode,
    required this.sessionToken,
  });

  @override
  State<BrokerCollectionPage> createState() => _BrokerCollectionPageState();
}

class _BrokerCollectionPageState extends State<BrokerCollectionPage> {
  final _apiService = ApiService();
  final database = Hive.box('myStore');

  List<Map<String, dynamic>> properties = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  int currentPage = 1;
  final int itemsPerPage = 10;

  static const List<Map<String, dynamic>> _mockProperties = [
    {
      'id': 'p1',
      'title': 'Bungalow in Ntinda',
      'location': 'Ntinda',
      'price': 250000000,
      'imageUrl': ['https://picsum.photos/400/250?101'],
      'brokersUniqueCode': 'BRK-MUTAASA',
      'bookingState': {'isBooked': false, 'bookingCount': 0},
    },
    {
      'id': 'p2',
      'title': 'Modern Apartment in Kisaasi',
      'location': 'Kisaasi',
      'price': 750000,
      'imageUrl': ['https://picsum.photos/400/250?201'],
      'brokersUniqueCode': 'BRK-KISAA',
      'bookingState': {'isBooked': false, 'bookingCount': 0},
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  Future<void> _loadProperties({bool loadMore = false}) async {
    if (isLoadingMore) return;

    setState(() {
      isLoadingMore = true;
      if (!loadMore) {
        isLoading = true;
        currentPage = 1;
        properties.clear();
      }
    });

    try {
      final response = await _apiService.getBrokerPropertiesForCustomer(
        sessionToken: widget.sessionToken,
        brokerCode: widget.brokerCode,
        page: currentPage,
        limit: itemsPerPage,
      );

      if (response['success'] == true || response['properties'] != null) {
        final newProperties = List<Map<String, dynamic>>.from(response['properties'] ?? []);
        setState(() {
          if (loadMore) {
            properties.addAll(newProperties);
          } else {
            properties = newProperties;
          }
          isLoading = false;
          isLoadingMore = false;
        });
      } else {
        _applyMockFallback(loadMore);
      }
    } catch (e) {
      print('Load broker properties error: $e');
      _applyMockFallback(loadMore);
    }
  }

  void _applyMockFallback(bool loadMore) {
    final fallback = _mockProperties.map((e) => Map<String, dynamic>.from(e)).toList();
    setState(() {
      if (loadMore) {
        properties.addAll(fallback);
      } else {
        properties = fallback;
      }
      isLoading = false;
      isLoadingMore = false;
    });
  }

  void _onPropertyTap(int index) {
    final property = properties[index];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PropertyDetailsPage(itemID: property['id'] ?? ''),
      ),
    );
  }

  Widget _buildPropertyCard(int index) {
    final property = properties[index];
    final images = property['imageUrl'] as List<dynamic>? ?? [];
    final title = property['title'] ?? '';
    final description = property['description'] ?? '';
    final location = property['location'] ?? '';
    final amount = property['amount'] ?? 0;
    final bookingState = property['bookingState'];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _onPropertyTap(index),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (images.isNotEmpty)
              Stack(
                children: [
                  Image.network(
                    images.first,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const SizedBox(
                        height: 250,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Available',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'UGX ${amount.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: const Color.fromARGB(255, 169, 97, 14),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (bookingState != null && bookingState['isBooked'] == true)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${bookingState['bookingCount']} bookings',
                            style: TextStyle(color: Colors.blue.shade700, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.brokerCode} Properties'),
        backgroundColor: const Color.fromARGB(255, 169, 97, 14),
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : properties.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.home_work_outlined, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text('No properties found', style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                )
              : NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200 &&
                        !isLoadingMore) {
                      currentPage++;
                      _loadProperties(loadMore: true);
                    }
                    return false;
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: properties.length + (isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < properties.length) {
                        return _buildPropertyCard(index);
                      } else {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color.fromARGB(255, 169, 97, 14),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
    );
  }
}
