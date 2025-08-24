import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class QuickShareWidget extends StatelessWidget {
  final VoidCallback? onNfcTap;
  final VoidCallback? onQrTap;
  final VoidCallback? onBluetoothTap;

  const QuickShareWidget({
    Key? key,
    this.onNfcTap,
    this.onQrTap,
    this.onBluetoothTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'flash_on',
                color: Theme.of(context).colorScheme.tertiary,
                size: 5.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'Quick Share Options',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _QuickShareButton(
                  iconName: 'nfc',
                  label: 'NFC',
                  subtitle: 'Tap to share',
                  color: Theme.of(context).colorScheme.primary,
                  onTap: onNfcTap,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _QuickShareButton(
                  iconName: 'qr_code',
                  label: 'QR Code',
                  subtitle: 'Show QR',
                  color: Theme.of(context).colorScheme.tertiary,
                  onTap: onQrTap,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _QuickShareButton(
                  iconName: 'bluetooth',
                  label: 'Bluetooth',
                  subtitle: 'Wireless',
                  color: Theme.of(context).colorScheme.secondary,
                  onTap: onBluetoothTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickShareButton extends StatefulWidget {
  final String iconName;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const _QuickShareButton({
    Key? key,
    required this.iconName,
    required this.label,
    required this.subtitle,
    required this.color,
    this.onTap,
  }) : super(key: key);

  @override
  State<_QuickShareButton> createState() => _QuickShareButtonState();
}

class _QuickShareButtonState extends State<_QuickShareButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.color.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: CustomIconWidget(
                      iconName: widget.iconName,
                      color: widget.color,
                      size: 6.w,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    widget.label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    widget.subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
