import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class StatusIndicatorWidget extends StatelessWidget {
  final String status;
  final String message;
  final double? progress;

  const StatusIndicatorWidget({
    Key? key,
    required this.status,
    required this.message,
    this.progress,
  }) : super(key: key);

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'ready':
        return AppTheme.lightTheme.primaryColor;
      case 'searching':
        return AppTheme.lightTheme.colorScheme.secondary;
      case 'connecting':
        return AppTheme.warningLight;
      case 'transferring':
        return AppTheme.lightTheme.primaryColor;
      case 'complete':
        return AppTheme.accentLight;
      case 'error':
        return AppTheme.errorLight;
      default:
        return AppTheme.lightTheme.colorScheme.secondary;
    }
  }

  String _getStatusText() {
    switch (status.toLowerCase()) {
      case 'ready':
        return 'Ready to Share';
      case 'searching':
        return 'Searching for devices...';
      case 'connecting':
        return 'Connecting...';
      case 'transferring':
        return 'Transferring data...';
      case 'complete':
        return 'Transfer Complete!';
      case 'error':
        return 'Transfer Failed';
      default:
        return 'Ready to Share';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getStatusColor().withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.shadowColor,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 3.w,
                height: 3.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _getStatusColor(),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  _getStatusText(),
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    color: _getStatusColor(),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (message.isNotEmpty) ...[
            SizedBox(height: 1.h),
            Text(
              message,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (progress != null && status.toLowerCase() == 'transferring') ...[
            SizedBox(height: 2.h),
            Column(
              children: [
                LinearProgressIndicator(
                  value: progress! / 100,
                  backgroundColor: _getStatusColor().withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor()),
                ),
                SizedBox(height: 1.h),
                Text(
                  '${progress!.toInt()}% Complete',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
