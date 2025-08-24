import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CameraOverlayWidget extends StatelessWidget {
  final bool isScanning;
  final VoidCallback? onFlashlightToggle;
  final bool isFlashlightOn;
  final bool showFlashlight;

  const CameraOverlayWidget({
    super.key,
    required this.isScanning,
    this.onFlashlightToggle,
    this.isFlashlightOn = false,
    this.showFlashlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          // Dark overlay with cutout
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black.withValues(alpha: 0.6),
          ),

          // Scan area cutout
          Center(
            child: Container(
              width: 70.w,
              height: 70.w,
              decoration: BoxDecoration(
                border: Border.all(
                  color: isScanning
                      ? AppTheme.lightTheme.colorScheme.tertiary
                      : AppTheme.lightTheme.colorScheme.primary,
                  width: 3.0,
                ),
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13.0),
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),
          ),

          // Corner guides
          Center(
            child: SizedBox(
              width: 70.w,
              height: 70.w,
              child: Stack(
                children: [
                  // Top-left corner
                  Positioned(
                    top: -2,
                    left: -2,
                    child: Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: AppTheme.lightTheme.colorScheme.tertiary,
                            width: 4.0,
                          ),
                          left: BorderSide(
                            color: AppTheme.lightTheme.colorScheme.tertiary,
                            width: 4.0,
                          ),
                        ),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16.0),
                        ),
                      ),
                    ),
                  ),

                  // Top-right corner
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: AppTheme.lightTheme.colorScheme.tertiary,
                            width: 4.0,
                          ),
                          right: BorderSide(
                            color: AppTheme.lightTheme.colorScheme.tertiary,
                            width: 4.0,
                          ),
                        ),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(16.0),
                        ),
                      ),
                    ),
                  ),

                  // Bottom-left corner
                  Positioned(
                    bottom: -2,
                    left: -2,
                    child: Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppTheme.lightTheme.colorScheme.tertiary,
                            width: 4.0,
                          ),
                          left: BorderSide(
                            color: AppTheme.lightTheme.colorScheme.tertiary,
                            width: 4.0,
                          ),
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(16.0),
                        ),
                      ),
                    ),
                  ),

                  // Bottom-right corner
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppTheme.lightTheme.colorScheme.tertiary,
                            width: 4.0,
                          ),
                          right: BorderSide(
                            color: AppTheme.lightTheme.colorScheme.tertiary,
                            width: 4.0,
                          ),
                        ),
                        borderRadius: BorderRadius.only(
                          bottomRight: Radius.circular(16.0),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Scanning animation line
          if (isScanning)
            Center(
              child: Container(
                width: 70.w,
                height: 70.w,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 1500),
                  curve: Curves.easeInOut,
                  child: Container(
                    width: double.infinity,
                    height: 2.0,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppTheme.lightTheme.colorScheme.tertiary,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Instruction text
          Positioned(
            top: 25.h,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Text(
                  'Point camera at QR code',
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),

          // Flashlight toggle
          if (showFlashlight)
            Positioned(
              top: 35.h,
              right: 8.w,
              child: GestureDetector(
                onTap: onFlashlightToggle,
                child: Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: isFlashlightOn
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: isFlashlightOn ? 'flash_on' : 'flash_off',
                      color: Colors.white,
                      size: 6.w,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
