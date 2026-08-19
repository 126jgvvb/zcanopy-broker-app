import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:location/location.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:zcanopy/pages/homeScreen.dart';
import 'package:zcanopy/pages/itemDetailsShimmer.dart';
import 'package:zcanopy/pages/login.dart';
import 'package:zcanopy/pages/network.dart';
import 'package:zcanopy/pages/property_viewer.dart';
import 'package:zcanopy/pages/videoWidget.dart';
import 'package:zcanopy/services/api_service.dart';

const _primary = Color(0xFFA9610E);

class PropertyDetailsPage extends StatefulWidget {
  final String itemID;

  const PropertyDetailsPage({super.key, required this.itemID});

  @override
  State<PropertyDetailsPage> createState() => _PropertyDetailsPageState();
}

class _PropertyDetailsPageState extends State<PropertyDetailsPage> {
  final database = Hive.box('myStore');
  final _apiService = ApiService();
  final PageController _pageController = PageController();
  late GoogleMapController _mapController;
  final Location _location = Location();
  LatLng? _currentLocation;
  final LatLng _destination = const LatLng(40.7128, -74.0060);
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  StreamSubscription<LocationData>? _locationSubscription;

  bool isLoading = false;
  String propertyTitle = "MDelos apartments";
  String amount = '1,200,000';
  String videoURL =
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';
  String description = '';
  String brokerName = '';
  String brokerPhone = '';
  String lastUpdated = '';
  String _tierName = 'Prop';
  Map<String, dynamic> _tierLimits = {};

  List<String> _images = [];
  List<String> _videos = [];
  List<Map<String, dynamic>> _features = [];
  bool isFetchingItemData = false;
  String itemID1 = '';
  bool _autoPlayVideos = true;
  bool _isUploadingImage = false;
  bool _isUploadingVideo = false;

  int get _maxPhotos => (_tierLimits['maxPhotosPerProperty'] ?? 0) is int ? (_tierLimits['maxPhotosPerProperty'] ?? 0) as int : int.tryParse((_tierLimits['maxPhotosPerProperty'] ?? 0).toString()) ?? 0;
  int get _maxVideos => (_tierLimits['maxVideosPerProperty'] ?? 0) is int ? (_tierLimits['maxVideosPerProperty'] ?? 0) as int : int.tryParse((_tierLimits['maxVideosPerProperty'] ?? 0).toString()) ?? 0;
  bool get _photoLimitReached => _maxPhotos > 0 && _images.length >= _maxPhotos;
  bool get _videoLimitReached => _maxVideos > 0 && _videos.length >= _maxVideos;

  bool get _hasPhotoLimit => _maxPhotos > 0;
  bool get _hasVideoLimit => _maxVideos > 0;

  @override
  void dispose() {
    _pageController.dispose();
    _locationSubscription?.cancel();
    _locationSubscription = null;
    super.dispose();
  }

  void _safeSetState(VoidCallback fn) {
    if (mounted) {
      try {
        setState(fn);
      } catch (e) {
        debugPrint('Safe setState error: $e');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    itemID1 = widget.itemID.isNotEmpty ? widget.itemID : '1234';
    _autoPlayVideos = database.get('autoPlayVideos', defaultValue: true);
    _populateMockData();
    getItemInfo();
    _getLocationUpdates();
    _loadTierLimits();
  }

  postData(path, payload) async {
    try {
      final data = await NetworkService.post(
        'http://127.0.0.1:4000/listings$path',
        payload,
      );
      return data;
    } catch (e) {
      print(e);
    }
  }

  Future<void> forceLogout(BuildContext context) async {
    await database.clear();
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Future<void> getItemInfo() async {
    if (!mounted) return;
    if (_images.isEmpty && _videos.isEmpty) {
      _safeSetState(() => isLoading = true);
    }
    try {
      final data = await fetchData(database.get('userID'), widget.itemID);
      if (data != null) {
        final item = (data is Map && data['properties'] is List)
            ? (data['properties'] as List).firstOrNull
            : (data is Map ? data : null);
        if (item != null) {
          if (!mounted) return;
          _safeSetState(() {
            _images = List<String>.from(
              item['imageUrl'] ?? item['images'] ?? [],
            );
            _videos = List<String>.from(
              item['videoUrl'] ?? item['videos'] ?? [],
            );
            description = item['description'] ?? '';
            amount = (item['amount'] ?? item['price'] ?? amount).toString();
            brokerName = item['brokerName'] ?? item['brokersUniqueCode'] ?? '';
            brokerPhone = item['brokerPhone'] ?? '';
            lastUpdated = item['updatedAt'] ?? item['createdAt'] ?? '';
            propertyTitle =
                item['propertyTitle'] ?? item['title'] ?? propertyTitle;
            _features = List<Map<String, dynamic>>.from(item['features'] ?? []);
            isLoading = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('Load item info error: $e');
    }
    if (mounted) _safeSetState(() => isLoading = false);
    _populateMockData();
  }

  void _populateMockData() {
    if (_images.isEmpty && _videos.isEmpty && mounted) {
      _safeSetState(() {
        _images = List.generate(
          6,
          (i) => 'assets/newHomes/kampala${i + 1}.jpg',
        );
        _videos = ['assets/video.mp4'];
        brokerPhone = '+256 700 000000';
      });
    }
  }

  Future<void> _loadTierLimits() async {
    final brokerCode = database.get('brokerCode')?.toString() ?? '';
    if (brokerCode.isEmpty) return;

    String? tierKey = database.get('subscriptionTier')?.toString();
    try {
      final dashboard = await _apiService.getBrokerDashboard(brokerId: brokerCode);
      tierKey ??= dashboard['broker']?['subscriptionTier']?.toString() ??
          dashboard['subscriptionTier']?.toString();
      if (tierKey != null) database.put('subscriptionTier', tierKey);
    } catch (e) {
      debugPrint('Load tier from dashboard failed: $e');
    }

    try {
      final packages = await _apiService.getSubscriptionPackages();
      final tiers = (packages['tiers'] as List?) ?? [];
      final match = tiers.firstWhere(
        (t) => t['tier']?.toString() == (tierKey ?? 'prop'),
        orElse: () => tiers.first,
      );
      if (mounted) {
        _safeSetState(() {
          _tierName = match['name']?.toString() ?? 'Prop';
          _tierLimits = Map<String, dynamic>.from(match['limits'] ?? _tierLimits);
        });
      }
    } catch (e) {
      debugPrint('Load subscription packages failed: $e');
    }
  }

  Future<Map<String, dynamic>?> fetchData(userID, itemID) async {
    try {
      final data = await NetworkService.get(
        'http://127.0.0.1:4000/listings/get-user-properties?userID=$userID&itemID=$itemID',
      ).timeout(const Duration(seconds: 5));
      return data;
    } catch (e) {
      debugPrint('Fetch data error: $e');
      return null;
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    try {
      _mapController = controller;
    } catch (e) {
      print("Error creating map: $e");
    }
  }

  Future<void> _getLocationUpdates() async {
    try {
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) return;
      }
      PermissionStatus permission = await _location.hasPermission();
      if (permission == PermissionStatus.denied) {
        permission = await _location.requestPermission();
        if (permission != PermissionStatus.granted) return;
      }
      final locData = await _location.getLocation();
      if (locData.latitude != null && locData.longitude != null) {
        _currentLocation = LatLng(locData.latitude!, locData.longitude!);
      }
      _locationSubscription = _location.onLocationChanged.listen((newLoc) {
        if (newLoc.latitude != null && newLoc.longitude != null) {
          if (!mounted) return;
          _safeSetState(() {
            _currentLocation = LatLng(newLoc.latitude!, newLoc.longitude!);
            _markers = {
              Marker(
                markerId: const MarkerId("currentLocation"),
                position: _currentLocation!,
                infoWindow: const InfoWindow(title: "You are here"),
              ),
              Marker(
                markerId: const MarkerId("destination"),
                position: _destination,
                infoWindow: const InfoWindow(title: "Destination"),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueBlue,
                ),
              ),
            };
          });
          _getDirections();
        }
      });
    } catch (e) {
      print("Error getting location updates: $e");
    }
  }

  Future<void> _getDirections() async {
    try {
      if (_currentLocation == null) return;
      const apiKey = "AIzaSyAxwzGVIr7p9hzK4PZhJWoRKq4ggqEhZgY";
      if (apiKey.isEmpty) return;
      final url =
          "https://maps.googleapis.com/maps/api/directions/json?origin=${_currentLocation!.latitude},${_currentLocation!.longitude}&destination=${_destination.latitude},${_destination.longitude}&key=$apiKey";
      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);
      if (data["routes"].isNotEmpty) {
        final points = data["routes"][0]["overview_polyline"]["points"];
        final polylinePoints = _decodePolyline(points);
        if (!mounted) return;
        _safeSetState(() {
          _polylines = {
            Polyline(
              polylineId: const PolylineId("route"),
              points: polylinePoints,
              color: _primary,
              width: 5,
            ),
          };
        });
      }
    } catch (e) {
      print("Error getting directions: $e");
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    try {
      final points = <LatLng>[];
      int index = 0, len = encoded.length;
      int lat = 0, lng = 0;
      while (index < len) {
        int b, shift = 0, result = 0;
        do {
          b = encoded.codeUnitAt(index++) - 63;
          result |= (b & 0x1f) << shift;
          shift += 5;
        } while (b >= 0x20);
        int dLat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
        lat += dLat;
        shift = 0;
        result = 0;
        do {
          b = encoded.codeUnitAt(index++) - 63;
          result |= (b & 0x1f) << shift;
          shift += 5;
        } while (b >= 0x20);
        int dLng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
        lng += dLng;
        points.add(LatLng(lat / 1E5, lng / 1E5));
      }
      return points;
    } catch (e) {
      print("Error decoding polyline: $e");
      return [];
    }
  }

  void _shareProperty() {
    final propertyInfo =
        "Check out this property: $propertyTitle\nPrice: UGX $amount / mo";
    Share.share(propertyInfo);
  }

  void _openGoogleMaps() async {
    if (_currentLocation == null) return;
    final lat = _currentLocation!.latitude;
    final lng = _currentLocation!.longitude;
    final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  String _currentLocationString() {
    if (_currentLocation == null) {
      return propertyTitle.isEmpty ? "Property location" : propertyTitle;
    }
    return "${propertyTitle.isEmpty ? 'Property' : propertyTitle} • ${_currentLocation!.latitude.toStringAsFixed(4)}, ${_currentLocation!.longitude.toStringAsFixed(4)}";
  }

  Future<void> _openEditDescriptionDialog() async {
    final descCtrl = TextEditingController(text: description);
    bool saving = false;
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            return AlertDialog(
              title: const Text("Edit Description"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: descCtrl,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: "Description",
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setDialog(() => saving = true);
                          if (!mounted) return;
                          _safeSetState(() => description = descCtrl.text);
                          try {
                            await _updatePropertyField(
                              'description',
                              descCtrl.text,
                            );
                          } catch (e) {
                            debugPrint('Update description error: $e');
                          } finally {
                            if (mounted) Navigator.pop(context);
                          }
                        },
                  style: ElevatedButton.styleFrom(backgroundColor: _primary),
                  child: saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Save",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openEditAmountDialog() async {
    final amountCtrl = TextEditingController(text: amount);
    bool saving = false;
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            return AlertDialog(
              title: const Text("Edit Amount"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Amount (UGX)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setDialog(() => saving = true);
                          if (!mounted) return;
                          final newAmount = amountCtrl.text.trim();
                          _safeSetState(() => amount = newAmount);
                          try {
                            await _updatePropertyField(
                              'amount',
                              double.tryParse(newAmount) ?? 0,
                            );
                          } catch (e) {
                            debugPrint('Update amount error: $e');
                          } finally {
                            if (mounted) Navigator.pop(context);
                          }
                        },
                  style: ElevatedButton.styleFrom(backgroundColor: _primary),
                  child: saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Save",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openEditPhoneNumberDialog() async {
    final phoneCtrl = TextEditingController(text: brokerPhone);
    bool saving = false;
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            return AlertDialog(
              title: const Text("Edit Phone Number"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: "Broker Phone Number",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setDialog(() => saving = true);
                          if (!mounted) return;
                          final newPhone = phoneCtrl.text.trim();
                          _safeSetState(() => brokerPhone = newPhone);
                          try {
                            await _updatePropertyField(
                              'brokerPhone',
                              newPhone,
                            );
                          } catch (e) {
                            debugPrint('Update phone error: $e');
                          } finally {
                            if (mounted) Navigator.pop(context);
                          }
                        },
                  style: ElevatedButton.styleFrom(backgroundColor: _primary),
                  child: saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Save",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openEditFeaturesDialog() async {
    final features = List<Map<String, dynamic>>.from(_features);
    bool saving = false;
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            return AlertDialog(
              title: const Text("Edit Features"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: features
                      .map(
                        (f) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: TextField(
                            controller: TextEditingController(
                              text: f['label'] ?? '',
                            ),
                            decoration: InputDecoration(
                              labelText: f['icon'] ?? 'Feature',
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (val) => f['label'] = val,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setDialog(() => saving = true);
                          if (!mounted) return;
                          _safeSetState(() => _features = features);
                          try {
                            await _updatePropertyField('features', features);
                          } catch (e) {
                            debugPrint('Update features error: $e');
                          } finally {
                            if (mounted) Navigator.pop(context);
                          }
                        },
                  style: ElevatedButton.styleFrom(backgroundColor: _primary),
                  child: saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Save",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _updatePropertyField(String field, dynamic value) async {
    try {
      await _apiService.updateProperty(
        propertyId: widget.itemID,
        updates: {field: value},
      );
    } catch (e) {
      debugPrint('Property update error: $e');
    }
  }

  Future<List<String>?> _pickImages() async {
    if (_isUploadingImage) return null;
    if (_photoLimitReached) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Photo limit reached for $_tierName tier ($_maxPhotos max)',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return null;
    }
    _isUploadingImage = true;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickMultiImage();
      if (picked.isEmpty) return <String>[];
      final remaining = _maxPhotos - _images.length;
      final selected = picked.take(remaining).toList();
      if (selected.length < picked.length && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Only $remaining photo(s) remaining in $_tierName tier',
            ),
            backgroundColor: const Color(0xFFA9610E),
          ),
        );
      }
      final uploaded = <String>[];
      for (final x in selected) {
        final tempUrl = x.path;
        uploaded.add(tempUrl);
      }
      return uploaded;
    } catch (e) {
      debugPrint('Image pick error: $e');
      return null;
    } finally {
      _isUploadingImage = false;
    }
  }

  Future<String?> _pickVideo() async {
    if (_isUploadingVideo) return null;
    if (_videoLimitReached) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Video limit reached for $_tierName tier ($_maxVideos max)',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return null;
    }
    _isUploadingVideo = true;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickVideo(source: ImageSource.gallery);
      if (picked == null) return null;
      return picked.path;
    } catch (e) {
      debugPrint('Video pick error: $e');
      return null;
    } finally {
      _isUploadingVideo = false;
    }
  }

  Future<void> _pickAndReplaceImage(int index) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickMultiImage();
      if (picked.isEmpty) return;
      final urls = picked.map((x) => x.path).toList();
      if (!mounted) return;
      _safeSetState(() => _images[index] = urls.first);
      await _updatePropertyField('images', _images);
    } catch (e) {
      debugPrint('Replace image error: $e');
    }
  }

  Future<void> _pickAndReplaceVideo(int index) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickVideo(source: ImageSource.gallery);
      if (picked == null) return;
      if (!mounted) return;
      _safeSetState(() => _videos[index] = picked.path);
      await _updatePropertyField('videos', _videos);
    } catch (e) {
      debugPrint('Replace video error: $e');
    }
  }

  void _removeImage(int index) {
    if (!mounted) return;
    _safeSetState(() => _images.removeAt(index));
    _updatePropertyField('images', _images);
  }

  void _removeVideo(int index) {
    if (!mounted) return;
    _safeSetState(() => _videos.removeAt(index));
    _updatePropertyField('videos', _videos);
  }

  Widget _buildImage(
    String src, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    final placeholder = Container(
      width: width,
      height: height,
      color: Colors.grey.shade300,
      child: const Icon(Icons.image, color: Colors.grey),
    );
    if (src.startsWith('http')) {
      return Image.network(
        src,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            width: width,
            height: height,
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (_, __, ___) => placeholder,
      );
    }
    if (src.startsWith('file://')) {
      final file = File(src.replaceFirst('file://', ''));
      if (file.existsSync()) {
        return Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => placeholder,
        );
      }
      return placeholder;
    }
    final file = File(src);
    if (file.existsSync()) {
      return Image.file(
        file,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }
    if (src.startsWith('assets/')) {
      return Image.asset(
        src,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }
    return placeholder;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: PropertyDetailsShimmer());
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF9F6F0),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            stretch: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _OverlayButton(
                icon: Icons.arrow_back_ios_new_rounded,
                iconColor: Colors.black87,
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const BottomNavBar()),
                  );
                },
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _OverlayButton(
                  icon: Icons.share_outlined,
                  onTap: _shareProperty,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: _images.length,
                    itemBuilder: (context, index) {
                      return _buildImage(_images[index], fit: BoxFit.cover);
                    },
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black87,
                          Colors.transparent,
                          Colors.black87,
                        ],
                        stops: [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 24,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SmoothPageIndicator(
                        controller: _pageController,
                        count: _images.length,
                        effect: const ExpandingDotsEffect(
                          activeDotColor: Colors.white,
                          dotColor: Color(0x88FFFFFF),
                          dotHeight: 6,
                          dotWidth: 6,
                          expansionFactor: 3,
                          spacing: 6,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          propertyTitle.isEmpty
                              ? "Property Details"
                              : propertyTitle,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 14,
                              color: Colors.grey.shade700,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _currentLocationString(),
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontSize: 13,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Updated: ${lastUpdated.isNotEmpty ? lastUpdated : 'Just now'}",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _SectionCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _primary.withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          child: const CircleAvatar(
                            radius: 28,
                            child: Icon(
                              Icons.person,
                              size: 32,
                              color: _primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Contact Broker:",
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                brokerName.isNotEmpty ? brokerName : "Broker",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                brokerPhone.isNotEmpty
                                    ? brokerPhone
                                    : "Tap edit to add phone number",
                                style: TextStyle(
                                  color: brokerPhone.isNotEmpty
                                      ? Colors.grey.shade800
                                      : Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _openEditPhoneNumberDialog,
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: _primary,
                              ),
                              tooltip: 'Edit phone number',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _SectionCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.description_outlined,
                              size: 20,
                              color: _primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                description.isNotEmpty
                                    ? description
                                    : "No description available",
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontSize: 14,
                                  height: 1.6,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _openEditDescriptionDialog,
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: _primary,
                              ),
                              tooltip: 'Edit description',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionTitle(
                        icon: Icons.photo_library_outlined,
                        title: "Gallery",
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _tierName.isEmpty
                            ? 'Loading tier limits...'
                            : _hasPhotoLimit
                                ? '$_tierName tier photos: $_images.length/$_maxPhotos'
                                : '$_tierName tier photos: $_images.length (unlimited)',
                        style: TextStyle(
                          fontSize: 12,
                          color: _photoLimitReached
                              ? Colors.red
                              : Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_images.isEmpty)
                        SizedBox(
                          height: 96,
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.image_outlined,
                                      color: Colors.grey,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.image_outlined,
                                      color: Colors.grey,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_images.isNotEmpty)
                        SizedBox(
                          height: 96,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _images.length,
                            itemBuilder: (context, index) {
                              final isAssetImage = _images[index].startsWith(
                                'assets/',
                              );
                              return GestureDetector(
                                onTap: () {
                                  if (_images.isNotEmpty) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PropertyMediaViewer(
                                          mediaUrls: List<String>.from(_images),
                                          initialIndex: index,
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: Stack(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(right: 10),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: _buildImage(
                                          _images[index],
                                          width: 120,
                                          height: 96,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 4,
                                      left: 4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.6),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          "Photo ${index + 1}/${_images.length}",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (!isAssetImage)
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(
                                                Icons.edit,
                                                color: Colors.blue,
                                                size: 16,
                                              ),
                                              onPressed: () =>
                                                  _pickAndReplaceImage(index),
                                              padding: EdgeInsets.zero,
                                              constraints:
                                                  const BoxConstraints(),
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.remove_circle,
                                                color: Colors.red,
                                                size: 16,
                                              ),
                                              onPressed: () =>
                                                  _removeImage(index),
                                              padding: EdgeInsets.zero,
                                              constraints:
                                                  const BoxConstraints(),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                          onPressed: _isUploadingImage
                              ? null
                              : () async {
                                  if (!mounted) return;
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) => const Center(
                                      child: CircularProgressIndicator(
                                          color: Color(0xFFA9610E)),
                                    ),
                                  );
                                  final newImages = await _pickImages();
                                  if (!mounted) return;
                                  Navigator.pop(context);
                                  if (newImages != null &&
                                      newImages.isNotEmpty &&
                                      mounted) {
                                    _safeSetState(
                                        () => _images.addAll(newImages));
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            '${newImages.length} image(s) added'),
                                        backgroundColor:
                                            const Color(0xFFA9610E),
                                      ),
                                    );
                                  }
                                },
                          icon: _isUploadingImage
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFFA9610E),
                                  ),
                                )
                              : Icon(
                                  Icons.camera_alt_outlined,
                                  size: 18,
                                  color: _primary,
                                ),
                          label: Text(_isUploadingImage
                              ? 'Adding...'
                              : 'Add Images (or floor plans)'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _primary,
                          side: BorderSide(color: _primary.withOpacity(0.3)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle(
                    icon: Icons.videocam_outlined,
                    title: "Property Tour",
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _tierName.isEmpty
                        ? 'Loading tier limits...'
                        : _hasVideoLimit
                            ? '$_tierName tier videos: ${_videos.length}/$_maxVideos'
                            : '$_tierName tier videos: ${_videos.length} (unlimited)',
                    style: TextStyle(
                      fontSize: 12,
                      color: _videoLimitReached
                          ? Colors.red
                          : Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_videos.isEmpty)
                    Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.video_library_outlined,
                          color: Colors.grey,
                          size: 40,
                        ),
                      ),
                    ),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _videos.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final isAssetVideo = _videos[index].startsWith('assets/');
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              Container(
                                height: 200,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: Colors.black,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: VideoPlayerX(
                                    videoUrl: _videos[index],
                                    height: 200,
                                    autoPlay: _autoPlayVideos,
                                  ),
                                ),
                              ),
                              if (!isAssetVideo)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    onPressed: () =>
                                        _pickAndReplaceVideo(index),
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.black.withOpacity(
                                        0.4,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Take a virtual tour of the full space and neighborhood.",
                            style: TextStyle(
                              color: Colors.grey.shade800,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () {
                              // TODO: Open in-person tour request
                            },
                            child: Text(
                              "Request an in-person tour",
                              style: TextStyle(
                                color: _primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _isUploadingVideo
                        ? null
                        : () async {
                            if (!mounted) return;
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => const Center(
                                child: CircularProgressIndicator(
                                    color: Color(0xFFA9610E)),
                              ),
                            );
                            final newVideo = await _pickVideo();
                            if (!mounted) return;
                            Navigator.pop(context);
                            if (newVideo != null && mounted) {
                              _safeSetState(() => _videos.add(newVideo));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Video added'),
                                  backgroundColor: Color(0xFFA9610E),
                                ),
                              );
                            }
                          },
                    icon: _isUploadingVideo
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFA9610E),
                            ),
                          )
                        : Icon(
                            Icons.video_call_outlined,
                            size: 18,
                            color: _primary,
                          ),
                    label: Text(_isUploadingVideo ? 'Adding...' : 'Add Video'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _primary,
                      side: BorderSide(color: _primary.withOpacity(0.3)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _SectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const _SectionTitle(
                            icon: Icons.location_on_outlined,
                            title: "Location",
                          ),
                          TextButton.icon(
                            onPressed: _openGoogleMaps,
                            icon: const Icon(Icons.map_outlined, size: 18),
                            label: const Text("Open in Maps"),
                          ),
                        ],
                      ),
                    ),
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(16),
                      ),
                      child: SizedBox(
                        height: 200,
                        child: GoogleMap(
                          onMapCreated: _onMapCreated,
                          initialCameraPosition: CameraPosition(
                            target:
                                _currentLocation ??
                                const LatLng(40.7128, -74.0060),
                            zoom: 14,
                          ),
                          myLocationEnabled: true,
                          markers: _markers,
                          polylines: _polylines,
                          zoomControlsEnabled: false,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: _openEditAmountDialog,
                          icon: const Icon(
                            Icons.edit,
                            size: 18,
                            color: _primary,
                          ),
                          tooltip: 'Edit amount',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "UGX $amount",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Monthly rent for this property",
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  const _OverlayButton({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.95),
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 20, color: iconColor ?? _primary),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _SectionCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: _primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
