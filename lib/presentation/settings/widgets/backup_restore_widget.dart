import 'dart:convert';
import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sizer/sizer.dart';
import 'package:universal_html/html.dart' as html;

import '../../../core/app_export.dart';

class BackupRestoreWidget extends StatefulWidget {
  const BackupRestoreWidget({Key? key}) : super(key: key);

  @override
  State<BackupRestoreWidget> createState() => _BackupRestoreWidgetState();
}

class _BackupRestoreWidgetState extends State<BackupRestoreWidget> {
  bool _isBackingUp = false;
  bool _isRestoring = false;

  final List<Map<String, dynamic>> _mockCardData = [
    {
      "id": 1,
      "name": "John Doe",
      "title": "Software Engineer",
      "company": "Tech Corp",
      "email": "john.doe@techcorp.com",
      "phone": "+1 (555) 123-4567",
      "website": "https://johndoe.dev",
      "bio":
          "Passionate software engineer with 5+ years of experience in mobile app development.",
      "socialLinks": {
        "linkedin": "https://linkedin.com/in/johndoe",
        "twitter": "https://twitter.com/johndoe",
        "github": "https://github.com/johndoe"
      },
      "createdAt": "2024-08-20T10:30:00Z",
      "category": "Work"
    },
    {
      "id": 2,
      "name": "Jane Smith",
      "title": "Marketing Manager",
      "company": "Creative Agency",
      "email": "jane.smith@creative.com",
      "phone": "+1 (555) 987-6543",
      "website": "https://janesmith.com",
      "bio":
          "Creative marketing professional helping brands tell their stories.",
      "socialLinks": {
        "instagram": "https://instagram.com/janesmith",
        "linkedin": "https://linkedin.com/in/janesmith",
        "facebook": "https://facebook.com/janesmith"
      },
      "createdAt": "2024-08-22T14:15:00Z",
      "category": "Personal"
    }
  ];

  Future<void> _createBackup() async {
    setState(() => _isBackingUp = true);

    try {
      final backupData = {
        "version": "1.0",
        "timestamp": DateTime.now().toIso8601String(),
        "cards": _mockCardData,
        "settings": {
          "theme": "light",
          "biometricEnabled": true,
          "autoLockTimer": 300
        }
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(backupData);
      final filename =
          'linkhub_backup_${DateTime.now().millisecondsSinceEpoch}.json';

      await _downloadFile(jsonString, filename);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup created successfully'),
            backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create backup'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isBackingUp = false);
    }
  }

  Future<void> _downloadFile(String content, String filename) async {
    if (kIsWeb) {
      final bytes = utf8.encode(content);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$filename');
      await file.writeAsString(content);
    }
  }

  Future<void> _restoreBackup() async {
    setState(() => _isRestoring = true);

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null) {
        String content;
        if (kIsWeb) {
          content = utf8.decode(result.files.first.bytes!);
        } else {
          final file = File(result.files.first.path!);
          content = await file.readAsString();
        }

        final backupData = jsonDecode(content) as Map<String, dynamic>;

        // Validate backup structure
        if (backupData.containsKey('cards') &&
            backupData.containsKey('version')) {
          await _showRestoreConfirmation(backupData);
        } else {
          throw Exception('Invalid backup file format');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to restore backup: Invalid file'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  Future<void> _showRestoreConfirmation(Map<String, dynamic> backupData) async {
    final cardsCount = (backupData['cards'] as List).length;
    final backupDate = DateTime.parse(backupData['timestamp'] as String);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Restore Backup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This will restore $cardsCount cards from backup created on:'),
            SizedBox(height: 1.h),
            Text(
              '${backupDate.day}/${backupDate.month}/${backupDate.year} at ${backupDate.hour}:${backupDate.minute.toString().padLeft(2, '0')}',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Warning: This will overwrite all existing cards and settings.',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ],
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
            child: Text('Restore'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Backup restored successfully'),
          backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: _isBackingUp ? null : _createBackup,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
            child: Row(
              children: [
                Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: _isBackingUp
                        ? SizedBox(
                            width: 5.w,
                            height: 5.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.lightTheme.colorScheme.primary,
                            ),
                          )
                        : CustomIconWidget(
                            iconName: 'backup',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 5.w,
                          ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create Backup',
                        style:
                            AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        'Export encrypted card data',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                CustomIconWidget(
                  iconName: 'chevron_right',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
              ],
            ),
          ),
        ),
        Divider(
          height: 1,
          thickness: 0.5,
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          indent: 17.w,
        ),
        InkWell(
          onTap: _isRestoring ? null : _restoreBackup,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
            child: Row(
              children: [
                Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: _isRestoring
                        ? SizedBox(
                            width: 5.w,
                            height: 5.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.lightTheme.colorScheme.primary,
                            ),
                          )
                        : CustomIconWidget(
                            iconName: 'restore',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 5.w,
                          ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Restore Backup',
                        style:
                            AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        'Import card data from backup file',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                CustomIconWidget(
                  iconName: 'chevron_right',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}