import 'dart:async';
import 'package:flutter/material.dart';
import 'package:zcanopy/pages/network.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:location/location.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zcanopy/pages/session.dart';
import 'package:zcanopy/pages/login.dart';
import 'package:zcanopy/services/api_service.dart';

class LocationPage extends StatefulWidget {
  @override
  _LocationPageState createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  late GoogleMapController _mapController;
  final Set<Marker> _markers = {};
  final database = Hive.box("myStore");
  String? userID = "";
  String? location = "kampala";
  bool isLoading = true;
  late Location _location;
  final _apiService = ApiService();

  // Property data for apartment locations
List<Map<String, dynamic>> _properties = [
  {
    "title": "Luxury Apartment",
    "location": "Banda, Kampala",
    "price": 360000,
    "rating": 4.7,
    "type": "Apartment",
    "lat": 0.340556,   // Banda
    "lng": 32.614167,
  },
  {
    "title": "Modern Condo",
    "location": "Kirinya, Kampala",
    "price": 280000,
    "rating": 4.2,
    "type": "Condo",
    "lat": 0.353889,   // Kirinya
    "lng": 32.676389,
  },
  {
    "title": "City View Flats",
    "location": "Mukono",
    "price": 250000,
    "rating": 4.6,
    "type": "Flat",
    "lat": 0.353333,   // Mukono Town
    "lng": 32.755278,
  },
  {
    "title": "Garden House",
    "location": "Wakiso",
    "price": 3200000,
    "rating": 4.3,
    "type": "House",
    "lat": 0.404444,   // Wakiso
    "lng": 32.459444,
  },
  {
    "title": "Downtown Residence",
    "location": "Banda, Kampala",
    "price": 290000,
    "rating": 4.8,
    "type": "Apartment",
    "lat": 0.342000,   // Banda (near trading center)
    "lng": 32.618500,
  },
  {
    "title": "Suburban Villa",
    "location": "Kitintale",
    "price": 350000,
    "rating": 4.6,
    "type": "House",
    "lat": 0.309722,   // Kitintale
    "lng": 32.610556,
  },
  {
    "title": "Lake View Apartments",
    "location": "Bweyogerere",
    "price": 320000,
    "rating": 4.7,
    "type": "Apartment",
    "lat": 0.357778,   // Bweyogerere
    "lng": 32.681111,
  },
];


  @override
  void initState() {
    super.initState();
    _location = Location();
    userID = database.get('userID');
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final data = await _apiService.getNearbyProperties(
        latitude: 0.3476,
        longitude: 32.5825,
        radius: 10,
        limit: 50,
      );

      if (data['success'] == true && data['properties'] is List) {
        final fetched = (data['properties'] as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        if (fetched.isNotEmpty) {
          setState(() {
            _properties = fetched;
          });
          return;
        }
      }
    } catch (e) {
      print('Load nearby properties error: $e');
    }

    try {
      _loadMarkers();
    } catch (e) {
      print("Error initializing markers: $e");
    }
  }

  Future<void> getCurrentLocationName(lat, long) async {
   final isSessionValid = await SessionService.validateSession();
    if (!isSessionValid) {
      await forceLogout(context);
    }
 
    try {
      final data = await NetworkService.get(
        'http://127.0.0.1:4000/properties/resolve-location-name?lat=${lat}&long=${long}',
      );
      location = data['locationName'];
      return;
    } catch (e) {
      print(e);
    }
  }

 Future<void> forceLogout(BuildContext context) async {
    await database.clear();
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Future<void> loadInitialData() async {
   final isSessionValid = await SessionService.validateSession();
    if (!isSessionValid) {
      if (mounted) {
        await forceLogout(context);
      }
    }
 
    var data = await fetchData(userID, location);
    setState(() {
      _properties = data.nearByProperties;
    });
  }

  fetchData(userID, location) async {
    try {
      final data = await NetworkService.get(
        'http://127.0.0.1:4000/listings/get-nearby-properties-to-plot?userID=${userID}&location=${location}',
      );
      return data;
    } catch (e) {
      print(e);
    }
  }

  void _loadMarkers() {
    try {
      Set<Marker> markers = {};

      for (int i = 0; i < _properties.length; i++) {
        try {
          final property = _properties[i];

          // Create a marker for each property with different colors based on property type
          BitmapDescriptor markerIcon;
          switch (property['type']) {
            case 'Apartment':
              markerIcon = BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueOrange,
              );
              break;
            case 'House':
              markerIcon = BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueOrange,
              );
              break;
            case 'Condo':
              markerIcon = BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueGreen,
              );
              break;
            case 'Flat':
              markerIcon = BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueRed,
              );
              break;
            default:
              markerIcon = BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueViolet,
              );
          }

          markers.add(
            Marker(
              markerId: MarkerId('property_$i'),
              position: LatLng(property['lat'], property['lng']),
              infoWindow: InfoWindow(
                title: property['title'],
                snippet: '${property['location']} - UGX ${property['price']}',
              ),
              icon: markerIcon,
            ),
          );
        } catch (e) {
          print("Error creating marker for property $i: $e");
        }
      }

      setState(() {
        _markers.clear();
        _markers.addAll(markers);
      });
    } catch (e) {
      print("Error loading markers: $e");
    }
  }

  void _onMapCreated(GoogleMapController controller) async {
    try {
      _mapController = controller;

      // Move camera to focus on properties
      if (_properties.isNotEmpty) {
        LocationData currentLocation = await _location.getLocation();
        double lat = currentLocation.latitude!;
        double lng = currentLocation.longitude!;

        _mapController.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(lat, lng), // Kampala coordinates
              zoom: 12.0,
            ),
          ),
        );
      }
    } catch (e) {
      print("Error creating map: $e");
    }
  }

  Future<void> _openInGoogleMaps() async {
    try {
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Location services are disabled')),
          );
          return;
        }
      }

      PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Location permission denied')));
          return;
        }
      }

      LocationData currentLocation = await _location.getLocation();
      double lat = currentLocation.latitude!;
      double lng = currentLocation.longitude!;
      List<String> markerParams = _properties
          .map((prop) => 'markers=color:red|${prop['lat']},${prop['lng']}')
          .toList();
      String markersStr = markerParams.join('&');
      String url = 'comgooglemaps://?center=$lat,$lng&zoom=12&$markersStr';
      Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        // Fallback to web Google Maps centered on user location
        String webUrl = 'https://www.google.com/maps/@$lat,$lng,12z';
        await launchUrl(Uri.parse(webUrl));
      }
    } catch (e) {
      print('Error opening Google Maps: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to open Google Maps')));
    }
  }

  gettCurrentCoords() async {
    LocationData currentLocation = await _location.getLocation();
    double lat = currentLocation.latitude!;
    double lng = currentLocation.longitude!;
    print("Current location: $lat, $lng");
    return LatLng(lat, lng);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Apartment Locations',
          style: TextStyle(color: Colors.white),
        ),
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
          color: Colors.white.withOpacity(0.85),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: Color.fromARGB(255, 169, 97, 14),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Find your property in $location',
                        style: TextStyle(fontSize: 16, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: ElevatedButton(
                  onPressed: _openInGoogleMaps,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 169, 97, 14),
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Open in Google Maps'),
                ),
              ),
              SizedBox(height: 8),
              Expanded(
                child: GoogleMap(
                  onMapCreated: _onMapCreated,
                  initialCameraPosition: CameraPosition(
                    target: LatLng(-0.336581, 32.572250), // Kampala coordinates
                    zoom: 12,
                  ),
                  markers: _markers,
                  myLocationEnabled: false, // Exclude human face tracking
                  myLocationButtonEnabled: false, // Exclude human face tracking
                  buildingsEnabled: true,
                  indoorViewEnabled: true,
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          try {
            _loadMarkers();
          } catch (e) {
            print("Error refreshing markers: $e");
          }
        },
        child: Icon(Icons.refresh, color: Colors.white),
        backgroundColor: Color.fromARGB(255, 169, 97, 14),
      ),
    );
  }
}
