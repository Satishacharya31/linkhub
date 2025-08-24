import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/backup_restore_widget.dart';
import './widgets/permission_status_widget.dart';
import './widgets/settings_item_widget.dart';
import './widgets/settings_section_widget.dart';
import './widgets/settings_toggle_widget.dart';

class Settings extends StatefulWidget {
  const Settings({Key? key}) : super(key: key);

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> with TickerProviderStateMixin {
  late TabController _tabController;
  final LocalAuthentication _localAuth = LocalAuthentication();

  // Settings state
  bool _biometricEnabled = false;
  bool _darkModeEnabled = false;
  bool _dataEncryptionEnabled = true;
  int _autoLockTimer = 300; // 5 minutes

  // Permission states
  bool _cameraPermission = false;
  bool _nfcPermission = false;
  bool _bluetoothPermission = false;
  bool _contactsPermission = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 1, vsync: this);
    _loadSettings();
    _checkPermissions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _biometricEnabled = prefs.getBool('biometric_enabled') ?? false;
      _darkModeEnabled = prefs.getBool('dark_mode_enabled') ?? false;
      _dataEncryptionEnabled = prefs.getBool('data_encryption_enabled') ?? true;
      _autoLockTimer = prefs.getInt('auto_lock_timer') ?? 300;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', _biometricEnabled);
    await prefs.setBool('dark_mode_enabled', _darkModeEnabled);
    await prefs.setBool('data_encryption_enabled', _dataEncryptionEnabled);
    await prefs.setInt('auto_lock_timer', _autoLockTimer);
  }

  Future<void> _checkPermissions() async {
    final cameraStatus = await Permission.camera.status;
    final bluetoothStatus = await Permission.bluetooth.status;
    final contactsStatus = await Permission.contacts.status;

    setState(() {
      _cameraPermission = cameraStatus.isGranted;
      _nfcPermission =
          true; // NFC doesn't require explicit permission on most devices
      _bluetoothPermission = bluetoothStatus.isGranted;
      _contactsPermission = contactsStatus.isGranted;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      try {
        final isAvailable = await _localAuth.canCheckBiometrics;
        if (!isAvailable) {
          _showErrorSnackBar('Biometric authentication not available');
          return;
        }

        final isAuthenticated = await _localAuth.authenticate(
          localizedReason: 'Enable biometric authentication for LinkHub',
          options: const AuthenticationOptions(
            biometricOnly: true,
            stickyAuth: true,
          ),
        );

        if (isAuthenticated) {
          setState(() => _biometricEnabled = true);
          await _saveSettings();
          _showSuccessSnackBar('Biometric authentication enabled');
        }
      } catch (e) {
        _showErrorSnackBar('Failed to enable biometric authentication');
      }
    } else {
      setState(() => _biometricEnabled = false);
      await _saveSettings();
      _showSuccessSnackBar('Biometric authentication disabled');
    }
  }

  Future<void> _changePIN() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => _PINChangeDialog(),
    );

    if (result != null) {
      _showSuccessSnackBar('PIN changed successfully');
    }
  }

  Future<void> _selectAutoLockTimer() async {
    final options = [
      {'value': 60, 'label': '1 minute'},
      {'value': 300, 'label': '5 minutes'},
      {'value': 600, 'label': '10 minutes'},
      {'value': 1800, 'label': '30 minutes'},
      {'value': 3600, 'label': '1 hour'},
    ];

    final selected = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Auto-lock Timer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options
              .map((option) => RadioListTile<int>(
                    title: Text(option['label'] as String),
                    value: option['value'] as int,
                    groupValue: _autoLockTimer,
                    onChanged: (value) => Navigator.pop(context, value),
                  ))
              .toList(),
        ),
      ),
    );

    if (selected != null) {
      setState(() => _autoLockTimer = selected);
      await _saveSettings();
    }
  }

  Future<void> _openPermissionSettings(String permissionType) async {
    await openAppSettings();
    // Refresh permissions after returning from settings
    Future.delayed(const Duration(seconds: 1), _checkPermissions);
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear All Data'),
        content: Text(
          'This will permanently delete all your cards, settings, and data. This action cannot be undone.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: Text('Clear Data'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Require biometric confirmation for critical action
      if (_biometricEnabled) {
        try {
          final isAuthenticated = await _localAuth.authenticate(
            localizedReason: 'Confirm data deletion',
            options: const AuthenticationOptions(
              biometricOnly: true,
              stickyAuth: true,
            ),
          );

          if (!isAuthenticated) return;
        } catch (e) {
          _showErrorSnackBar('Authentication required to clear data');
          return;
        }
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      _showSuccessSnackBar('All data cleared successfully');
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
      ),
    );
  }

  String _getAutoLockLabel() {
    switch (_autoLockTimer) {
      case 60:
        return '1 minute';
      case 300:
        return '5 minutes';
      case 600:
        return '10 minutes';
      case 1800:
        return '30 minutes';
      case 3600:
        return '1 hour';
      default:
        return '5 minutes';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Settings'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Settings'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: 2.h),
            child: Column(
              children: [
                // Security Section
                SettingsSectionWidget(
                  title: 'Security',
                  children: [
                    SettingsToggleWidget(
                      iconName: 'fingerprint',
                      title: 'Biometric Authentication',
                      subtitle: 'Use fingerprint or face recognition',
                      value: _biometricEnabled,
                      onChanged: _toggleBiometric,
                    ),
                    SettingsItemWidget(
                      iconName: 'lock',
                      title: 'Change PIN',
                      subtitle: 'Update your security PIN',
                      onTap: _changePIN,
                    ),
                    SettingsItemWidget(
                      iconName: 'timer',
                      title: 'Auto-lock Timer',
                      subtitle: _getAutoLockLabel(),
                      onTap: _selectAutoLockTimer,
                      showDivider: false,
                    ),
                  ],
                ),

                // Theme Section
                SettingsSectionWidget(
                  title: 'Theme',
                  children: [
                    SettingsToggleWidget(
                      iconName: 'dark_mode',
                      title: 'Dark Mode',
                      subtitle: 'Switch to dark theme',
                      value: _darkModeEnabled,
                      onChanged: (value) {
                        setState(() => _darkModeEnabled = value);
                        _saveSettings();
                      },
                      showDivider: false,
                    ),
                  ],
                ),

                // Privacy Section
                SettingsSectionWidget(
                  title: 'Privacy',
                  children: [
                    SettingsItemWidget(
                      iconName: 'security',
                      title: 'Data Encryption',
                      subtitle: _dataEncryptionEnabled ? 'Enabled' : 'Disabled',
                      trailing: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 3.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.tertiary
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'Active',
                          style: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.tertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const BackupRestoreWidget(),
                    SettingsItemWidget(
                      iconName: 'delete_forever',
                      title: 'Clear All Data',
                      subtitle: 'Permanently delete all cards and settings',
                      onTap: _clearAllData,
                      showDivider: false,
                    ),
                  ],
                ),

                // Permissions Section
                SettingsSectionWidget(
                  title: 'Permissions',
                  children: [
                    PermissionStatusWidget(
                      iconName: 'camera_alt',
                      title: 'Camera',
                      subtitle: 'For QR code scanning and profile pictures',
                      isGranted: _cameraPermission,
                      onTap: () => _openPermissionSettings('camera'),
                    ),
                    PermissionStatusWidget(
                      iconName: 'nfc',
                      title: 'NFC',
                      subtitle: 'For tap-to-share functionality',
                      isGranted: _nfcPermission,
                      onTap: () => _openPermissionSettings('nfc'),
                    ),
                    PermissionStatusWidget(
                      iconName: 'bluetooth',
                      title: 'Bluetooth',
                      subtitle: 'For fallback sharing method',
                      isGranted: _bluetoothPermission,
                      onTap: () => _openPermissionSettings('bluetooth'),
                    ),
                    PermissionStatusWidget(
                      iconName: 'contacts',
                      title: 'Contacts',
                      subtitle: 'For vCard export integration',
                      isGranted: _contactsPermission,
                      onTap: () => _openPermissionSettings('contacts'),
                      showDivider: false,
                    ),
                  ],
                ),

                // About Section
                SettingsSectionWidget(
                  title: 'About',
                  children: [
                    SettingsItemWidget(
                      iconName: 'info',
                      title: 'App Version',
                      subtitle: '1.0.0 (Build 1)',
                    ),
                    SettingsItemWidget(
                      iconName: 'privacy_tip',
                      title: 'Privacy Policy',
                      onTap: () => _showInfoDialog('Privacy Policy',
                          'Your privacy is important to us. LinkHub stores all data locally on your device and never transmits personal information to external servers.'),
                    ),
                    SettingsItemWidget(
                      iconName: 'description',
                      title: 'Terms of Service',
                      onTap: () => _showInfoDialog('Terms of Service',
                          'By using LinkHub, you agree to use the app responsibly and in accordance with applicable laws and regulations.'),
                    ),
                    SettingsItemWidget(
                      iconName: 'support',
                      title: 'Contact Support',
                      subtitle: 'Get help and report issues',
                      onTap: () => _contactSupport(),
                      showDivider: false,
                    ),
                  ],
                ),

                SizedBox(height: 4.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _contactSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contact Support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Need help? Contact our support team:'),
            SizedBox(height: 2.h),
            Text('Email: support@linkhub.app'),
            Text('Response time: 24-48 hours'),
            SizedBox(height: 2.h),
            Text(
              'Device Info:',
              style: AppTheme.lightTheme.textTheme.titleSmall,
            ),
            Text('App Version: 1.0.0'),
            Text('Platform: ${Theme.of(context).platform.name}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSuccessSnackBar('Support email copied to clipboard');
              Clipboard.setData(
                  const ClipboardData(text: 'support@linkhub.app'));
            },
            child: Text('Copy Email'),
          ),
        ],
      ),
    );
  }
}

class _PINChangeDialog extends StatefulWidget {
  @override
  State<_PINChangeDialog> createState() => _PINChangeDialogState();
}

class _PINChangeDialogState extends State<_PINChangeDialog> {
  final _currentPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  bool _obscureCurrentPin = true;
  bool _obscureNewPin = true;
  bool _obscureConfirmPin = true;

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  void _changePIN() {
    if (_currentPinController.text != '1234') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Current PIN is incorrect'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
        ),
      );
      return;
    }

    if (_newPinController.text.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PIN must be at least 4 digits'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
        ),
      );
      return;
    }

    if (_newPinController.text != _confirmPinController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PINs do not match'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
        ),
      );
      return;
    }

    Navigator.pop(context, _newPinController.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Change PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _currentPinController,
            obscureText: _obscureCurrentPin,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Current PIN',
              suffixIcon: IconButton(
                icon: CustomIconWidget(
                  iconName:
                      _obscureCurrentPin ? 'visibility' : 'visibility_off',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
                onPressed: () =>
                    setState(() => _obscureCurrentPin = !_obscureCurrentPin),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          TextField(
            controller: _newPinController,
            obscureText: _obscureNewPin,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'New PIN',
              suffixIcon: IconButton(
                icon: CustomIconWidget(
                  iconName: _obscureNewPin ? 'visibility' : 'visibility_off',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
                onPressed: () =>
                    setState(() => _obscureNewPin = !_obscureNewPin),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          TextField(
            controller: _confirmPinController,
            obscureText: _obscureConfirmPin,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Confirm New PIN',
              suffixIcon: IconButton(
                icon: CustomIconWidget(
                  iconName:
                      _obscureConfirmPin ? 'visibility' : 'visibility_off',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirmPin = !_obscureConfirmPin),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            'Current PIN for demo: 1234',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _changePIN,
          child: Text('Change PIN'),
        ),
      ],
    );
  }
}
