import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../data/housing_taxonomy.dart';
import 'package:http/http.dart' as http;

class PropertiesPage extends StatefulWidget {
  const PropertiesPage({super.key});

  @override
  State<PropertiesPage> createState() => _PropertiesPageState();
}

class _PropertiesPageState extends State<PropertiesPage> {
  final ImagePicker picker = ImagePicker();
  bool isLoading = false;
  bool startFetch = false;
  List<Map<String, dynamic>> properties = [
    {
      "id": "P1001",
      "name": "Modern Apartment",
      "location": "Kampala",
      "dateUploaded": "2025-08-20",
      "daysRemaining": 25,
      "visible": true,
      "bookings": 3,
      "bookingsInQueue": 2,
      "images": [
        "assets/newHomes/kampala1.jpg",
        "assets/newHomes/kampala2.jpg",
        "assets/newHomes/kampala3.jpg"
      ],
      "mainImage": "assets/newHomes/kampala1.jpg",
      "video": null,
      "bedrooms": 3,
      "bathrooms": 2,
      "kitchen": true,
      "livingRoom": true,
      "size": "1200 sqft",
      "latitude": 0.3476,
      "longitude": 32.5825,
    },
    {
      "id": "P1002",
      "name": "Luxury Villa",
      "location": "Entebbe",
      "dateUploaded": "2025-08-18",
      "daysRemaining": 20,
      "visible": true,
      "bookings": 5,
      "bookingsInQueue": 0,
      "images": [
        "assets/newHomes/kampala4.jpg",
        "assets/newHomes/kampala5.jpg",
        "assets/newHomes/kampala6.jpg"
      ],
      "mainImage": "assets/newHomes/kampala4.jpg",
      "video": null,
      "bedrooms": 5,
      "bathrooms": 4,
      "kitchen": true,
      "livingRoom": true,
      "size": "2500 sqft",
      "latitude": 0.0645,
      "longitude": 32.4592,
    },
    {
      "id": "P1003",
      "name": "Studio Apartment",
      "location": "Jinja",
      "dateUploaded": "2025-08-21",
      "daysRemaining": 28,
      "visible": true,
      "bookings": 1,
      "bookingsInQueue": 1,
      "images": [
        "assets/newHomes/kampala7.jpg",
        "assets/newHomes/kampala8.jpg"
      ],
      "mainImage": "assets/newHomes/kampala7.jpg",
      "video": null,
      "bedrooms": 1,
      "bathrooms": 1,
      "kitchen": true,
      "livingRoom": false,
      "size": "500 sqft",
      "latitude": 0.4306,
      "longitude": 33.2006,
    },
    {
      "id": "P1004",
      "name": "Family Home",
      "location": "Mbarara",
      "dateUploaded": "2025-08-22",
      "daysRemaining": 30,
      "visible": true,
      "bookings": 0,
      "bookingsInQueue": 0,
      "images": [
        "assets/newHomes/kampala2.jpg",
        "assets/newHomes/kampala4.jpg",
        "assets/newHomes/kampala6.jpg"
      ],
      "mainImage": "assets/newHomes/kampala2.jpg",
      "video": null,
      "bedrooms": 4,
      "bathrooms": 3,
      "kitchen": true,
      "livingRoom": true,
      "size": "2000 sqft",
      "latitude": -0.6057,
      "longitude": 30.6773,
    },
  ];

  Future<void> _getProperties() async {
    setState(() => isLoading = true);

    try {
      final url =
          Uri.parse("https://my_Server_url/data/get_properties?user_id=124342");

      final response = await http.get(url);

      if (response.statusCode == 200) {
//        final List<dynamic> data = json.decode(response.body);
        var data = json.decode(response.body);

        setState(() {
          properties = data;
          print("payment results: ${data}");
        });
      } else {
        debugPrint("Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Network error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

// Dialog for adding new property
  void _showAddPropertyDialog() {
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController locationCtrl = TextEditingController();
    final TextEditingController descriptionCtrl = TextEditingController();
    List<String> selectedImages = [];
    String? selectedVideo;
    String? selectedPropertyType;
    Map<String, dynamic>? selectedFeatures;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          return AlertDialog(
            backgroundColor:Colors.grey[700],
            insetPadding: const EdgeInsets.all(20),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            content: Container(
              width: 500, // Increased width,
              child: SingleChildScrollView(
                // Added SingleChildScrollView to prevent overflow
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Add New Property",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      style: TextStyle(color: Colors.white),
                      cursorColor: Color.fromARGB(255, 169, 97, 14),
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.all(10),
                        labelText: "Property Name",
                        labelStyle: TextStyle(color: Colors.white),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14)),
                          //   borderRadius:BorderRadius.circular(12)
                        ),
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14)),
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        prefixIcon: Icon(Icons.home, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      style: TextStyle(color: Colors.white),
                      controller: locationCtrl,
                      cursorColor: Color.fromARGB(255, 169, 97, 14),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.all(10),
                        labelText: "Location",
                        labelStyle: TextStyle(color: Colors.white),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14)),
                          //   borderRadius:BorderRadius.circular(12)
                        ),
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14)),
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        prefixIcon:
                            Icon(Icons.location_on, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Property Type Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedPropertyType,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.all(10),
                        labelText: "Property Type",
                        labelStyle: TextStyle(color: Colors.white),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14)),
                          //   borderRadius:BorderRadius.circular(12)
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        prefixIcon: Icon(Icons.category, color: Colors.white),
                      ),
                      items:
                          HousingTaxonomy.getPropertyTypes().map((String type) {
                        return DropdownMenuItem(
                          value: type,
                          child:
                              Text(type, style: TextStyle(color: Colors.black)),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setDialogState(() {
                          selectedPropertyType = newValue;
                          selectedFeatures =
                              HousingTaxonomy.getFeaturesForType(newValue!);
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    const SizedBox(height: 20),

                    // Upload Images
                    ElevatedButton(
                      onPressed: () async {
                        final List<XFile> files =
                            await picker.pickMultiImage(); // multiple images
                        if (files.isNotEmpty) {
                          setDialogState(() {
                            selectedImages = files.map((f) => f.path).toList();
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.image,
                              color: Color.fromARGB(255, 169, 97, 14)),
                          SizedBox(width: 8),
                          Text(
                            "Upload Images",
                            style: TextStyle(
                                color: Color.fromARGB(255, 169, 97, 14),
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    // Dynamic fields based on selected property type
                    if (selectedPropertyType != null &&
                        selectedFeatures != null) ...[
                      const SizedBox(height: 20),
                      const Text(
                        "Property Features:",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ..._buildFeatureFields(selectedFeatures!),
                    ],

                    const SizedBox(height: 20),

                    // Description field
                    TextField(
                      style: TextStyle(color: Colors.white),
                      controller: descriptionCtrl,
                      maxLines: 3,
                      cursorColor: Color.fromARGB(255, 169, 97, 14),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.all(10),
                        labelText: "More on location description (Optional)",
                        labelStyle: TextStyle(color: Colors.white),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14)),
                          //   borderRadius:BorderRadius.circular(12)
                        ),
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14)),
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        prefixIcon:
                            Icon(Icons.description, color: Colors.white),
                      ),
                    ),

                    if (selectedImages.isNotEmpty) const SizedBox(height: 15),
                    if (selectedImages.isNotEmpty)
                      SizedBox(
                        height: 100,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: selectedImages
                              .map((file) => Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.file(
                                        File(file),
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),

                    const SizedBox(height: 20),

                    // Upload Video
                    ElevatedButton(
                      onPressed: () async {
                        final XFile? file = await picker.pickVideo(
                          source: ImageSource.gallery,
                        );
                        if (file != null) {
                          setDialogState(() {
                            selectedVideo = file.path;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.videocam,
                              color: Color.fromARGB(255, 169, 97, 14)),
                          SizedBox(width: 8),
                          Text(
                            "Upload Video",
                            style: TextStyle(
                                color: Color.fromARGB(255, 169, 97, 14),
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    if (selectedVideo != null) const SizedBox(height: 15),
                    if (selectedVideo != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.videocam,
                                color: Color.fromARGB(255, 169, 97, 14)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "Video selected: ${selectedVideo!.split('/').last}",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color.fromARGB(255, 169, 97, 14),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        "Note: Your current location will be used as the property location",
                        style: TextStyle(
                          fontSize: 14,
                          color: Color.fromARGB(255, 169, 97, 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "Cancel",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  // Add the property directly without showing the second dialog
                  setState(() {
                    properties.add({
                      "id": "P${properties.length + 1001}",
                      "name": nameCtrl.text,
                      "location": locationCtrl.text,
                      "dateUploaded": DateTime.now().toString().split(' ')[0],
                      "daysRemaining": 30, // Default to 30 days
                      "visible": true,
                      "bookings": 0,
                      "bookingsInQueue": 0,
                      "images": selectedImages,
                      "mainImage":
                          selectedImages.isNotEmpty ? selectedImages[0] : null,
                      "video": selectedVideo,
                      "propertyType": selectedPropertyType!,
                      "description": descriptionCtrl.text,
                      "bedrooms":
                          0, // Default values since we're not collecting these anymore
                      "bathrooms": 0,
                      "kitchen": true,
                      "livingRoom": true,
                      "size": "",
                      "latitude":
                          0.0, // Default values since we're not collecting these anymore
                      "longitude": 0.0,
                    });
                  });
                  Navigator.pop(ctx); // Close add property dialog
                },
                child: const Text(
                  "Next",
                  style: TextStyle(
                    color: Color.fromARGB(255, 169, 97, 14),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          );
        });
      },
    );
  }

  // Helper method to build feature fields dynamically
  List<Widget> _buildFeatureFields(Map<String, dynamic> features) {
    List<Widget> featureWidgets = [];

    features.forEach((key, value) {
      if (value is bool) {
        featureWidgets.add(
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatFeatureName(key),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              Switch(
                value: value,
                onChanged: (val) {},
                activeColor: Colors.white,
              ),
            ],
          ),
        );
      } else {
        featureWidgets.add(
          TextField(
            style: TextStyle(color: Colors.white),
            cursorColor: Color.fromARGB(255, 169, 97, 14),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.all(10),
              labelText: _formatFeatureName(key),
              labelStyle: const TextStyle(color: Colors.white),
              focusedBorder: OutlineInputBorder(
                  borderSide:
                      BorderSide(color: Color.fromARGB(255, 169, 97, 14)),
                  borderRadius: BorderRadius.circular(12)),
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            controller: TextEditingController(text: value.toString()),
          ),
        );
        featureWidgets.add(const SizedBox(height: 15));
      }
    });

    return featureWidgets;
  }

  // Helper method to format feature names
  String _formatFeatureName(String name) {
    // Split camelCase and capitalize first letter of each word
    final RegExp regExp = RegExp('(?<=[a-z])[A-Z]');
    String formattedName = name.replaceAllMapped(
      regExp,
      (Match match) => ' ${match.group(0)}',
    );
    return '${formattedName[0].toUpperCase()}${formattedName.substring(1)}';
  }

  @override
  void initState() {
    super.initState();
    startFetch ? _getProperties(): '' ;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.brown,
        title:
            const Text("My Properties", style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
              color: Colors.white,
              iconSize: 30.0,
              onPressed: () {
                _showAddPropertyDialog();
              },
              icon: Icon(Icons.add)),
          Tooltip(
            message: 'Add property',
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage('assets/background.jpg'), fit: BoxFit.cover),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Subscription Days Remaining: 30",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // --- Currently Booked Properties ---
              const Text(
                "Currently Booked Properties",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown),
              ),
              const SizedBox(height: 12),
              PropertyCard(
                images: [
                  "https://picsum.photos/400/200",
                  "https://picsum.photos/401/200",
                  "https://picsum.photos/402/200",
                ],
                location: "Entebbe",
                date: "2025-08-18",
                beds: 5,
                baths: 4,
                sqft: 2500,
                bookings: 5,
                queue: 0,
                status: "Booked",
                showActions: false,
              ),

              const SizedBox(height: 25),

              // --- Pending Bookings ---
              Row(
                children: [
                  const Text(
                    "Properties with Pending Bookings",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.brown),
                  ),
                  const Spacer(), // This will push the button to the right without causing overflow
                ],
              ),
              const SizedBox(height: 12),
              PropertyCard(
                images: [
                  "https://picsum.photos/400/201",
                  "https://picsum.photos/401/201",
                  "https://picsum.photos/402/201",
                ],
                location: "Kampala",
                date: "2025-08-19",
                beds: 3,
                baths: 2,
                sqft: 1800,
                bookings: 2,
                queue: 1,
                status: "Pending",
                showActions: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PropertyCard extends StatelessWidget {
  final List<String> images;
  final String location;
  final String date;
  final int beds;
  final int baths;
  final int sqft;
  final int bookings;
  final int queue;
  final String status;
  final bool showActions;

  const PropertyCard({
    super.key,
    required this.images,
    required this.location,
    required this.date,
    required this.beds,
    required this.baths,
    required this.sqft,
    required this.bookings,
    required this.queue,
    required this.status,
    required this.showActions,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.brown,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Image Gallery (Horizontal Scroll) ---
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      images[index],
                      width: 220,
                      height: 160,
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // --- Location & Date ---
            Text("Location: $location",
                style: const TextStyle(color: Colors.white)),
            Text("Date: $date", style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 8),

            // --- Beds, Baths, Sqft ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("$beds bed",style: TextStyle(color: Colors.white),),
                Text("$baths bath", style: TextStyle(color: Colors.white)),
                Text("$sqft sqft", style: TextStyle(color: Colors.white)),
              ],
            ),
            const SizedBox(height: 6),

            // --- Bookings and Queue ---
            Text("Bookings: $bookings    Queue: $queue",
                style: TextStyle(color: Colors.white)),

            const SizedBox(height: 12),

            // --- Status / Actions ---
            showActions
                ? Row(
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {},
                        child: const Text("Approve",
                            style: TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {},
                        child: const Text("Decline",
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  )
                : Align(
                    alignment: Alignment.centerRight,
                    child: Chip(
                      backgroundColor: Colors.green[100],
                      label: Text(
                        status,
                        style: const TextStyle(
                            color: Colors.green, fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
          ],
        ),
      ),
    );
  }
}
