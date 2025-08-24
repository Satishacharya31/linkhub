import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PermissionHandlerWidget extends StatelessWidget {
  final String permissionType;
  final String message;
  final VoidCallback onOpenSettings;
  final VoidCallback onRetry;

  const PermissionHandlerWidget({
    Key? key,
    required this.permissionType,
    required this.message,
    required this.onOpenSettings,
    required this.onRetry,
  }) : super(key: key);

  String _getPermissionIcon() {
    switch (permissionType.toLowerCase()) {
      case 'nfc':
        return 'nfc';
      case 'bluetooth':
        return 'bluetooth';
      case 'location':
        return 'location_on';
      default:
        return 'settings';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.warningLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.warningLight.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 15.w,
            height: 15.w,
            decoration: BoxDecoration(
              color: AppTheme.warningLight.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: _getPermissionIcon(),
                color: AppTheme.warningLight,
                size: 28,
              ),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            '${permissionType.toUpperCase()} Permission Required',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.warningLight,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 1.h),
          Text(
            message,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: CustomIconWidget(
                    iconName: 'refresh',
                    color: AppTheme.lightTheme.primaryColor,
                    size: 18,
                  ),
                  label: const Text('Retry'),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onOpenSettings,
                  icon: CustomIconWidget(
                    iconName: 'settings',
                    color: Colors.white,
                    size: 18,
                  ),
                  label: const Text('Settings'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
