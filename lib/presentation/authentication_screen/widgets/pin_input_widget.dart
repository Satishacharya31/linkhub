import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PinInputWidget extends StatelessWidget {
  final String pin;
  final int maxLength;
  final VoidCallback? onClear;

  const PinInputWidget({
    Key? key,
    required this.pin,
    this.maxLength = 6,
    this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      child: Column(
        children: [
          Text(
            'Enter PIN',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.7),
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(maxLength, (index) {
              return Container(
                width: 12.w,
                height: 6.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index < pin.length
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                  border: Border.all(
                    color: index < pin.length
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.outline
                            .withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: index < pin.length
                    ? Center(
                        child: CustomIconWidget(
                          iconName: 'circle',
                          color: Colors.white,
                          size: 8,
                        ),
                      )
                    : null,
              );
            }),
          ),
          if (pin.isNotEmpty) ...[
            SizedBox(height: 2.h),
            GestureDetector(
              onTap: onClear,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                child: Text(
                  'Clear',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
