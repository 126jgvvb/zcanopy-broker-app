import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationPage extends StatefulWidget {
  @override
  _LocationPageState createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  late GoogleMapController _mapController;
  final Set<Marker> _markers = {};
  
  // Property data for apartment locations
  final List<Map<String, dynamic>> _properties = [
    {
      "title": "Luxury Apartment",
      "location": "Banda, Kampala",
      "price": 360000,
      "rating": 4.7,
      "type": "Apartment",
      "lat": -0.339581,
      "lng": 32.575250,
    },
    {
      "title": "Modern Condo",
      "location": "Kirinya, Kampala",
      "price": 280000,
      "rating": 4.2,
      "type": "Condo",
      "lat": -0.329581,
      "lng": 32.565250,
    },
    {
      "title": "City View Flats",
      "location": "Mukono",
      "price": 250000,
      "rating": 4.6,
      "type": "Flat",
      "lat": -0.349581,
      "lng": 32.585250,
    },
    {
      "title": "Garden House",
      "location": "Wakiso",
      "price": 3200000,
      "rating": 4.3,
      "type": "House",
      "lat": -0.319581,
      "lng": 32.555250,
    },
    {
      "title": "Downtown Residence",
      "location": "Banda, Kampala",
      "price": 290000,
      "rating": 4.8,
      "type": "Apartment",
      "lat": -0.336581,
      "lng": 32.572250,
    },
    {
      "title": "Suburban Villa",
      "location": "Kitintale",
      "price": 350000,
      "rating": 4.6,
      "type": "House",
      "lat": -0.326581,
      "lng": 32.562250,
    },
    {
      "title": "Lake View Apartments",
      "location": "Bweyogerere",
      "price": 320000,
      "rating": 4.7,
      "type": "Apartment",
      "lat": -0.346581,
      "lng": 32.582250,
    },
  ];

  @override
  void initState() {
    super.initState();
    try {
      _loadMarkers();
    } catch (e) {
      print("Error initializing markers: $e");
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
          switch(property['type']) {
            case 'Apartment':
              markerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
              break;
            case 'House':
              markerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
              break;
            case 'Condo':
              markerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
              break;
            case 'Flat':
              markerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
              break;
            default:
              markerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet);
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

  void _onMapCreated(GoogleMapController controller) {
    try {
      _mapController = controller;
      
      // Move camera to focus on properties
      if (_properties.isNotEmpty) {
        _mapController.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(-0.336581, 32.572250), // Kampala coordinates
              zoom: 12.0,
            ),
          ),
        );
      }
    } catch (e) {
      print("Error creating map: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Apartment Locations',style:TextStyle(color:Colors.white)),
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
                Icon(Icons.location_on, color: Color.fromARGB(255, 169, 97, 14)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Find your property in Kampala',
                    style: TextStyle(fontSize: 16,color:Colors.black),
                  ),
                ),
              ],
            ),
          ),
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
        child: Icon(Icons.refresh,color:Colors.white),
        backgroundColor: Color.fromARGB(255, 169, 97, 14),
      ),
    );
  }
}
