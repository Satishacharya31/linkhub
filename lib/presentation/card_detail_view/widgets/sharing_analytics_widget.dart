import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class SharingAnalyticsWidget extends StatefulWidget {
  final Map<String, dynamic> analyticsData;

  const SharingAnalyticsWidget({
    Key? key,
    required this.analyticsData,
  }) : super(key: key);

  @override
  State<SharingAnalyticsWidget> createState() => _SharingAnalyticsWidgetState();
}

class _SharingAnalyticsWidgetState extends State<SharingAnalyticsWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _showDetailedView = false;

  // Mock analytics data
  final List<Map<String, dynamic>> mockAnalytics = [
    {
      'date': '2025-08-24',
      'totalShares': 45,
      'qrShares': 28,
      'nfcShares': 12,
      'linkShares': 5,
      'platforms': {
        'QR Code': 28,
        'NFC': 12,
        'Direct Link': 5,
      },
      'recentActivity': [
        {
          'type': 'QR Code',
          'timestamp': DateTime.now().subtract(Duration(hours: 2)),
          'location': 'Conference Hall A',
        },
        {
          'type': 'NFC',
          'timestamp': DateTime.now().subtract(Duration(hours: 5)),
          'location': 'Networking Event',
        },
        {
          'type': 'Direct Link',
          'timestamp': DateTime.now().subtract(Duration(hours: 8)),
          'location': 'Online',
        },
      ],
    }
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final analytics = mockAnalytics.first;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, analytics),
            SizedBox(height: 2.h),
            _buildStatsOverview(context, analytics),
            SizedBox(height: 3.h),
            if (_showDetailedView) ...[
              _buildChart(context, analytics),
              SizedBox(height: 3.h),
            ],
            _buildRecentActivity(context, analytics),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Map<String, dynamic> analytics) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Sharing Analytics',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        TextButton.icon(
          onPressed: () {
            setState(() {
              _showDetailedView = !_showDetailedView;
            });
          },
          icon: CustomIconWidget(
            iconName: _showDetailedView ? 'expand_less' : 'expand_more',
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
          label: Text(
            _showDetailedView ? 'Less' : 'Details',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsOverview(
      BuildContext context, Map<String, dynamic> analytics) {
    final stats = [
      {
        'label': 'Total Shares',
        'value': '${analytics['totalShares']}',
        'icon': 'share',
        'color': Theme.of(context).colorScheme.primary,
        'trend': '+12%',
      },
      {
        'label': 'QR Scans',
        'value': '${analytics['qrShares']}',
        'icon': 'qr_code',
        'color': Color(0xFF10B981),
        'trend': '+8%',
      },
      {
        'label': 'NFC Taps',
        'value': '${analytics['nfcShares']}',
        'icon': 'nfc',
        'color': Color(0xFF8B5CF6),
        'trend': '+15%',
      },
      {
        'label': 'Link Clicks',
        'value': '${analytics['linkShares']}',
        'icon': 'link',
        'color': Color(0xFFF59E0B),
        'trend': '+5%',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 3.w,
        mainAxisSpacing: 2.h,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return _buildStatCard(context, stat, index);
      },
    );
  }

  Widget _buildStatCard(
      BuildContext context, Map<String, dynamic> stat, int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOutBack,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: (stat['color'] as Color).withValues(alpha: 0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  Theme.of(context).colorScheme.shadow.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: (stat['color'] as Color).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: stat['icon'],
                    color: stat['color'] as Color,
                    size: 20,
                  ),
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: Color(0xFF10B981).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    stat['trend'],
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Text(
              stat['value'],
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 0.5.h),
            Text(
              stat['label'],
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context, Map<String, dynamic> analytics) {
    final platforms = analytics['platforms'] as Map<String, dynamic>;

    return Container(
      height: 30.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sharing Methods',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: 2.h),
          Expanded(
            child: PieChart(
              PieChartData(
                sections: _buildPieChartSections(platforms),
                centerSpaceRadius: 8.w,
                sectionsSpace: 2,
                startDegreeOffset: -90,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(
      Map<String, dynamic> platforms) {
    final colors = [
      Theme.of(context).colorScheme.primary,
      Color(0xFF10B981),
      Color(0xFF8B5CF6),
      Color(0xFFF59E0B),
    ];

    int index = 0;
    return platforms.entries.map((entry) {
      final color = colors[index % colors.length];
      index++;

      return PieChartSectionData(
        value: (entry.value as int).toDouble(),
        title: '${entry.value}',
        color: color,
        radius: 12.w,
        titleStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
      );
    }).toList();
  }

  Widget _buildRecentActivity(
      BuildContext context, Map<String, dynamic> analytics) {
    final activities =
        analytics['recentActivity'] as List<Map<String, dynamic>>;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'history',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'Recent Activity',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          ...activities
              .map((activity) => _buildActivityItem(context, activity))
              .toList(),
        ],
      ),
    );
  }

  Widget _buildActivityItem(
      BuildContext context, Map<String, dynamic> activity) {
    final iconMap = {
      'QR Code': 'qr_code',
      'NFC': 'nfc',
      'Direct Link': 'link',
    };

    final colorMap = {
      'QR Code': Theme.of(context).colorScheme.primary,
      'NFC': Color(0xFF8B5CF6),
      'Direct Link': Color(0xFFF59E0B),
    };

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: (colorMap[activity['type']] ?? Colors.grey)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: iconMap[activity['type']] ?? 'share',
                color: colorMap[activity['type']] ?? Colors.grey,
                size: 18,
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${activity['type']} Share',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  activity['location'],
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          Text(
            _formatTime(activity['timestamp']),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
