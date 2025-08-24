import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/feature_card_widget.dart';
import './widgets/profile_hero_widget.dart';
import './widgets/quick_share_widget.dart';
import './widgets/recent_activity_widget.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({Key? key}) : super(key: key);

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  int _selectedIndex = 0;

  final List<Map<String, dynamic>> _mockCards = [
    {
      'id': '1',
      'name': 'John Smith',
      'title': 'Software Engineer',
      'company': 'Tech Corp',
      'thumbnail':
          'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=100&h=100&fit=crop&crop=face',
      'isActive': true,
    },
    {
      'id': '2',
      'name': 'Sarah Johnson',
      'title': 'Marketing Manager',
      'company': 'Digital Solutions',
      'thumbnail':
          'https://images.unsplash.com/photo-1494790108755-2616b612b3ad?w=100&h=100&fit=crop&crop=face',
      'isActive': false,
    },
  ];

  final List<Map<String, dynamic>> _mockActivity = [
    {
      'contactName': 'Alex Rodriguez',
      'shareMethod': 'NFC',
      'timestamp': DateTime.now().subtract(Duration(minutes: 15)),
      'success': true,
    },
    {
      'contactName': 'Maria Garcia',
      'shareMethod': 'QR Code',
      'timestamp': DateTime.now().subtract(Duration(hours: 2)),
      'success': true,
    },
    {
      'contactName': 'David Kim',
      'shareMethod': 'Bluetooth',
      'timestamp': DateTime.now().subtract(Duration(hours: 5)),
      'success': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Navigate to different screens based on index
    switch (index) {
      case 0:
        // Stay on Dashboard
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.cardCreation);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.qrCodeScanner);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.settings);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            CustomImageWidget(
              imagePath: 'assets/images/img_app_logo.svg',
              height: 6.w,
              width: 6.w,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 3.w),
            Text(
              'LinkHub',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Implement search functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Search functionality coming soon'),
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                ),
              );
            },
            icon: CustomIconWidget(
              iconName: 'search',
              color: Theme.of(context).colorScheme.onSurface,
              size: 6.w,
            ),
          ),
          SizedBox(width: 2.w),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: RefreshIndicator(
            onRefresh: () async {
              // Simulate refresh
              await Future.delayed(const Duration(milliseconds: 800));
              setState(() {
                // Refresh data here
              });
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Section
                  Text(
                    'Welcome back!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Your digital business cards at your fingertips',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  SizedBox(height: 3.h),

                  // Profile Hero Section
                  ProfileHeroWidget(
                    card: _mockCards.first,
                    onQrTap: () {
                      Navigator.pushNamed(context, AppRoutes.nfcSharing);
                    },
                    onNfcTap: () {
                      Navigator.pushNamed(context, AppRoutes.nfcSharing);
                    },
                    onEdit: () {
                      Navigator.pushNamed(context, AppRoutes.cardCreation);
                    },
                  ),

                  SizedBox(height: 4.h),

                  // Quick Actions Section
                  Text(
                    'Quick Actions',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                  SizedBox(height: 2.h),

                  // Feature Cards Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 4.w,
                    mainAxisSpacing: 2.h,
                    childAspectRatio: 1.2,
                    children: [
                      FeatureCardWidget(
                        iconName: 'credit_card',
                        title: 'My Cards',
                        subtitle: '${_mockCards.length} cards',
                        color: Theme.of(context).colorScheme.primary,
                        onTap: () {
                          // TODO: Navigate to cards list
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('My Cards feature coming soon')),
                          );
                        },
                      ),
                      FeatureCardWidget(
                        iconName: 'share',
                        title: 'Quick Share',
                        subtitle: 'Share instantly',
                        color: Theme.of(context).colorScheme.tertiary,
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.nfcSharing);
                        },
                      ),
                      FeatureCardWidget(
                        iconName: 'qr_code_scanner',
                        title: 'Scan QR Code',
                        subtitle: 'Receive cards',
                        color: Theme.of(context).colorScheme.secondary,
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.qrCodeScanner);
                        },
                      ),
                      FeatureCardWidget(
                        iconName: 'history',
                        title: 'Recent Activity',
                        subtitle: '${_mockActivity.length} recent',
                        color: Theme.of(context).colorScheme.outline,
                        onTap: () {
                          // Show recent activity detail
                          _showRecentActivityModal();
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: 4.h),

                  // Quick Share Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Share Options',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, AppRoutes.nfcSharing);
                        },
                        child: Text('View All'),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),

                  QuickShareWidget(
                    onNfcTap: () {
                      Navigator.pushNamed(context, AppRoutes.nfcSharing);
                    },
                    onQrTap: () {
                      Navigator.pushNamed(context, AppRoutes.nfcSharing);
                    },
                    onBluetoothTap: () {
                      Navigator.pushNamed(context, AppRoutes.nfcSharing);
                    },
                  ),

                  SizedBox(height: 4.h),

                  // Recent Activity Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Activity',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                      TextButton(
                        onPressed: _showRecentActivityModal,
                        child: Text('View All'),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),

                  RecentActivityWidget(
                    activities: _mockActivity.take(3).toList(),
                    onActivityTap: (activity) {
                      _showActivityDetail(activity);
                    },
                  ),

                  SizedBox(height: 10.h), // Extra space for bottom navigation
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.cardCreation);
        },
        child: CustomIconWidget(
          iconName: 'add',
          color: Theme.of(context).colorScheme.onTertiary,
          size: 7.w,
        ),
        tooltip: 'Create New Card',
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onBottomNavTap,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'dashboard',
              size: 6.w,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'dashboard',
              size: 6.w,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'add_card',
              size: 6.w,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'add_card',
              size: 6.w,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: 'Create',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'qr_code_scanner',
              size: 6.w,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'qr_code_scanner',
              size: 6.w,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'settings',
              size: 6.w,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'settings',
              size: 6.w,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  void _showRecentActivityModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 80.h,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              height: 1.h,
              width: 12.w,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .outline
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Activity',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: CustomIconWidget(
                      iconName: 'close',
                      size: 6.w,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RecentActivityWidget(
                activities: _mockActivity,
                onActivityTap: (activity) {
                  Navigator.pop(context);
                  _showActivityDetail(activity);
                },
                showAll: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showActivityDetail(Map<String, dynamic> activity) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Activity Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Contact: ${activity['contactName']}'),
            SizedBox(height: 1.h),
            Text('Method: ${activity['shareMethod']}'),
            SizedBox(height: 1.h),
            Text('Status: ${activity['success'] ? 'Success' : 'Failed'}'),
            SizedBox(height: 1.h),
            Text('Time: ${_formatTimestamp(activity['timestamp'])}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}