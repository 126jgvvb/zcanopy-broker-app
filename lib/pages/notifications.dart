import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:zcanopy/pages/loadIndicator.dart';
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zcanopy/pages/session.dart';
import 'package:zcanopy/pages/login.dart';
import 'package:zcanopy/utils/colors.dart';
import 'package:zcanopy/pages/bookings.dart';
import 'package:zcanopy/pages/payments.dart';
import 'package:zcanopy/pages/properties.dart';
import 'package:zcanopy/utils/theme_extensions.dart';

/// Notification categories the page is able to receive and render.
enum NotificationCategory {
  booking, // booking requests from customers
  payment, // payment messages / receipts / reminders
  propertyRemoved, // admin property removal notices
  propertyUpload, // admin property upload / review messages
  system, // system / admin announcements
}

class NotificationsPage extends StatefulWidget {
  @override
  _NotificationsPageState createState() => _NotificationsPageState();

  // Static method to count unread notifications
  static int countUnreadNotifications(
      List<Map<String, dynamic>> notifications) {
    return notifications.where((notification) => !(notification['read'] ?? false)).length;
  }
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool isGettingNotifs = false;
  bool isLoading = true;
  bool isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();
  final int notesPerPage = 10;
  List<Map<String, dynamic>> _notifications = [];
  List<Map<String, dynamic>> displayedNotifs = [];
  final database = Hive.box('myStore');
  final box = Hive.box('notifications');
  var userID;

  // Filter chips shown at the top of the page
  final List<String> _filters = [
    'all',
    'booking',
    'payment',
    'propertyRemoved',
    'propertyUpload',
    'propertyUpdated',
    'system',
    'fcm',
  ];
  String _activeFilter = 'all';

  @override
  void initState() {
    super.initState();
    userID = database.get('userID');
    loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !isLoadingMore &&
        displayedNotifs.length < _visibleNotifications().length) {
      loadMoreData();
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
      return;
    }

    // Load cached notifications immediately while fetching fresh ones.
    final cached = box.get('items');
    if (cached != null && cached is List) {
      setState(() {
        _notifications = List<Map<String, dynamic>>.from(cached);
        displayedNotifs = _visibleNotifications().take(notesPerPage).toList();
      });
    }

    await _getNotif(refresh: true);
  }

  Future<void> loadMoreData() async {
    if (isLoadingMore) return;
    setState(() => isLoadingMore = true);

    await Future.delayed(const Duration(milliseconds: 600));
    setState(() {
      final visible = _visibleNotifications();
      final start = displayedNotifs.length;
      final end = (start + notesPerPage).clamp(0, visible.length);
      displayedNotifs.addAll(visible.sublist(start, end));
      isLoadingMore = false;
    });
  }

  List<Map<String, dynamic>> _visibleNotifications() {
    if (_activeFilter == 'all') return _notifications;
    return _notifications
        .where((n) => (n['type'] ?? '') == _activeFilter)
        .toList();
  }

  void _applyFilter(String filter) {
    setState(() {
      _activeFilter = filter;
      displayedNotifs = _visibleNotifications().take(notesPerPage).toList();
    });
  }

  Future<void> _getNotif({bool refresh = false}) async {
    if (isGettingNotifs) return;
    setState(() => isGettingNotifs = true);

    try {
      final brokerCode = database.get('brokerCode');
      String url = "http://127.0.0.1:4000/gate-way/get-notifications?id=$userID&notesPerPage=50";
      if (brokerCode != null && brokerCode.toString().isNotEmpty) {
        url += "&brokerCode=$brokerCode";
      }
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        List<Map<String, dynamic>> fetched = [];

        if (decoded is List) {
          fetched = List<Map<String, dynamic>>.from(decoded);
        } else if (decoded is Map && decoded['notifications'] is List) {
          fetched = List<Map<String, dynamic>>.from(decoded['notifications']);
        }

        if (fetched.isNotEmpty) {
          // Merge fetched notifications with any locally persisted state
          // (read flags, offline-added items) keyed by id.
          final localById = {
            for (var n in _notifications)
              if (n['id'] != null) n['id']: n
          };
          fetched = fetched.map((n) {
            final id = n['id'];
            if (id != null && localById.containsKey(id)) {
              return {...n, 'read': localById[id]?['read'] ?? n['read']};
            }
            return n;
          }).toList();

          await box.put('items', fetched);
          setState(() {
            _notifications = fetched;
            displayedNotifs = _visibleNotifications().take(notesPerPage).toList();
          });
        }
      } else {
        debugPrint("Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Network error: $e");
      // Fall back to sample data so the page still has content offline.
      if (_notifications.isEmpty) {
        _seedSampleNotifications();
      }
    } finally {
      setState(() => isGettingNotifs = false);
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _seedSampleNotifications() {
    _notifications = [
      {
        "id": "sample_booking_1",
        "type": "booking",
        "title": "New Booking Request",
        "message":
            "Brian wants to book Sunset Apartments on 21 Jul 2026. Tap to review the request.",
        "time": "Just now",
        "read": false,
      },
      {
        "id": "sample_payment_1",
        "type": "payment",
        "title": "Payment Received",
        "message":
            "You received UGX 290,000 for Garden Villa booking. Transaction #TXN-8841.",
        "time": "2 hours ago",
        "read": false,
      },
      {
        "id": "sample_upload_1",
        "type": "propertyUpload",
        "title": "Property Under Review",
        "message":
            "Your listing 'Luxury Villa Kitintale' has been received and is under admin review.",
        "time": "5 hours ago",
        "read": true,
      },
      {
        "id": "sample_removed_1",
        "type": "propertyRemoved",
        "title": "Property Removed",
        "message":
            "Your listing 'Banda Studio' was removed by admin for missing verification documents.",
        "time": "1 day ago",
        "read": true,
      },
      {
        "id": "sample_system_1",
        "type": "system",
        "title": "System Maintenance",
        "message":
            "Scheduled maintenance on 18 Jul 2026, 01:00–02:00 EAT. Some features may be unavailable.",
        "time": "2 days ago",
        "read": true,
      },
    ];
    displayedNotifs = _visibleNotifications().take(notesPerPage).toList();
  }

  Future<void> _persistNotifications() async {
    await box.put('items', _notifications);
  }

  Future<void> _markAsReadOnServer(String? id) async {
    if (id == null || id.toString().startsWith('sample_')) return;
    try {
      final brokerCode = database.get('brokerCode');
      final body = {'notificationId': id};
      if (brokerCode != null && brokerCode.toString().isNotEmpty) {
        body['brokerCode'] = brokerCode.toString();
      }
      await http.post(
        Uri.parse("http://127.0.0.1:4000/notifications/mark_as_read"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
    } catch (e) {
      debugPrint("Mark as read error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Notifications",
          style: TextStyle(
            color: context.isDarkMode ? Colors.white : Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: context.isDarkMode ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.mark_chat_read,
              color: context.isDarkMode ? Colors.white : Colors.black,
            ),
            onPressed: _markAllAsRead,
          ),
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: context.isDarkMode ? Colors.white : Colors.black,
            ),
            onPressed: () => _getNotif(refresh: true),
          ),
        ],
      ),
      body: Container(
        decoration: context.isDarkMode
            ? BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor)
            : const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/background.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
        child: Container(
          color: context.isDarkMode
              ? Colors.transparent
              : Colors.white.withOpacity(0.85),
          child: isLoading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                      child: ZLoadingIndicator(
                    size: 25,
                    strokeWidth: 2,
                    color: AppColors.primaryBrown,
                  )),
                )
              : Column(
                  children: [
                    _buildFilterChips(),
                    Expanded(
                      child: _notifications.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount:
                                  displayedNotifs.length + (isLoadingMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index < displayedNotifs.length) {
                                  return _buildNotificationItem(
                                      displayedNotifs[index], index);
                                } else {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 20),
                                    child: Center(
                                        child: ZLoadingIndicator(
                                      size: 22,
                                      strokeWidth: 2,
                                      color: AppColors.primaryBrown,
                                    )),
                                  );
                                }
                              },
                            ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _filters.map((filter) {
            final isActive = _activeFilter == filter;
            String label;
            switch (filter) {
              case 'propertyUpdated':
                label = 'Updated';
                break;
              case 'propertyRemoved':
                label = 'Removed';
                break;
              case 'propertyUpload':
                label = 'Uploads';
                break;
              case 'fcm':
                label = 'Push';
                break;
              case 'all':
                label = 'All';
                break;
              default:
                label = filter[0].toUpperCase() + filter.substring(1);
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(label),
                selected: isActive,
                selectedColor: AppColors.primaryBrown,
                labelStyle: TextStyle(
                  color: isActive ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                onSelected: (_) => _applyFilter(filter),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> notification, int index) {
    final read = notification['read'] ?? false;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? (read ? const Color(0xFF2A2A2A) : const Color(0xFF223047))
            : (read ? Colors.white : Color(0xFFEFF5FF)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: _buildNotificationIcon(notification['type']),
        title: Text(
          notification['title'] ?? '',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: context.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              notification['message'] ?? '',
              style: TextStyle(
                fontSize: 14,
                color: context.isDarkMode ? Colors.grey.shade400 : Colors.grey[700],
              ),
            ),
            SizedBox(height: 8),
            Text(
              notification['time'] ?? '',
              style: TextStyle(
                fontSize: 12,
                color: context.isDarkMode ? Colors.grey.shade500 : Colors.grey[500],
              ),
            ),
          ],
        ),
        trailing: read
            ? null
            : Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.primaryBrown,
                  shape: BoxShape.circle,
                ),
              ),
        onTap: () => _onNotificationTap(notification),
      ),
    );
  }

  Widget _buildNotificationIcon(String? type) {
    switch (type) {
      case 'booking':
        return _iconCircle(Icons.calendar_today, AppColors.primaryBrown);
      case 'payment':
        return _iconCircle(Icons.account_balance_wallet_outlined, Colors.green);
      case 'propertyUpload':
        return _iconCircle(Icons.upload_file_outlined, Colors.blue);
      case 'propertyRemoved':
        return _iconCircle(Icons.delete_outline, Colors.red);
      case 'propertyUpdated':
        return _iconCircle(Icons.edit_outlined, Colors.orange);
      case 'system':
        return _iconCircle(Icons.admin_panel_settings_outlined, Colors.purple);
      case 'fcm':
        return _iconCircle(Icons.notifications_active_outlined, AppColors.primaryBrown);
      case 'new_property':
        return _iconCircle(Icons.home_outlined, AppColors.primaryBrown);
      case 'transaction':
        return _iconCircle(
            Icons.account_balance_wallet_outlined, Colors.green);
      default:
        return _iconCircle(Icons.notifications_outlined, Colors.grey);
    }
  }

  Widget _iconCircle(IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: color,
        size: 24,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          SizedBox(height: 20),
          Text(
            "No notifications yet",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 10),
          Text(
            "We'll notify you when there's something new",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _onNotificationTap(Map<String, dynamic> notification) {
    final wasUnread = !(notification['read'] ?? false);
    setState(() {
      notification['read'] = true;
    });
    _persistNotifications();
    if (wasUnread) _markAsReadOnServer(notification['id']);

    // Route the user to the most relevant screen for the notification type.
    switch (notification['type']) {
      case 'booking':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BookingsPage()),
        );
        break;
      case 'payment':
      case 'transaction':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PaymentsPage()),
        );
        break;
      case 'propertyUpload':
      case 'propertyRemoved':
      case 'propertyUpdated':
      case 'new_property':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PropertiesPage()),
        );
        break;
      case 'fcm':
        if (notification['propertyId'] != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PropertiesPage()),
          );
        } else if (notification['transactionCode'] != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PaymentsPage()),
          );
        }
        break;
      case 'system':
      default:
        // System / admin messages stay on the notifications page.
        break;
    }
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification['read'] = true;
      }
    });
    _persistNotifications();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("All notifications marked as read"),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
