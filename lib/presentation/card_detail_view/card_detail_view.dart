import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/action_buttons_widget.dart';
import './widgets/card_preview_widget.dart';
import './widgets/contact_info_widget.dart';
import './widgets/sharing_analytics_widget.dart';
import './widgets/social_links_widget.dart';

class CardDetailView extends StatefulWidget {
  const CardDetailView({Key? key}) : super(key: key);

  @override
  State<CardDetailView> createState() => _CardDetailViewState();
}

class _CardDetailViewState extends State<CardDetailView>
    with TickerProviderStateMixin {
  late AnimationController _pageAnimationController;
  late Animation<double> _pageSlideAnimation;
  late Animation<double> _pageFadeAnimation;

  // Mock card data
  final Map<String, dynamic> mockCardData = {
    'id': 'card_001',
    'name': 'Sarah Johnson',
    'title': 'Senior Product Designer',
    'company': 'TechFlow Solutions',
    'bio':
        'Passionate about creating user-centered designs that solve real problems. 5+ years of experience in UX/UI design with a focus on mobile applications and web platforms.',
    'email': 'sarah.johnson@techflow.com',
    'phone': '+1 (555) 123-4567',
    'website': 'https://sarahjohnson.design',
    'address': '123 Innovation Drive, San Francisco, CA 94105',
    'profileImage':
        'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400&h=400&fit=crop&crop=face',
    'backgroundColor': '0xFF2563EB',
    'template': 'modern_gradient',
    'createdAt': DateTime.now().subtract(Duration(days: 30)),
    'lastUpdated': DateTime.now().subtract(Duration(days: 2)),
  };

  final List<Map<String, dynamic>> mockSocialLinks = [
    {
      'platform': 'linkedin',
      'username': 'sarahjohnson',
      'url': 'https://linkedin.com/in/sarahjohnson',
    },
    {
      'platform': 'instagram',
      'username': 'sarah_designs',
      'url': 'https://instagram.com/sarah_designs',
    },
    {
      'platform': 'twitter',
      'username': 'sarahj_design',
      'url': 'https://twitter.com/sarahj_design',
    },
    {
      'platform': 'website',
      'username': 'portfolio',
      'url': 'https://sarahjohnson.design',
    },
  ];

  final Map<String, dynamic> mockAnalyticsData = {
    'totalShares': 45,
    'weeklyShares': 12,
    'monthlyShares': 45,
    'topPlatform': 'QR Code',
    'lastShared': DateTime.now().subtract(Duration(hours: 2)),
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startPageAnimation();
  }

  void _initializeAnimations() {
    _pageAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pageSlideAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _pageAnimationController,
      curve: Curves.easeOutCubic,
    ));

    _pageFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pageAnimationController,
      curve: Interval(0.3, 1.0, curve: Curves.easeOut),
    ));
  }

  void _startPageAnimation() {
    Future.delayed(Duration(milliseconds: 100), () {
      if (mounted) {
        _pageAnimationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _pageAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AnimatedBuilder(
        animation: _pageAnimationController,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(_pageSlideAnimation.value * 100.w, 0),
            child: FadeTransition(
              opacity: _pageFadeAnimation,
              child: SafeArea(
                child: CustomScrollView(
                  slivers: [
                    _buildSliverAppBar(context),
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          // Card Preview
                          CardPreviewWidget(
                            cardData: mockCardData,
                            onEdit: _navigateToEdit,
                          ),

                          // Action Buttons
                          ActionButtonsWidget(
                            cardData: mockCardData,
                            onQRCodeShare: _showQRCodeModal,
                            onNFCShare: _navigateToNFCSharing,
                            onExportVCard: _exportVCard,
                          ),

                          // Contact Information
                          ContactInfoWidget(
                            cardData: mockCardData,
                          ),

                          // Social Links
                          SocialLinksWidget(
                            socialLinks: mockSocialLinks,
                          ),

                          // Sharing Analytics
                          SharingAnalyticsWidget(
                            analyticsData: mockAnalyticsData,
                          ),

                          SizedBox(height: 4.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color:
                    Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: CustomIconWidget(
            iconName: 'arrow_back',
            color: Theme.of(context).colorScheme.onSurface,
            size: 20,
          ),
        ),
      ),
      title: Text(
        mockCardData['name'] ?? 'Card Details',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
      actions: [
        IconButton(
          onPressed: _navigateToEdit,
          icon: Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomIconWidget(
              iconName: 'edit',
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ),
        ),
        IconButton(
          onPressed: _showMoreOptions,
          icon: Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context)
                      .colorScheme
                      .shadow
                      .withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: CustomIconWidget(
              iconName: 'more_vert',
              color: Theme.of(context).colorScheme.onSurface,
              size: 20,
            ),
          ),
        ),
        SizedBox(width: 2.w),
      ],
    );
  }

  void _navigateToEdit() {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(context, '/card-creation');
  }

  void _showQRCodeModal() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildQRCodeModal(context),
    );
  }

  Widget _buildQRCodeModal(BuildContext context) {
    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            width: 40.w,
            height: 4,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Share QR Code',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: Theme.of(context).colorScheme.onSurface,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                children: [
                  Container(
                    width: 60.w,
                    height: 60.w,
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context)
                              .colorScheme
                              .shadow
                              .withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: CustomIconWidget(
                          iconName: 'qr_code',
                          color: Colors.white,
                          size: 40.w,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Scan to view ${mockCardData['name']}\'s profile',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _saveQRCode(),
                          icon: CustomIconWidget(
                            iconName: 'download',
                            color: Colors.white,
                            size: 20,
                          ),
                          label: Text('Save'),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _shareQRCode(),
                          icon: CustomIconWidget(
                            iconName: 'share',
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                          label: Text('Share'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToNFCSharing() {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(context, '/nfc-sharing');
  }

  void _exportVCard() {
    HapticFeedback.lightImpact();
    // Generate vCard content
    final vCardContent = _generateVCard();

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text('vCard exported successfully!'),
          ],
        ),
        backgroundColor: Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  String _generateVCard() {
    return '''BEGIN:VCARD
VERSION:3.0
FN:${mockCardData['name']}
ORG:${mockCardData['company']}
TITLE:${mockCardData['title']}
EMAIL:${mockCardData['email']}
TEL:${mockCardData['phone']}
URL:${mockCardData['website']}
ADR:;;${mockCardData['address']};;;;
NOTE:${mockCardData['bio']}
END:VCARD''';
  }

  void _saveQRCode() {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('QR Code saved to gallery!')),
    );
  }

  void _shareQRCode() {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('QR Code shared successfully!')),
    );
  }

  void _showMoreOptions() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'content_copy',
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              title: Text('Duplicate Card'),
              onTap: () {
                Navigator.pop(context);
                _duplicateCard();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'star',
                color: Colors.amber,
                size: 24,
              ),
              title: Text('Set as Default'),
              onTap: () {
                Navigator.pop(context);
                _setAsDefault();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'analytics',
                color: Theme.of(context).colorScheme.secondary,
                size: 24,
              ),
              title: Text('View Full Analytics'),
              onTap: () {
                Navigator.pop(context);
                _viewFullAnalytics();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'settings',
                color: Theme.of(context).colorScheme.tertiary,
                size: 24,
              ),
              title: Text('Card Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/settings');
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'delete',
                color: Theme.of(context).colorScheme.error,
                size: 24,
              ),
              title: Text('Delete Card'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation();
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _duplicateCard() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Card duplicated successfully!')),
    );
  }

  void _setAsDefault() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Card set as default!')),
    );
  }

  void _viewFullAnalytics() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening full analytics...')),
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Card'),
        content: Text(
            'Are you sure you want to delete this card? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Card deleted successfully!'),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            },
            child: Text(
              'Delete',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}
