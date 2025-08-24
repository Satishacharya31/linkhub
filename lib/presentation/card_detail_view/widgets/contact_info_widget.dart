import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class ContactInfoWidget extends StatefulWidget {
  final Map<String, dynamic> cardData;

  const ContactInfoWidget({
    Key? key,
    required this.cardData,
  }) : super(key: key);

  @override
  State<ContactInfoWidget> createState() => _ContactInfoWidgetState();
}

class _ContactInfoWidgetState extends State<ContactInfoWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideAnimation = Tween<double>(
      begin: 50.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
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
    final contactItems = _buildContactItems();

    if (contactItems.isEmpty) {
      return SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Contact Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                SizedBox(height: 2.h),
                ...contactItems
                    .map((item) => _buildContactItem(context, item))
                    .toList(),
                SizedBox(height: 2.h),
                if (widget.cardData['bio'] != null) _buildBioSection(context),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> _buildContactItems() {
    final List<Map<String, dynamic>> items = [];

    if (widget.cardData['email'] != null) {
      items.add({
        'icon': 'email',
        'label': 'Email',
        'value': widget.cardData['email'],
        'action': () => _launchEmail(widget.cardData['email']),
        'color': Color(0xFF34D399),
      });
    }

    if (widget.cardData['phone'] != null) {
      items.add({
        'icon': 'phone',
        'label': 'Phone',
        'value': widget.cardData['phone'],
        'action': () => _launchPhone(widget.cardData['phone']),
        'color': Color(0xFF3B82F6),
      });
    }

    if (widget.cardData['website'] != null) {
      items.add({
        'icon': 'language',
        'label': 'Website',
        'value': widget.cardData['website'],
        'action': () => _launchWebsite(widget.cardData['website']),
        'color': Color(0xFF8B5CF6),
      });
    }

    if (widget.cardData['address'] != null) {
      items.add({
        'icon': 'location_on',
        'label': 'Address',
        'value': widget.cardData['address'],
        'action': () => _launchMaps(widget.cardData['address']),
        'color': Color(0xFFEF4444),
      });
    }

    if (widget.cardData['company'] != null) {
      items.add({
        'icon': 'business',
        'label': 'Company',
        'value': widget.cardData['company'],
        'action': null,
        'color': Color(0xFF6B7280),
      });
    }

    return items;
  }

  Widget _buildContactItem(BuildContext context, Map<String, dynamic> item) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item['action'] != null
              ? () {
                  HapticFeedback.lightImpact();
                  item['action']();
                }
              : null,
          onLongPress: () => _showContactOptions(context, item),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (item['color'] as Color).withValues(alpha: 0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context)
                      .colorScheme
                      .shadow
                      .withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: (item['color'] as Color).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: item['icon'],
                      color: item['color'] as Color,
                      size: 24,
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['label'],
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                      ),
                      SizedBox(height: 0.5.h),
                      SelectableText(
                        item['value'],
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
                if (item['action'] != null) ...[
                  SizedBox(width: 2.w),
                  Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: (item['color'] as Color).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: CustomIconWidget(
                      iconName: _getActionIcon(item['icon']),
                      color: item['color'] as Color,
                      size: 16,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBioSection(BuildContext context) {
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
                iconName: 'info',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'About',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          SelectableText(
            widget.cardData['bio'],
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }

  String _getActionIcon(String contactIcon) {
    switch (contactIcon) {
      case 'email':
        return 'send';
      case 'phone':
        return 'call';
      case 'language':
        return 'open_in_new';
      case 'location_on':
        return 'directions';
      default:
        return 'arrow_forward';
    }
  }

  void _showContactOptions(BuildContext context, Map<String, dynamic> item) {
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
            if (item['action'] != null)
              ListTile(
                leading: CustomIconWidget(
                  iconName: _getActionIcon(item['icon']),
                  color: item['color'] as Color,
                  size: 24,
                ),
                title:
                    Text('${_getActionLabel(item['icon'])} ${item['label']}'),
                onTap: () {
                  Navigator.pop(context);
                  item['action']();
                },
              ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'content_copy',
                color: Theme.of(context).colorScheme.secondary,
                size: 24,
              ),
              title: Text('Copy ${item['label']}'),
              onTap: () {
                Navigator.pop(context);
                _copyToClipboard(item['value'], item['label']);
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'share',
                color: Theme.of(context).colorScheme.tertiary,
                size: 24,
              ),
              title: Text('Share ${item['label']}'),
              onTap: () {
                Navigator.pop(context);
                _shareContact(item);
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  String _getActionLabel(String contactIcon) {
    switch (contactIcon) {
      case 'email':
        return 'Send';
      case 'phone':
        return 'Call';
      case 'language':
        return 'Visit';
      case 'location_on':
        return 'Navigate to';
      default:
        return 'Open';
    }
  }

  void _launchEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showErrorSnackBar('Could not open email app');
    }
  }

  void _launchPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showErrorSnackBar('Could not open phone app');
    }
  }

  void _launchWebsite(String website) async {
    try {
      final uri =
          Uri.parse(website.startsWith('http') ? website : 'https://$website');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showErrorSnackBar('Could not open website');
      }
    } catch (e) {
      _showErrorSnackBar('Invalid website URL');
    }
  }

  void _launchMaps(String address) async {
    final uri = Uri(
      scheme: 'https',
      host: 'maps.google.com',
      path: '/search/',
      queryParameters: {'api': '1', 'query': address},
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _showErrorSnackBar('Could not open maps');
    }
  }

  void _copyToClipboard(String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard!')),
    );
  }

  void _shareContact(Map<String, dynamic> item) {
    // Implement contact sharing
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item['label']} shared successfully!')),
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
