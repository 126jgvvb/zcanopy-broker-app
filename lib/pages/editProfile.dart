import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:zcanopy/pages/accountDeleteion.dart';
import 'package:zcanopy/pages/login.dart';
import 'package:zcanopy/services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

const _primary = Color(0xFFA9610E);

class ProfilePageEdit extends StatefulWidget {
  const ProfilePageEdit({super.key});

  @override
  State<ProfilePageEdit> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePageEdit> {
  final database = Hive.box('myStore');
  final _apiService = ApiService();

  String fullName = '';
  String userName = '';
  String email = '';
  String phone = '';
  String ninNumber = '';
  String photoUrl = '';

  bool _isLoading = true;
  bool _isDeleting = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  void _safeSetState(VoidCallback fn) {
    if (mounted) {
      try {
        fn();
      } catch (e) {
        debugPrint('Safe setState error: $e');
      }
    }
  }

  Future<void> _fetchUserProfile() async {
    if (!mounted) return;

    _safeSetState(() {
      _isLoading = true;
      _hasError = false;
    });

    final userId = database.get('userID');

    if (userId == null) {
      _safeSetState(() => _isLoading = false);
      return;
    }

    bool didLoad = false;

    try {
      final data = await _apiService
          .getUserProfile(userId.toString())
          .timeout(const Duration(seconds: 3));

      if (data != null && data is Map) {
        _safeSetState(() {
          fullName = data['fullName'] ?? data['name'] ?? '';
          userName = data['username'] ?? data['userName'] ?? '';
          email = data['email'] ?? '';
          phone = data['phone'] ?? data['phoneNumber'] ?? '';
          ninNumber = data['ninNumber'] ?? data['nin'] ?? '';
          photoUrl = data['photoURL'] ?? data['photoUrl'] ?? '';
          _isLoading = false;
        });
        didLoad = true;
      }
    } catch (e) {
      debugPrint('Fetch profile error: $e');
    }

    if (!didLoad) {
      try {
        final firebaseUser = FirebaseAuth.instance.currentUser;
        if (firebaseUser != null) {
          _safeSetState(() {
            fullName = firebaseUser.displayName ?? '';
            email = firebaseUser.email ?? '';
            phone = firebaseUser.phoneNumber ?? '';
            photoUrl = firebaseUser.photoURL ?? '';
            userName = firebaseUser.email?.split('@').first ?? '';
            _isLoading = false;
            _hasError = false;
          });
          didLoad = true;
        }
      } catch (e) {
        debugPrint('Firebase fallback error: $e');
      }
    }

    if (!didLoad && mounted) {
      _safeSetState(() {
        _isLoading = false;
        _hasError = true;
      });
    } else if (didLoad) {  //success
      print('i am here>>>>>>>>>>>>>>>>>>>>>>>>>>');
      setState(() {
        _isLoading = false;
      });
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

  Future<void> _confirmDeleteAccount() async {
    final clientEmail = database.get('email');

    if (!mounted) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          title: Text(
            'Delete Account',
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          ),
          content: Text(
            'Are you sure you want to delete your account? This action cannot be undone.',
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: isDark ? Colors.grey : Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AccountDeletionPage(email: clientEmail ?? ''),
                  ),
                );
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF9F6F0);
    final cardBg = isDark ? const Color(0xFF2A2A2A) : Colors.white;
    final textPrimary = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? Colors.white70 : Colors.black54;
    final labelColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final dividerColor = isDark ? Colors.grey.shade800 : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            stretch: true,
            backgroundColor: _primary,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _OverlayButton(
                icon: Icons.arrow_back_ios_new_rounded,
                iconColor: Colors.white,
                onTap: () => Navigator.pop(context),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          _primary.withOpacity(0.9),
                          _primary.withOpacity(0.6),
                          _primary,
                        ],
                      ),
                    ),
                  ),
                  Center(child: _buildProfileAvatar()),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _isLoading
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: CircularProgressIndicator(color: _primary),
                    ),
                  )
                : _hasError
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.wifi_off_rounded,
                            size: 56,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Unable to load profile',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: labelColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Please check your internet connection and try again.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: _fetchUserProfile,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _SectionCard(
                          color: cardBg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionTitle(
                                icon: Icons.person_outline,
                                title: 'Personal Info',
                                color: _primary,
                              ),
                              const SizedBox(height: 16),
                              _buildInfoRow(
                                icon: Icons.badge_outlined,
                                label: 'Full Name',
                                value: fullName.isNotEmpty ? fullName : 'N/A',
                                labelColor: labelColor,
                                valueColor: textPrimary,
                              ),
                              Divider(height: 24, color: dividerColor),
                              _buildInfoRow(
                                icon: Icons.alternate_email,
                                label: 'Username',
                                value: userName.isNotEmpty ? userName : 'N/A',
                                labelColor: labelColor,
                                valueColor: textPrimary,
                              ),
                              Divider(height: 24, color: dividerColor),
                              _buildInfoRow(
                                icon: Icons.mail_outline,
                                label: 'Email',
                                value: email.isNotEmpty ? email : 'N/A',
                                labelColor: labelColor,
                                valueColor: textPrimary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _SectionCard(
                          color: cardBg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionTitle(
                                icon: Icons.phone_outlined,
                                title: 'Contact',
                                color: _primary,
                              ),
                              const SizedBox(height: 16),
                              _buildInfoRow(
                                icon: Icons.phone_iphone,
                                label: 'Phone',
                                value: phone.isNotEmpty ? phone : 'N/A',
                                labelColor: labelColor,
                                valueColor: textPrimary,
                              ),
                              Divider(height: 24, color: dividerColor),
                              _buildInfoRow(
                                icon: Icons.vpn_key,
                                label: 'NIN Number',
                                value: ninNumber.isNotEmpty ? ninNumber : 'N/A',
                                labelColor: labelColor,
                                valueColor: textPrimary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _SectionCard(
                          color: cardBg,
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              _buildDeleteButton(
                                isDark: isDark,
                                textSecondary: textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar() {
    return CircleAvatar(
      radius: 52,
      backgroundColor: Colors.white.withOpacity(0.2),
      backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
      child: photoUrl.isEmpty
          ? const Icon(Icons.person, size: 52, color: Colors.white)
          : null,
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color labelColor,
    required Color valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: _primary.withOpacity(0.7)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: labelColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeleteButton({
    required bool isDark,
    required Color textSecondary,
  }) {
    return InkWell(
      onTap: _isDeleting ? null : _confirmDeleteAccount,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline, color: Colors.red.shade400, size: 20),
            const SizedBox(width: 8),
            _isDeleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.red,
                    ),
                  )
                : Text(
                    'Delete Account',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Colors.red.shade400,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _OverlayButton({
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.3),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  const _SectionCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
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
  final Color color;

  const _SectionTitle({
    required this.icon,
    required this.title,
    this.color = _primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black87,
          ),
        ),
      ],
    );
  }
}
