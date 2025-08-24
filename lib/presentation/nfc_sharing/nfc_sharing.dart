import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/bluetooth_fallback_widget.dart';
import './widgets/card_preview_widget.dart';
import './widgets/manual_sharing_widget.dart';
import './widgets/nfc_animation_widget.dart';
import './widgets/permission_handler_widget.dart';
import './widgets/status_indicator_widget.dart';

class NfcSharing extends StatefulWidget {
  const NfcSharing({Key? key}) : super(key: key);

  @override
  State<NfcSharing> createState() => _NfcSharingState();
}

class _NfcSharingState extends State<NfcSharing> with TickerProviderStateMixin {
  String _currentStatus = 'ready';
  String _statusMessage = 'Hold devices back-to-back to share your profile';
  double? _transferProgress;
  bool _isNfcAvailable = true;
  bool _isBluetoothFallbackVisible = false;
  bool _showPermissionHandler = false;
  String _permissionType = '';
  String _permissionMessage = '';

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  // Mock card data
  final Map<String, dynamic> _selectedCard = {
    'id': 1,
    'name': 'Sarah Johnson',
    'title': 'Senior Product Designer',
    'company': 'TechFlow Solutions',
    'email': 'sarah.johnson@techflow.com',
    'phone': '+1 (555) 123-4567',
    'website': 'https://sarahjohnson.design',
    'profileImage':
        'https://images.unsplash.com/photo-1494790108755-2616b612b786?fm=jpg&q=60&w=400&ixlib=rb-4.0.3',
    'bio':
        'Passionate about creating user-centered digital experiences that make a difference.',
    'socialLinks': [
      {
        'platform': 'LinkedIn',
        'url': 'https://linkedin.com/in/sarahjohnson',
        'icon': 'linkedin'
      },
      {
        'platform': 'Dribbble',
        'url': 'https://dribbble.com/sarahjohnson',
        'icon': 'dribbble'
      },
      {
        'platform': 'Twitter',
        'url': 'https://twitter.com/sarahjohnson',
        'icon': 'twitter'
      },
    ],
    'category': 'Work',
    'backgroundColor': '#2563EB',
    'textColor': '#FFFFFF',
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkNfcAvailability();
    _startNfcSharing();
  }

  void _initializeAnimations() {
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    _slideController.forward();
  }

  void _checkNfcAvailability() {
    // Simulate NFC availability check
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        // Mock NFC unavailable scenario for demonstration
        setState(() {
          _isNfcAvailable = false;
          _showPermissionHandler = true;
          _permissionType = 'NFC';
          _permissionMessage =
              'NFC is required for tap-to-share functionality. Please enable NFC in your device settings and ensure it\'s supported.';
        });
      }
    });
  }

  void _startNfcSharing() {
    if (!_isNfcAvailable) return;

    setState(() {
      _currentStatus = 'searching';
      _statusMessage = 'Bring devices close together...';
    });

    // Simulate NFC detection and transfer process
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _simulateNfcTransfer();
      }
    });
  }

  void _simulateNfcTransfer() {
    setState(() {
      _currentStatus = 'connecting';
      _statusMessage = 'Device detected! Establishing connection...';
    });

    HapticFeedback.lightImpact();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _currentStatus = 'transferring';
          _statusMessage = 'Transferring profile data...';
          _transferProgress = 0;
        });
        _animateProgress();
      }
    });
  }

  void _animateProgress() {
    const duration = Duration(milliseconds: 100);
    Timer.periodic(duration, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _transferProgress = (_transferProgress ?? 0) + 5;
      });

      if (_transferProgress! >= 100) {
        timer.cancel();
        _completeTransfer();
      }
    });
  }

  void _completeTransfer() {
    setState(() {
      _currentStatus = 'complete';
      _statusMessage = 'Profile shared successfully!';
      _transferProgress = null;
    });

    HapticFeedback.heavyImpact();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  void _handleBluetoothFallback() {
    setState(() {
      _isBluetoothFallbackVisible = true;
      _showPermissionHandler = false;
    });
  }

  void _handleDeviceSelected() {
    setState(() {
      _currentStatus = 'connecting';
      _statusMessage = 'Connecting via Bluetooth...';
      _isBluetoothFallbackVisible = false;
    });

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _currentStatus = 'transferring';
          _statusMessage = 'Transferring via Bluetooth...';
          _transferProgress = 0;
        });
        _animateProgress();
      }
    });
  }

  void _showQrCode() {
    Navigator.pushNamed(context, '/qr-code-scanner');
  }

  void _sendLink() {
    // Simulate sharing link
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Share link copied to clipboard'),
        backgroundColor: AppTheme.accentLight,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openSettings() {
    // Simulate opening device settings
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Opening device settings...'),
        backgroundColor: AppTheme.lightTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _retryPermission() {
    setState(() {
      _showPermissionHandler = false;
    });
    _checkNfcAvailability();
  }

  void _handleCancel() {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.5),
      body: GestureDetector(
        onTap: _handleCancel,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          child: SlideTransition(
            position: _slideAnimation,
            child: DraggableScrollableSheet(
              initialChildSize: 0.85,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Handle bar
                      Container(
                        width: 12.w,
                        height: 0.5.h,
                        margin: EdgeInsets.symmetric(vertical: 2.h),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.outline
                              .withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),

                      // Header with cancel button
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Row(
                          children: [
                            Text(
                              'Share Profile',
                              style: AppTheme.lightTheme.textTheme.headlineSmall
                                  ?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: _handleCancel,
                              child: Text(
                                'Cancel',
                                style: AppTheme.lightTheme.textTheme.titleMedium
                                    ?.copyWith(
                                  color: AppTheme.lightTheme.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: SingleChildScrollView(
                          controller: scrollController,
                          padding: EdgeInsets.symmetric(horizontal: 2.w),
                          child: Column(
                            children: [
                              SizedBox(height: 2.h),

                              // Card preview
                              CardPreviewWidget(cardData: _selectedCard),

                              SizedBox(height: 3.h),

                              // Status indicator
                              StatusIndicatorWidget(
                                status: _currentStatus,
                                message: _statusMessage,
                                progress: _transferProgress,
                              ),

                              SizedBox(height: 3.h),

                              // NFC Animation (only show if NFC available and no permission issues)
                              if (!_showPermissionHandler &&
                                  _isNfcAvailable) ...[
                                NfcAnimationWidget(
                                  status: _currentStatus,
                                  isActive: _currentStatus != 'complete' &&
                                      _currentStatus != 'error',
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  _currentStatus == 'ready'
                                      ? 'Hold devices back-to-back'
                                      : _currentStatus == 'searching'
                                          ? 'Keep devices close (within 4cm)'
                                          : _currentStatus == 'connecting'
                                              ? 'Maintaining connection...'
                                              : _currentStatus == 'transferring'
                                                  ? 'Please don\'t move devices'
                                                  : 'Transfer completed successfully!',
                                  style: AppTheme.lightTheme.textTheme.bodyLarge
                                      ?.copyWith(
                                    color: AppTheme.lightTheme.colorScheme
                                        .onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 4.h),
                              ],

                              // Permission handler
                              if (_showPermissionHandler)
                                PermissionHandlerWidget(
                                  permissionType: _permissionType,
                                  message: _permissionMessage,
                                  onOpenSettings: _openSettings,
                                  onRetry: _retryPermission,
                                ),

                              // Bluetooth fallback
                              if (!_showPermissionHandler)
                                BluetoothFallbackWidget(
                                  onDeviceSelected: _handleDeviceSelected,
                                  isVisible: _isBluetoothFallbackVisible ||
                                      !_isNfcAvailable,
                                ),

                              SizedBox(height: 2.h),

                              // Manual sharing options
                              if (!_showPermissionHandler)
                                ManualSharingWidget(
                                  onShowQrCode: _showQrCode,
                                  onSendLink: _sendLink,
                                ),

                              SizedBox(height: 4.h),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
