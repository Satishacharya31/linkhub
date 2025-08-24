import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class ActionButtonsWidget extends StatefulWidget {
  final Map<String, dynamic> cardData;
  final VoidCallback onQRCodeShare;
  final VoidCallback onNFCShare;
  final VoidCallback onExportVCard;

  const ActionButtonsWidget({
    Key? key,
    required this.cardData,
    required this.onQRCodeShare,
    required this.onNFCShare,
    required this.onExportVCard,
  }) : super(key: key);

  @override
  State<ActionButtonsWidget> createState() => _ActionButtonsWidgetState();
}

class _ActionButtonsWidgetState extends State<ActionButtonsWidget>
    with TickerProviderStateMixin {
  late AnimationController _buttonAnimationController;
  late Animation<double> _buttonScaleAnimation;

  @override
  void initState() {
    super.initState();
    _buttonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _buttonScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _buttonAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _buttonAnimationController.dispose();
    super.dispose();
  }

  void _onButtonPressed(VoidCallback onPressed) {
    HapticFeedback.lightImpact();
    _buttonAnimationController.forward().then((_) {
      _buttonAnimationController.reverse();
      onPressed();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        children: [
          // Primary action buttons
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: 'qr_code',
                  label: 'Share QR Code',
                  color: Theme.of(context).colorScheme.primary,
                  onPressed: () => _onButtonPressed(widget.onQRCodeShare),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildActionButton(
                  icon: 'nfc',
                  label: 'NFC Share',
                  color: Theme.of(context).colorScheme.tertiary,
                  onPressed: () => _onButtonPressed(widget.onNFCShare),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          // Secondary action button
          SizedBox(
            width: double.infinity,
            child: _buildActionButton(
              icon: 'contact_page',
              label: 'Export vCard',
              color: Theme.of(context).colorScheme.secondary,
              onPressed: () => _onButtonPressed(widget.onExportVCard),
              isSecondary: true,
            ),
          ),
          SizedBox(height: 3.h),
          // Quick actions
          _buildQuickActions(context),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isSecondary = false,
  }) {
    return AnimatedBuilder(
      animation: _buttonScaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _buttonScaleAnimation.value,
          child: Container(
            height: 6.h,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isSecondary ? color.withValues(alpha: 0.1) : color,
                foregroundColor: isSecondary ? color : Colors.white,
                elevation: isSecondary ? 0 : 2,
                shadowColor: color.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: isSecondary
                      ? BorderSide(color: color.withValues(alpha: 0.3))
                      : BorderSide.none,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: icon,
                    color: isSecondary ? color : Colors.white,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: isSecondary ? color : Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final quickActions = [
      {
        'icon': 'share',
        'label': 'Share',
        'onTap': () => _shareCard(context),
      },
      {
        'icon': 'content_copy',
        'label': 'Copy Link',
        'onTap': () => _copyCardLink(context),
      },
      {
        'icon': 'favorite_border',
        'label': 'Save',
        'onTap': () => _saveToFavorites(context),
      },
      {
        'icon': 'more_horiz',
        'label': 'More',
        'onTap': () => _showMoreOptions(context),
      },
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: quickActions.map((action) {
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              action['onTap'] as VoidCallback;
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .outline
                            .withValues(alpha: 0.2),
                      ),
                    ),
                    child: Center(
                      child: CustomIconWidget(
                        iconName: action['icon'] as String,
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 20,
                      ),
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    action['label'] as String,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _shareCard(BuildContext context) {
    // Implement card sharing
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Card shared successfully!')),
    );
  }

  void _copyCardLink(BuildContext context) {
    Clipboard.setData(ClipboardData(
        text: 'https://linkHub.app/card/${widget.cardData['id']}'));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Card link copied to clipboard!')),
    );
  }

  void _saveToFavorites(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Card saved to favorites!')),
    );
  }

  void _showMoreOptions(BuildContext context) {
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
                iconName: 'analytics',
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              title: Text('View Analytics'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'print',
                color: Theme.of(context).colorScheme.secondary,
                size: 24,
              ),
              title: Text('Print Card'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'backup',
                color: Theme.of(context).colorScheme.tertiary,
                size: 24,
              ),
              title: Text('Backup Card'),
              onTap: () => Navigator.pop(context),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}
