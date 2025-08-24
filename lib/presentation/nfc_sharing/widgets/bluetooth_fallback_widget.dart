import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class BluetoothFallbackWidget extends StatefulWidget {
  final VoidCallback onDeviceSelected;
  final bool isVisible;

  const BluetoothFallbackWidget({
    Key? key,
    required this.onDeviceSelected,
    required this.isVisible,
  }) : super(key: key);

  @override
  State<BluetoothFallbackWidget> createState() =>
      _BluetoothFallbackWidgetState();
}

class _BluetoothFallbackWidgetState extends State<BluetoothFallbackWidget> {
  bool _isScanning = false;

  final List<Map<String, dynamic>> _discoveredDevices = [
    {
      'name': 'iPhone 15 Pro',
      'id': 'device_001',
      'rssi': -45,
      'type': 'phone',
    },
    {
      'name': 'Samsung Galaxy S24',
      'id': 'device_002',
      'rssi': -52,
      'type': 'phone',
    },
    {
      'name': 'MacBook Pro',
      'id': 'device_003',
      'rssi': -38,
      'type': 'laptop',
    },
  ];

  void _startScanning() {
    setState(() {
      _isScanning = true;
    });

    // Simulate device discovery
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    });
  }

  String _getDeviceIcon(String type) {
    switch (type) {
      case 'phone':
        return 'smartphone';
      case 'laptop':
        return 'laptop';
      case 'tablet':
        return 'tablet';
      default:
        return 'bluetooth';
    }
  }

  int _getSignalStrength(int rssi) {
    if (rssi > -50) return 3;
    if (rssi > -60) return 2;
    if (rssi > -70) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    return Container(
      width: 90.w,
      margin: EdgeInsets.symmetric(vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'bluetooth',
                color: AppTheme.lightTheme.primaryColor,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'Bluetooth Sharing',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (_isScanning)
                SizedBox(
                  width: 5.w,
                  height: 5.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.lightTheme.primaryColor,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            'NFC not available. Select a nearby device to share via Bluetooth:',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 2.h),
          if (_discoveredDevices.isNotEmpty) ...[
            ...(_discoveredDevices.map((device) => Container(
                  margin: EdgeInsets.only(bottom: 1.h),
                  child: ListTile(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                    leading: Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.primaryColor
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: CustomIconWidget(
                          iconName: _getDeviceIcon(device['type'] as String),
                          color: AppTheme.lightTheme.primaryColor,
                          size: 20,
                        ),
                      ),
                    ),
                    title: Text(
                      device['name'] as String,
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        ...List.generate(
                            4,
                            (index) => Container(
                                  width: 1.w,
                                  height: 2.h,
                                  margin: EdgeInsets.only(right: 0.5.w),
                                  decoration: BoxDecoration(
                                    color: index <=
                                            _getSignalStrength(
                                                device['rssi'] as int)
                                        ? AppTheme.accentLight
                                        : AppTheme
                                            .lightTheme.colorScheme.outline
                                            .withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(1),
                                  ),
                                )),
                        SizedBox(width: 2.w),
                        Text(
                          'Signal: ${_getSignalStrength(device['rssi'] as int) + 1}/4',
                          style: AppTheme.lightTheme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    trailing: CustomIconWidget(
                      iconName: 'arrow_forward_ios',
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 16,
                    ),
                    onTap: () {
                      widget.onDeviceSelected();
                    },
                  ),
                ))),
          ] else ...[
            Center(
              child: Column(
                children: [
                  CustomIconWidget(
                    iconName: 'bluetooth_searching',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 32,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'No devices found',
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 2.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isScanning ? null : _startScanning,
              icon: CustomIconWidget(
                iconName: _isScanning ? 'hourglass_empty' : 'refresh',
                color: _isScanning
                    ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    : AppTheme.lightTheme.primaryColor,
                size: 18,
              ),
              label: Text(_isScanning ? 'Scanning...' : 'Scan for Devices'),
            ),
          ),
        ],
      ),
    );
  }
}
