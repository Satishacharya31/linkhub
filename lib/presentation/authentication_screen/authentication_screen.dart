import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/biometric_button_widget.dart';
import './widgets/forgot_pin_widget.dart';
import './widgets/lockout_timer_widget.dart';
import './widgets/numeric_keypad_widget.dart';
import './widgets/pin_input_widget.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({Key? key}) : super(key: key);

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen>
    with TickerProviderStateMixin {
  String _pin = '';
  int _failedAttempts = 0;
  bool _isLocked = false;
  int _lockoutSeconds = 30;
  Timer? _lockoutTimer;
  bool _isLoading = false;
  bool _biometricEnabled = true;
  bool _isBiometricLoading = false;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  // Mock PIN for demonstration - in real app this would be securely stored
  final String _correctPin = '123456';

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadBiometricPreference();
  }

  void _initializeAnimations() {
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(
      begin: 0.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    ));
  }

  void _loadBiometricPreference() {
    // In real app, load from secure storage
    setState(() {
      _biometricEnabled = true;
    });
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _onKeyPressed(String key) {
    if (_isLocked || _isLoading || _pin.length >= 6) return;

    setState(() {
      _pin += key;
    });

    if (_pin.length == 6) {
      _verifyPin();
    }
  }

  void _onBackspace() {
    if (_isLocked || _isLoading || _pin.isEmpty) return;

    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  void _clearPin() {
    if (_isLocked || _isLoading) return;

    setState(() {
      _pin = '';
    });
  }

  Future<void> _verifyPin() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate verification delay
    await Future.delayed(const Duration(milliseconds: 800));

    if (_pin == _correctPin) {
      _onAuthenticationSuccess();
    } else {
      _onAuthenticationFailed();
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _onAuthenticationSuccess() {
    HapticFeedback.heavyImpact();

    // Reset failed attempts
    setState(() {
      _failedAttempts = 0;
      _pin = '';
    });

    // Navigate to card vault (main app)
    Navigator.pushReplacementNamed(context, '/card-creation');
  }

  void _onAuthenticationFailed() {
    HapticFeedback.heavyImpact();

    setState(() {
      _failedAttempts++;
      _pin = '';
    });

    // Trigger shake animation
    _shakeController.forward().then((_) {
      _shakeController.reverse();
    });

    if (_failedAttempts >= 3) {
      _startLockout();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Incorrect PIN. ${3 - _failedAttempts} attempts remaining.',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
            ),
          ),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _startLockout() {
    setState(() {
      _isLocked = true;
      _lockoutSeconds = 30;
    });

    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _lockoutSeconds--;
      });

      if (_lockoutSeconds <= 0) {
        _endLockout();
      }
    });
  }

  void _endLockout() {
    _lockoutTimer?.cancel();
    setState(() {
      _isLocked = false;
      _failedAttempts = 0;
      _lockoutSeconds = 30;
    });
  }

  Future<void> _authenticateWithBiometric() async {
    if (!_biometricEnabled || _isBiometricLoading) return;

    setState(() {
      _isBiometricLoading = true;
    });

    try {
      // Simulate biometric authentication
      await Future.delayed(const Duration(milliseconds: 1500));

      // Mock successful biometric authentication
      final bool isAuthenticated = true; // In real app, use local_auth package

      if (isAuthenticated) {
        _onAuthenticationSuccess();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Biometric authentication failed. Please try again.',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Biometric authentication unavailable.',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
            ),
          ),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() {
        _isBiometricLoading = false;
      });
    }
  }

  void _onForgotPin() {
    ForgotPinWidget.showForgotPinDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Exit app when back button is pressed for security
        SystemNavigator.pop();
        return false;
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            child: SizedBox(
              height: 100.h - MediaQuery.of(context).padding.top,
              child: Column(
                children: [
                  // App Logo and Title
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 6.h),
                    child: Column(
                      children: [
                        Container(
                          width: 20.w,
                          height: 20.w,
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.lightTheme.colorScheme.primary
                                    .withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: CustomIconWidget(
                              iconName: 'link',
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'LinkHub',
                          style: AppTheme.lightTheme.textTheme.headlineMedium
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          'Secure Access',
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Main Content Area
                  Expanded(
                    child: _isLocked
                        ? LockoutTimerWidget(
                            remainingSeconds: _lockoutSeconds,
                            onTimerComplete: _endLockout,
                          )
                        : Column(
                            children: [
                              // PIN Input Display
                              AnimatedBuilder(
                                animation: _shakeAnimation,
                                builder: (context, child) {
                                  return Transform.translate(
                                    offset: Offset(_shakeAnimation.value, 0),
                                    child: PinInputWidget(
                                      pin: _pin,
                                      maxLength: 6,
                                      onClear: _clearPin,
                                    ),
                                  );
                                },
                              ),

                              SizedBox(height: 4.h),

                              // Biometric Authentication Button
                              if (_biometricEnabled && !_isLoading)
                                BiometricButtonWidget(
                                  onPressed: _authenticateWithBiometric,
                                  isEnabled: !_isLocked && !_isLoading,
                                  isLoading: _isBiometricLoading,
                                ),

                              SizedBox(height: 4.h),

                              // Numeric Keypad
                              Expanded(
                                child: NumericKeypadWidget(
                                  onKeyPressed: _onKeyPressed,
                                  onBackspace: _onBackspace,
                                  isEnabled: !_isLocked && !_isLoading,
                                ),
                              ),

                              // Loading Indicator
                              if (_isLoading)
                                Container(
                                  padding: EdgeInsets.symmetric(vertical: 2.h),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            AppTheme
                                                .lightTheme.colorScheme.primary,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 3.w),
                                      Text(
                                        'Verifying...',
                                        style: AppTheme
                                            .lightTheme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: AppTheme
                                              .lightTheme.colorScheme.onSurface
                                              .withValues(alpha: 0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              // Forgot PIN Option
                              ForgotPinWidget(
                                onForgotPin: _onForgotPin,
                                isVisible: _failedAttempts >= 3 && !_isLocked,
                              ),

                              SizedBox(height: 2.h),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}