import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:location/location.dart';

class PropertiesPage extends StatefulWidget {
  const PropertiesPage({super.key});

  @override
  State<PropertiesPage> createState() => _PropertiesPageState();
}

class _PropertiesPageState extends State<PropertiesPage> {
  final ImagePicker picker = ImagePicker();
  Location _location = Location();

  final List<Map<String, dynamic>> properties = [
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

  int accountDaysRemaining = 30;

  // Get properties with bookings in queue (pending bookings)
  List<Map<String, dynamic>> get _propertiesWithPendingBookings {
    return properties.where((property) => property["bookingsInQueue"] > 0).toList();
  }

  // Get currently booked properties (properties with bookings but no queue)
  List<Map<String, dynamic>> get _currentlyBookedProperties {
    return properties.where((property) => 
      property["bookings"] > 0 && property["bookingsInQueue"] == 0).toList();
  }

  // Get newly uploaded items (properties with no bookings)
  List<Map<String, dynamic>> get _newlyUploadedProperties {
    return properties.where((property) => property["bookings"] == 0).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Properties", style: TextStyle(color: Colors.white)),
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
        child: Column(
            children: [
              // Days Remaining (Account level)
              Container(
                padding: const EdgeInsets.all(16),
                color: Color.fromARGB(255, 169, 97, 14).withOpacity(0.1),
                width: double.infinity,
                child: Text(
                  "Subscription Days Remaining: $accountDaysRemaining",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),

              // Properties List
              Expanded(
                child: properties.isEmpty
                    ? const Center(
                        child: Text("No properties uploaded yet"))
                    : ListView(
                        padding: const EdgeInsets.all(12),
                        children: [
                          // Currently Booked Properties Section
                          if (_currentlyBookedProperties.isNotEmpty) ...[
                            const SectionHeader(title: "Currently Booked Properties"),
                            SizedBox(
                              height: 450,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: _currentlyBookedProperties
                                    .map((property) => PropertyCard(property: property))
                                    .toList(),
                              ),
                            ),
                          ],

                          // Properties with Pending Bookings Section
                          if (_propertiesWithPendingBookings.isNotEmpty) ...[
                            const SectionHeader(title: "Properties with Pending Bookings"),
                            SizedBox(
                              height: 450,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: _propertiesWithPendingBookings
                                    .map((property) => PropertyCard(property: property))
                                    .toList(),
                              ),
                            ),
                          ],

                          // Newly Uploaded Properties Section
                          if (_newlyUploadedProperties.isNotEmpty) ...[
                            const SectionHeader(title: "Newly Uploaded Properties"),
                            SizedBox(
                              height: 450,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: _newlyUploadedProperties
                                    .map((property) => PropertyCard(property: property))
                                    .toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
              )
            ],
          ),
        ),
    //  ),

      // Floating button to add property
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddPropertyDialog,
        backgroundColor: Color.fromARGB(255, 169, 97, 14),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Add Property", style: TextStyle(color: Colors.white)),
      ),
    );
  }

  // Dialog for adding new property
  void _showAddPropertyDialog() {
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController locationCtrl = TextEditingController();
    List<String> selectedImages = [];
    String? selectedVideo;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          return AlertDialog(
            insetPadding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            content: Container(
              width: 500, // Increased width
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Add New Property",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 169, 97, 14),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.all(10),
                      labelText: "Property Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      prefixIcon: Icon(Icons.home),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: locationCtrl,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.all(10),
                      labelText: "Location",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      prefixIcon: Icon(Icons.location_on),
                    ),
                  ),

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
                      backgroundColor: Color.fromARGB(255, 169, 97, 14),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.image, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          "Upload Images",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    ),
                  ),

                  if (selectedImages.isNotEmpty)
                    const SizedBox(height: 15),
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
                      backgroundColor: Color.fromARGB(255, 169, 97, 14),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.videocam, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          "Upload Video",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    ),
                  ),

                  if (selectedVideo != null)
                    const SizedBox(height: 15),
                  if (selectedVideo != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.videocam, color: Colors.redAccent),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Video selected: ${selectedVideo!.split('/').last}",
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "Cancel",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 169, 97, 14),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 25, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  if (nameCtrl.text.isNotEmpty &&
                      locationCtrl.text.isNotEmpty) {
                    // Show property details dialog
                    _showPropertyDetailsDialog(
                      ctx,
                      nameCtrl.text,
                      locationCtrl.text,
                      selectedImages,
                      selectedVideo,
                    );
                  }
                },
                child: const Text(
                  "Next",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          );
        });
      },
    );
  }

  // Dialog for property details (bedrooms, bathrooms, etc.)
  void _showPropertyDetailsDialog(
    BuildContext context,
    String name,
    String location,
    List<String> images,
    String? video,
  ) {
    final TextEditingController bedroomsCtrl = TextEditingController();
    final TextEditingController bathroomsCtrl = TextEditingController();
    final TextEditingController sizeCtrl = TextEditingController();
    bool hasKitchen = true;
    bool hasLivingRoom = true;
    double? latitude;
    double? longitude;

    // Get current location
    _getCurrentLocation().then((loc) {
      if (loc != null) {
        latitude = loc.latitude;
        longitude = loc.longitude;
      }
    });

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          return AlertDialog(
            insetPadding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            content: Container(
              width: 500, // Increased width
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Property Details",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 169, 97, 14),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: bedroomsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.all(10),
                      labelText: "Number of Bedrooms",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      prefixIcon: Icon(Icons.bed),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: bathroomsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.all(10),
                      labelText: "Number of Bathrooms",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      prefixIcon: Icon(Icons.bathtub),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: sizeCtrl,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.all(10),
                      labelText: "Size (sqft) - Optional",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      prefixIcon: Icon(Icons.square_foot),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Kitchen:",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Switch(
                        value: hasKitchen,
                        onChanged: (val) {
                          setDialogState(() {
                            hasKitchen = val;
                          });
                        },
                        activeColor: Color.fromARGB(255, 169, 97, 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Living Room:",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Switch(
                        value: hasLivingRoom,
                        onChanged: (val) {
                          setDialogState(() {
                            hasLivingRoom = val;
                          });
                        },
                        activeColor: Color.fromARGB(255, 169, 97, 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      "Note: Your current location will be used as the property location",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "Back",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 169, 97, 14),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 25, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    properties.add({
                      "id": "P${properties.length + 1001}",
                      "name": name,
                      "location": location,
                      "dateUploaded": DateTime.now().toString().split(' ')[0],
                      "daysRemaining": 30, // Default to 30 days
                      "visible": true,
                      "bookings": 0,
                      "bookingsInQueue": 0,
                      "images": images,
                      "mainImage": images.isNotEmpty ? images[0] : null,
                      "video": video,
                      "bedrooms": int.tryParse(bedroomsCtrl.text) ?? 0,
                      "bathrooms": int.tryParse(bathroomsCtrl.text) ?? 0,
                      "kitchen": hasKitchen,
                      "livingRoom": hasLivingRoom,
                      "size": sizeCtrl.text.isNotEmpty ? "${sizeCtrl.text} sqft" : "",
                      "latitude": latitude ?? 0.0,
                      "longitude": longitude ?? 0.0,
                    });
                  });
                  Navigator.pop(ctx); // Close property details dialog
                  Navigator.pop(ctx); // Close add property dialog
                },
                child: const Text(
                  "Save",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          );
        });
      },
    );
  }

  // Get current location
  Future<LocationData?> _getCurrentLocation() async {
    try {
      bool _serviceEnabled;
      PermissionStatus _permissionGranted;

      _serviceEnabled = await _location.serviceEnabled();
      if (!_serviceEnabled) {
        _serviceEnabled = await _location.requestService();
        if (!_serviceEnabled) return null;
      }

      _permissionGranted = await _location.hasPermission();
      if (_permissionGranted == PermissionStatus.denied) {
        _permissionGranted = await _location.requestPermission();
        if (_permissionGranted != PermissionStatus.granted) return null;
      }

      return await _location.getLocation();
    } catch (e) {
      print("Error getting location: $e");
      return null;
    }
  }
}

// Section Header Widget
class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color.fromARGB(255, 169, 97, 14),
        ),
      ),
    );
  }
}

// Property Card Widget
class PropertyCard extends StatelessWidget {
  final Map<String, dynamic> property;

  const PropertyCard({Key? key, required this.property}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350,
      height: 880,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main property image
              if (property["mainImage"] != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    property["mainImage"],
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.home,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
              const SizedBox(height: 12),

              // Location and Date Uploaded
              Text(
                "Location: ${property["location"]}",
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              Text(
                "Date: ${property["dateUploaded"]}",
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),

              const SizedBox(height: 8),

              // Images
              property["images"].isNotEmpty
                  ? SizedBox(
                      height: 80,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: property["images"]
                            .map<Widget>((file) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      File(file),
                                      width: 80,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Icon(Icons.broken_image, size: 40);
                                      },
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    )
                  : const Text("No images", style: TextStyle(fontSize: 12)),

              const SizedBox(height: 8),

              // Video Option
              if (property["video"] != null)
                Row(
                  children: [
                    const Icon(Icons.videocam, color: Colors.redAccent, size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        property["video"].split('/').last,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.redAccent.shade200,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 10),

              // Property facts
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${property["bedrooms"]} bed",
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    "${property["bathrooms"]} bath",
                    style: const TextStyle(fontSize: 12),
                  ),
                  if (property["size"].isNotEmpty)
                    Text(
                      property["size"],
                      style: const TextStyle(fontSize: 12),
                    ),
                ],
              ),

              const SizedBox(height: 10),

              // Bookings Information
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Bookings: ${property["bookings"]}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  Text(
                    "Queue: ${property["bookingsInQueue"]}",
                    style: TextStyle(
                      color: property["bookingsInQueue"] > 0 
                        ? Colors.orange 
                        : Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Decline Option
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(0, 0),
                  ),
                  onPressed: () {
                    // Handle decline showing
                  },
                  child: const Text(
                    "Decline", 
                    style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
