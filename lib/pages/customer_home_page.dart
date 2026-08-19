import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:zcanopy/services/api_service.dart';
import 'package:zcanopy/pages/network.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:location/location.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:zcanopy/pages/paywall_page.dart';
import 'package:zcanopy/pages/brokerCollection.dart';

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();
  final database = Hive.box('myStore');
  final _apiService = ApiService();
  late Location _location;

  List<Map<String, dynamic>> properties = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  int currentPage = 1;
  final int itemsPerPage = 10;
  String? sessionToken;
  LatLng? _currentLocation;

  final Map<int, VideoPlayerController> _videoControllers = {};
  final Map<int, bool> _isVideoPlaying = {};

  @override
  void initState() {
    super.initState();
    _location = Location();
    sessionToken = database.get('sessionID');
    _initializeLocation();
    _pageController.addListener(_onPageChanged);
  }

  Future<void> _initializeLocation() async {
    try {
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) return;
      }

      PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) return;
      }

      LocationData currentLocation = await _location.getLocation();
      setState(() {
        _currentLocation = LatLng(
          currentLocation.latitude ?? 0.0,
          currentLocation.longitude ?? 0.0,
        );
      });

      _loadProperties();
    } catch (e) {
      print('Location error: $e');
      _loadProperties();
    }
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
      final response = await _apiService.getCustomerProperties(
        sessionToken: sessionToken ?? '',
        latitude: _currentLocation?.latitude,
        longitude: _currentLocation?.longitude,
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
      print('Load properties error: $e');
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

  static const List<Map<String, dynamic>> _mockProperties = [
    {
      'id': 'p1',
      'title': 'Bungalow in Ntinda',
      'description': 'Spacious bungalow with secure compound.',
      'price': 250000000,
      'imageUrl': ['https://picsum.photos/400/250?101'],
      'videoUrl': [],
      'brokersUniqueCode': 'BRK-MUTAASA',
      'totalBrokerProperties': 4,
      'createdAt': '2024-05-12',
      'distanceKm': 1.2,
      'bookingState': {'isBooked': false, 'bookingCount': 0},
    },
    {
      'id': 'p2',
      'title': 'Modern Apartment in Kisaasi',
      'description': '2 bedrooms, balcony with city view.',
      'price': 750000,
      'imageUrl': ['https://picsum.photos/400/250?201'],
      'videoUrl': [],
      'brokersUniqueCode': 'BRK-KISAA',
      'totalBrokerProperties': 2,
      'createdAt': '2024-06-01',
      'distanceKm': 3.5,
      'bookingState': {'isBooked': false, 'bookingCount': 0},
    },
  ];

  void _onPageChanged() {
    final page = _pageController.page?.round() ?? 0;
    if (page >= properties.length - 2 && !isLoadingMore) {
      currentPage++;
      _loadProperties(loadMore: true);
    }

    _playCurrentVideo(page);
  }

  void _playCurrentVideo(int index) {
    for (int i = 0; i < properties.length; i++) {
      if (_videoControllers[i] != null) {
        if (i == index) {
          _videoControllers[i]!.play();
          _isVideoPlaying[i] = true;
        } else {
          _videoControllers[i]!.pause();
          _isVideoPlaying[i] = false;
        }
      }
    }
  }

  void _onPropertyTap(int index) {
    final property = properties[index];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaywallPage(
          property: property,
          sessionToken: sessionToken ?? '',
        ),
      ),
    );
  }

  Widget _buildPropertyCard(int index) {
    final property = properties[index];
    final videoUrl = property['videoUrl']?.isNotEmpty == true
        ? property['videoUrl'][0]
        : null;
    final images = property['imageUrl'] as List<dynamic>? ?? [];
    final brokerCode = property['brokersUniqueCode'] ?? '';
    final totalBrokerProperties = property['totalBrokerProperties'] ?? 0;
    final title = property['title'] ?? '';
    final description = property['description'] ?? '';
    final createdAt = property['createdAt'] ?? '';
    final distance = property['distanceKm'];

    return Stack(
      children: [
        if (videoUrl != null)
          Positioned.fill(
            child: VideoPlayerWidget(
              videoUrl: videoUrl,
              onVisibilityChanged: (isVisible) {
                if (isVisible) {
                  _videoControllers[index]?.play();
                } else {
                  _videoControllers[index]?.pause();
                }
              },
            ),
          )
        else if (images.isNotEmpty)
          Positioned.fill(
            child: Image.network(
              images.first,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
            ),
          )
        else
          Positioned.fill(
            child: Container(color: Colors.grey.shade900),
          ),

        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.transparent,
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
          ),
        ),

        Positioned(
          top: 40,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${distance != null ? '${distance.toStringAsFixed(1)} km' : 'Nearby'}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$totalBrokerProperties properties',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ),

        Positioned(
          bottom: 100,
          left: 16,
          right: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                _formatDate(createdAt),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        Positioned(
          bottom: 30,
          left: 16,
          child: GestureDetector(
            onTap: () => _onPropertyTap(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 169, 97, 14),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Text(
                'View Details',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),

        Positioned(
          bottom: 30,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              brokerCode,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    _scrollController.dispose();
    for (final controller in _videoControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color.fromARGB(255, 169, 97, 14)))
          : properties.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.home_outlined, size: 64, color: Colors.grey.shade600),
                      const SizedBox(height: 16),
                      Text('No properties found nearby', style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                )
              : PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: properties.length,
                  itemBuilder: (context, index) {
                    return _buildPropertyCard(index);
                  },
                ),
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final Function(bool) onVisibilityChanged;

  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    required this.onVisibilityChanged,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        setState(() {
          isInitialized = true;
        });
        _controller.setLooping(true);
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        isInitialized
            ? FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              )
            : const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
