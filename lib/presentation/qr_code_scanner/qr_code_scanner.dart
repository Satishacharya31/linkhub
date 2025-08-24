import 'dart:async';
import 'dart:convert';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/camera_overlay_widget.dart';
import './widgets/manual_input_widget.dart';
import './widgets/permission_request_widget.dart';
import './widgets/scan_result_modal_widget.dart';

class QrCodeScanner extends StatefulWidget {
  const QrCodeScanner({super.key});

  @override
  State<QrCodeScanner> createState() => _QrCodeScannerState();
}

class _QrCodeScannerState extends State<QrCodeScanner>
    with TickerProviderStateMixin {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isScanning = false;
  bool _isFlashlightOn = false;
  bool _showFlashlight = false;
  bool _showManualInput = false;
  bool _showPermissionRequest = false;
  bool _showScanResult = false;
  Map<String, dynamic>? _scannedProfileData;
  String? _lastScannedCode;
  Timer? _scanningTimer;

  late AnimationController _scanAnimationController;
  late Animation<double> _scanAnimation;

  // Mock scan history for demonstration
  final List<Map<String, dynamic>> _scanHistory = [];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkCameraPermissionAndInitialize();
  }

  void _initializeAnimations() {
    _scanAnimationController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    );

    _scanAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scanAnimationController,
      curve: Curves.easeInOut,
    ));

    _scanAnimationController.repeat();
  }

  Future<void> _checkCameraPermissionAndInitialize() async {
    if (kIsWeb) {
      await _initializeCamera();
      return;
    }

    final status = await Permission.camera.status;
    if (status.isGranted) {
      await _initializeCamera();
    } else if (status.isDenied) {
      setState(() {
        _showPermissionRequest = true;
      });
    } else if (status.isPermanentlyDenied) {
      setState(() {
        _showPermissionRequest = true;
      });
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;

    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _showErrorMessage('No cameras available on this device');
        return;
      }

      final camera = kIsWeb
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first)
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first);

      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
          _showPermissionRequest = false;
        });

        await _applyInitialCameraSettings();
        _startScanning();
      }
    } catch (e) {
      _showErrorMessage('Failed to initialize camera: ${e.toString()}');
    }
  }

  Future<void> _applyInitialCameraSettings() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized)
      return;

    try {
      await _cameraController!.setFocusMode(FocusMode.auto);
      if (!kIsWeb) {
        await _cameraController!.setFlashMode(FlashMode.off);
        _checkLightConditions();
      }
    } catch (e) {
      // Silently handle unsupported camera features
    }
  }

  void _checkLightConditions() {
    // Simulate light condition detection
    setState(() {
      _showFlashlight = !kIsWeb;
    });
  }

  void _startScanning() {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
    });

    _scanningTimer = Timer.periodic(Duration(milliseconds: 500), (timer) {
      if (mounted && _isScanning) {
        _simulateQRCodeDetection();
      }
    });
  }

  void _stopScanning() {
    setState(() {
      _isScanning = false;
    });

    _scanningTimer?.cancel();
    _scanningTimer = null;
  }

  void _simulateQRCodeDetection() {
    // Simulate QR code detection with mock data
    if (!_isScanning || _showScanResult || _showManualInput) return;

    // Simulate random detection (1 in 20 chance per scan cycle)
    if (DateTime.now().millisecondsSinceEpoch % 20 == 0) {
      _processScannedCode(_generateMockQRData());
    }
  }

  String _generateMockQRData() {
    final mockProfiles = [
      {
        'type': 'linkhub_profile',
        'version': '1.0',
        'name': 'Sarah Johnson',
        'title': 'Senior Product Manager',
        'company': 'TechCorp Solutions',
        'email': 'sarah.johnson@techcorp.com',
        'phone': '+1 (555) 123-4567',
        'profileImage':
            'https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=400',
        'links': [
          {
            'platform': 'LinkedIn',
            'url': 'https://linkedin.com/in/sarahjohnson'
          },
          {'platform': 'Twitter', 'url': 'https://twitter.com/sarahjohnson'},
        ],
        'bio': 'Passionate about building products that make a difference.',
      },
      {
        'type': 'linkhub_profile',
        'version': '1.0',
        'name': 'Michael Chen',
        'title': 'Full Stack Developer',
        'company': 'StartupXYZ',
        'email': 'michael.chen@startupxyz.com',
        'phone': '+1 (555) 987-6543',
        'profileImage':
            'https://images.pexels.com/photos/1222271/pexels-photo-1222271.jpeg?auto=compress&cs=tinysrgb&w=400',
        'links': [
          {'platform': 'GitHub', 'url': 'https://github.com/michaelchen'},
          {'platform': 'Portfolio', 'url': 'https://michaelchen.dev'},
        ],
        'bio': 'Building the future, one line of code at a time.',
      },
    ];

    final randomProfile = mockProfiles[
        DateTime.now().millisecondsSinceEpoch % mockProfiles.length];
    return jsonEncode(randomProfile);
  }

  void _processScannedCode(String code) {
    if (code == _lastScannedCode) return;

    _lastScannedCode = code;
    _stopScanning();

    try {
      final data = jsonDecode(code);

      if (data is Map<String, dynamic> && data['type'] == 'linkhub_profile') {
        // Add to scan history
        _scanHistory.insert(0, {
          'data': data,
          'timestamp': DateTime.now(),
          'code': code,
        });

        // Trigger haptic feedback
        HapticFeedback.mediumImpact();

        setState(() {
          _scannedProfileData = data;
          _showScanResult = true;
        });
      } else {
        _showErrorMessage(
            'Invalid QR code format. Please scan a LinkHub profile card.');
        _startScanning();
      }
    } catch (e) {
      _showErrorMessage('Unable to process QR code. Please try again.');
      _startScanning();
    }
  }

  Future<void> _toggleFlashlight() async {
    if (kIsWeb || _cameraController == null) return;

    try {
      final newMode = _isFlashlightOn ? FlashMode.off : FlashMode.torch;
      await _cameraController!.setFlashMode(newMode);

      setState(() {
        _isFlashlightOn = !_isFlashlightOn;
      });
    } catch (e) {
      _showErrorMessage('Flashlight not available');
    }
  }

  void _showManualInputModal() {
    _stopScanning();
    setState(() {
      _showManualInput = true;
    });
  }

  void _hideManualInput() {
    setState(() {
      _showManualInput = false;
    });
    _startScanning();
  }

  void _handleManualCodeEntry(String code) {
    _hideManualInput();
    _processScannedCode(code);
  }

  void _hideScanResult() {
    setState(() {
      _showScanResult = false;
      _scannedProfileData = null;
      _lastScannedCode = null;
    });
    _startScanning();
  }

  void _handleAddToContacts() {
    if (_scannedProfileData == null) return;

    // Simulate adding to contacts
    _showSuccessMessage('Contact added successfully!');
    _hideScanResult();
  }

  void _handleSaveCard() {
    if (_scannedProfileData == null) return;

    // Simulate saving card
    _showSuccessMessage('Profile card saved to your vault!');
    _hideScanResult();
  }

  Future<void> _handlePermissionRequest() async {
    final granted = await _requestCameraPermission();
    if (granted) {
      await _initializeCamera();
    } else {
      _showErrorMessage('Camera permission is required to scan QR codes');
    }
  }

  void _openAppSettings() {
    openAppSettings();
  }

  void _hidePermissionRequest() {
    Navigator.of(context).pop();
  }

  void _showErrorMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'error_outline',
              color: Colors.white,
              size: 5.w,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                message,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(4.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
    );
  }

  void _showSuccessMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: Colors.white,
              size: 5.w,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                message,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(4.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scanningTimer?.cancel();
    _scanAnimationController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Camera preview
            if (_isCameraInitialized && _cameraController != null)
              Positioned.fill(
                child: CameraPreview(_cameraController!),
              )
            else
              Positioned.fill(
                child: Container(
                  color: Colors.black,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          'Initializing camera...',
                          style:
                              AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Camera overlay
            if (_isCameraInitialized)
              CameraOverlayWidget(
                isScanning: _isScanning,
                onFlashlightToggle: _toggleFlashlight,
                isFlashlightOn: _isFlashlightOn,
                showFlashlight: _showFlashlight,
              ),

            // Top controls
            Positioned(
              top: 2.h,
              left: 4.w,
              right: 4.w,
              child: Row(
                children: [
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 12.w,
                      height: 12.w,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Center(
                        child: CustomIconWidget(
                          iconName: 'close',
                          color: Colors.white,
                          size: 6.w,
                        ),
                      ),
                    ),
                  ),

                  Spacer(),

                  // Title
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      'QR Scanner',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  Spacer(),

                  SizedBox(width: 12.w),
                ],
              ),
            ),

            // Bottom controls
            Positioned(
              bottom: 8.h,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _showManualInputModal,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'keyboard',
                          color: Colors.white,
                          size: 5.w,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Enter Code Manually',
                          style: AppTheme.lightTheme.textTheme.labelLarge
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Manual input modal
            if (_showManualInput)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.5),
                  child: Column(
                    children: [
                      Spacer(),
                      ManualInputWidget(
                        onCodeEntered: _handleManualCodeEntry,
                        onCancel: _hideManualInput,
                      ),
                    ],
                  ),
                ),
              ),

            // Scan result modal
            if (_showScanResult && _scannedProfileData != null)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.5),
                  child: Column(
                    children: [
                      Spacer(),
                      ScanResultModalWidget(
                        profileData: _scannedProfileData!,
                        onAddToContacts: _handleAddToContacts,
                        onSaveCard: _handleSaveCard,
                        onClose: _hideScanResult,
                      ),
                    ],
                  ),
                ),
              ),

            // Permission request modal
            if (_showPermissionRequest)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.8),
                  child: Column(
                    children: [
                      Spacer(),
                      PermissionRequestWidget(
                        onRequestPermission: _handlePermissionRequest,
                        onOpenSettings: _openAppSettings,
                        onCancel: _hidePermissionRequest,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
