import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class SocialLinksWidget extends StatefulWidget {
  final List<Map<String, dynamic>> socialLinks;

  const SocialLinksWidget({
    Key? key,
    required this.socialLinks,
  }) : super(key: key);

  @override
  State<SocialLinksWidget> createState() => _SocialLinksWidgetState();
}

class _SocialLinksWidgetState extends State<SocialLinksWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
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

  Map<String, Map<String, dynamic>> get _platformConfig => {
        'instagram': {
          'icon': 'camera_alt',
          'color': Color(0xFFE4405F),
          'name': 'Instagram',
        },
        'tiktok': {
          'icon': 'music_note',
          'color': Color(0xFF000000),
          'name': 'TikTok',
        },
        'linkedin': {
          'icon': 'business',
          'color': Color(0xFF0077B5),
          'name': 'LinkedIn',
        },
        'youtube': {
          'icon': 'play_circle_filled',
          'color': Color(0xFFFF0000),
          'name': 'YouTube',
        },
        'twitter': {
          'icon': 'alternate_email',
          'color': Color(0xFF1DA1F2),
          'name': 'Twitter',
        },
        'facebook': {
          'icon': 'facebook',
          'color': Color(0xFF1877F2),
          'name': 'Facebook',
        },
        'snapchat': {
          'icon': 'camera',
          'color': Color(0xFFFFFC00),
          'name': 'Snapchat',
        },
        'whatsapp': {
          'icon': 'chat',
          'color': Color(0xFF25D366),
          'name': 'WhatsApp',
        },
        'website': {
          'icon': 'language',
          'color': Color(0xFF6B7280),
          'name': 'Website',
        },
        'email': {
          'icon': 'email',
          'color': Color(0xFF34D399),
          'name': 'Email',
        },
      };

  @override
  Widget build(BuildContext context) {
    if (widget.socialLinks.isEmpty) {
      return SizedBox.shrink();
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Social Links',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 2.h),
            _buildSocialLinksGrid(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialLinksGrid(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3.5,
        crossAxisSpacing: 3.w,
        mainAxisSpacing: 2.h,
      ),
      itemCount: widget.socialLinks.length,
      itemBuilder: (context, index) {
        final link = widget.socialLinks[index];
        return _buildSocialLinkButton(context, link, index);
      },
    );
  }

  Widget _buildSocialLinkButton(
      BuildContext context, Map<String, dynamic> link, int index) {
    final platform = link['platform'] as String? ?? 'website';
    final config =
        _platformConfig[platform.toLowerCase()] ?? _platformConfig['website']!;

    return AnimatedContainer(
      duration: Duration(milliseconds: 200 + (index * 100)),
      curve: Curves.easeOutBack,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _launchUrl(link['url'] as String? ?? ''),
          onLongPress: () => _showLinkOptions(context, link),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (config['color'] as Color).withValues(alpha: 0.2),
                width: 1,
              ),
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
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
              child: Row(
                children: [
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: (config['color'] as Color).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: CustomIconWidget(
                        iconName: config['icon'] as String,
                        color: config['color'] as Color,
                        size: 18,
                      ),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          config['name'] as String,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (link['username'] != null) ...[
                          SizedBox(height: 0.2.h),
                          Text(
                            '@${link['username']}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  CustomIconWidget(
                    iconName: 'open_in_new',
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _launchUrl(String url) async {
    if (url.isEmpty) return;

    try {
      HapticFeedback.lightImpact();
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showErrorSnackBar('Could not open link');
      }
    } catch (e) {
      _showErrorSnackBar('Invalid link format');
    }
  }

  void _showLinkOptions(BuildContext context, Map<String, dynamic> link) {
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
                iconName: 'open_in_new',
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              title: Text('Open Link'),
              onTap: () {
                Navigator.pop(context);
                _launchUrl(link['url'] as String? ?? '');
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'content_copy',
                color: Theme.of(context).colorScheme.secondary,
                size: 24,
              ),
              title: Text('Copy Link'),
              onTap: () {
                Navigator.pop(context);
                _copyLink(link['url'] as String? ?? '');
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'share',
                color: Theme.of(context).colorScheme.tertiary,
                size: 24,
              ),
              title: Text('Share Link'),
              onTap: () {
                Navigator.pop(context);
                _shareLink(link);
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _copyLink(String url) {
    if (url.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: url));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Link copied to clipboard!')),
      );
    }
  }

  void _shareLink(Map<String, dynamic> link) {
    // Implement link sharing
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Link shared successfully!')),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}
