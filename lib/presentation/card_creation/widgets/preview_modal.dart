import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PreviewModal extends StatelessWidget {
  final String name;
  final String title;
  final String bio;
  final String phone;
  final String email;
  final String website;
  final Map<String, String> socialLinks;
  final String? profileImagePath;
  final String selectedTemplate;
  final Color selectedColor;

  const PreviewModal({
    Key? key,
    required this.name,
    required this.title,
    required this.bio,
    required this.phone,
    required this.email,
    required this.website,
    required this.socialLinks,
    this.profileImagePath,
    required this.selectedTemplate,
    required this.selectedColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(5.w),
        ),
      ),
      child: Column(
        children: [
          // Modal Header
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: CustomIconWidget(
                    iconName: 'close',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 6.w,
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    'Card Preview',
                    style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // Navigate to QR sharing
                    Navigator.pushNamed(context, '/qr-code-scanner');
                  },
                  child: Text('Share'),
                ),
              ],
            ),
          ),

          // Preview Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: _buildCardPreview(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardPreview() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        gradient: _getTemplateGradient(),
        borderRadius: BorderRadius.circular(4.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Picture
          if (profileImagePath != null)
            Container(
              width: 25.w,
              height: 25.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
              ),
              child: ClipOval(
                child: CustomImageWidget(
                  imageUrl: profileImagePath!,
                  width: 25.w,
                  height: 25.w,
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Container(
              width: 25.w,
              height: 25.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.2),
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
              ),
              child: CustomIconWidget(
                iconName: 'person',
                color: Colors.white,
                size: 10.w,
              ),
            ),

          SizedBox(height: 3.h),

          // Name
          if (name.isNotEmpty)
            Text(
              name,
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

          SizedBox(height: 1.h),

          // Title
          if (title.isNotEmpty)
            Text(
              title,
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),

          SizedBox(height: 2.h),

          // Bio
          if (bio.isNotEmpty)
            Text(
              bio,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),

          SizedBox(height: 3.h),

          // Contact Info
          _buildContactSection(),

          SizedBox(height: 3.h),

          // Social Links
          _buildSocialLinksSection(),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    final contactItems = <Widget>[];

    if (phone.isNotEmpty) {
      contactItems.add(_buildContactItem('phone', phone));
    }

    if (email.isNotEmpty) {
      contactItems.add(_buildContactItem('email', email));
    }

    if (website.isNotEmpty) {
      contactItems.add(_buildContactItem('language', website));
    }

    if (contactItems.isEmpty) return SizedBox.shrink();

    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 1,
          color: Colors.white.withValues(alpha: 0.3),
        ),
        SizedBox(height: 2.h),
        ...contactItems,
      ],
    );
  }

  Widget _buildContactItem(String iconName, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: Colors.white,
            size: 5.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              text,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialLinksSection() {
    final activeSocialLinks =
        socialLinks.entries.where((entry) => entry.value.isNotEmpty).toList();

    if (activeSocialLinks.isEmpty) return SizedBox.shrink();

    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 1,
          color: Colors.white.withValues(alpha: 0.3),
        ),
        SizedBox(height: 2.h),
        Text(
          'Connect with me',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 3.w,
          runSpacing: 2.h,
          alignment: WrapAlignment.center,
          children: activeSocialLinks.map((entry) {
            return Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2.w),
              ),
              child: CustomIconWidget(
                iconName: _getSocialIcon(entry.key),
                color: Colors.white,
                size: 6.w,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _getSocialIcon(String platform) {
    switch (platform) {
      case 'instagram':
        return 'camera_alt';
      case 'linkedin':
        return 'business';
      case 'tiktok':
        return 'music_note';
      case 'youtube':
        return 'play_circle';
      case 'twitter':
        return 'alternate_email';
      case 'facebook':
        return 'facebook';
      case 'snapchat':
        return 'camera';
      case 'whatsapp':
        return 'chat';
      default:
        return 'link';
    }
  }

  Gradient _getTemplateGradient() {
    switch (selectedTemplate) {
      case 'modern':
        return LinearGradient(
          colors: [selectedColor, selectedColor.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'creative':
        return LinearGradient(
          colors: [
            selectedColor,
            selectedColor.withValues(alpha: 0.7),
            selectedColor.withValues(alpha: 0.9),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'minimal':
        return LinearGradient(
          colors: [selectedColor.withValues(alpha: 0.9), selectedColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'corporate':
        return LinearGradient(
          colors: [selectedColor, selectedColor.withValues(alpha: 0.8)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'gradient':
        return LinearGradient(
          colors: [
            selectedColor,
            selectedColor.withValues(alpha: 0.6),
            selectedColor.withValues(alpha: 0.8),
            selectedColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return LinearGradient(
          colors: [selectedColor, selectedColor.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }
}
