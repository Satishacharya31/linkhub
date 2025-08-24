import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NumericKeypadWidget extends StatelessWidget {
  final Function(String) onKeyPressed;
  final VoidCallback? onBackspace;
  final bool isEnabled;

  const NumericKeypadWidget({
    Key? key,
    required this.onKeyPressed,
    this.onBackspace,
    this.isEnabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        children: [
          _buildKeypadRow(['1', '2', '3']),
          SizedBox(height: 2.h),
          _buildKeypadRow(['4', '5', '6']),
          SizedBox(height: 2.h),
          _buildKeypadRow(['7', '8', '9']),
          SizedBox(height: 2.h),
          _buildKeypadRow(['', '0', 'backspace']),
        ],
      ),
    );
  }

  Widget _buildKeypadRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((key) => _buildKeypadButton(key)).toList(),
    );
  }

  Widget _buildKeypadButton(String key) {
    if (key.isEmpty) {
      return SizedBox(width: 20.w, height: 8.h);
    }

    return GestureDetector(
      onTap: isEnabled
          ? () {
              HapticFeedback.lightImpact();
              if (key == 'backspace') {
                onBackspace?.call();
              } else {
                onKeyPressed(key);
              }
            }
          : null,
      child: Container(
        width: 20.w,
        height: 8.h,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isEnabled
              ? AppTheme.lightTheme.colorScheme.surface
              : AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5),
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: AppTheme.lightTheme.colorScheme.shadow,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: key == 'backspace'
              ? CustomIconWidget(
                  iconName: 'backspace',
                  color: isEnabled
                      ? AppTheme.lightTheme.colorScheme.onSurface
                      : AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.5),
                  size: 24,
                )
              : Text(
                  key,
                  style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                    color: isEnabled
                        ? AppTheme.lightTheme.colorScheme.onSurface
                        : AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
        ),
      ),
    );
  }
}
