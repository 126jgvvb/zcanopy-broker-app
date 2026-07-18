import 'package:flutter/material.dart';
import 'package:zcanopy/widgets/themed_page_background.dart';
import 'package:zcanopy/utils/theme_extensions.dart';

class TermsOfServicePage extends StatefulWidget {
  const TermsOfServicePage({super.key});

  @override
  State<TermsOfServicePage> createState() => _TermsOfServicePageState();
}

class _TermsOfServicePageState extends State<TermsOfServicePage> {
  final ScrollController _scrollController = ScrollController();
  bool _showAgreeButton = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.offset >=
        _scrollController.position.maxScrollExtent - 50) {
      // near bottom
      if (!_showAgreeButton) {
        setState(() => _showAgreeButton = true);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appSurface,
      appBar: AppBar(
        backgroundColor: context.appSurface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: context.appPrimaryBrown),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Terms of Service',
          style: TextStyle(
            color: context.appPrimaryBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: ThemedPageBackground(
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Effective Date: January 25, 2025',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.brown,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
                    'Aenean euismod bibendum laoreet. Proin gravida dolor sit amet lacus accumsan '
                    'et viverra justo commodo.',
                    style: TextStyle(height: 1.5, color: context.appOnSurface),
                  ),
                  SizedBox(height: 24),
                  Text(
                    '1. Acceptance of Terms',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.brown,
                        fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'By using this app, you agree to comply with and be bound by the following terms.',
                    style: TextStyle(height: 1.5, color: context.appOnSurface),
                  ),
                  SizedBox(height: 24),
                  Text(
                    '2. Changes to the Terms',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.brown,
                        fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'We may revise these Terms of Service at any time without prior notice.',
                    style: TextStyle(height: 1.5, color: context.appOnSurface),
                  ),
                  SizedBox(height: 24),
                  Text(
                    '3. User Obligations',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.brown,
                        fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'You agree not to misuse the app or assist anyone in doing so.',
                    style: TextStyle(height: 1.5, color: context.appOnSurface),
                  ),
                  SizedBox(height: 200), // make scrollable
                ],
              ),
            ),
            if (_showAgreeButton)
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Agree',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
