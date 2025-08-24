import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SocialLinksSection extends StatefulWidget {
  final Map<String, TextEditingController> socialControllers;

  const SocialLinksSection({
    Key? key,
    required this.socialControllers,
  }) : super(key: key);

  @override
  State<SocialLinksSection> createState() => _SocialLinksSectionState();
}

class _SocialLinksSectionState extends State<SocialLinksSection> {
  final List<Map<String, dynamic>> socialPlatforms = [
    {
      'name': 'Instagram',
      'key': 'instagram',
      'icon': 'camera_alt',
      'placeholder': 'https://instagram.com/username',
      'color': Color(0xFFE4405F),
    },
    {
      'name': 'LinkedIn',
      'key': 'linkedin',
      'icon': 'business',
      'placeholder': 'https://linkedin.com/in/username',
      'color': Color(0xFF0077B5),
    },
    {
      'name': 'TikTok',
      'key': 'tiktok',
      'icon': 'music_note',
      'placeholder': 'https://tiktok.com/@username',
      'color': Color(0xFF000000),
    },
    {
      'name': 'YouTube',
      'key': 'youtube',
      'icon': 'play_circle',
      'placeholder': 'https://youtube.com/c/username',
      'color': Color(0xFFFF0000),
    },
    {
      'name': 'Twitter',
      'key': 'twitter',
      'icon': 'alternate_email',
      'placeholder': 'https://twitter.com/username',
      'color': Color(0xFF1DA1F2),
    },
    {
      'name': 'Facebook',
      'key': 'facebook',
      'icon': 'facebook',
      'placeholder': 'https://facebook.com/username',
      'color': Color(0xFF1877F2),
    },
    {
      'name': 'Snapchat',
      'key': 'snapchat',
      'icon': 'camera',
      'placeholder': 'https://snapchat.com/add/username',
      'color': Color(0xFFFFFC00),
    },
    {
      'name': 'WhatsApp',
      'key': 'whatsapp',
      'icon': 'chat',
      'placeholder': 'https://wa.me/1234567890',
      'color': Color(0xFF25D366),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(3.w),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Social Media Links',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Add your social media profiles to connect with others',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 3.h),

          ...socialPlatforms.map((platform) => _buildSocialField(platform)),

          SizedBox(height: 2.h),

          // Custom Link Field
          TextFormField(
            controller: widget.socialControllers['custom'],
            decoration: InputDecoration(
              labelText: 'Custom Link',
              hintText: 'https://your-custom-link.com',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'link',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
              ),
            ),
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            validator: (value) {
              if (value != null && value.isNotEmpty) {
                final urlRegex = RegExp(
                    r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$');
                if (!urlRegex.hasMatch(value)) {
                  return 'Please enter a valid URL';
                }
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSocialField(Map<String, dynamic> platform) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: TextFormField(
        controller: widget.socialControllers[platform['key']],
        decoration: InputDecoration(
          labelText: platform['name'],
          hintText: platform['placeholder'],
          prefixIcon: Container(
            padding: EdgeInsets.all(3.w),
            child: CustomIconWidget(
              iconName: platform['icon'],
              color: platform['color'],
              size: 5.w,
            ),
          ),
        ),
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.next,
        onChanged: (value) {
          _detectPlatformFromUrl(value, platform['key']);
        },
        validator: (value) {
          if (value != null && value.isNotEmpty) {
            final urlRegex = RegExp(
                r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$');
            if (!urlRegex.hasMatch(value)) {
              return 'Please enter a valid ${platform['name']} URL';
            }
          }
          return null;
        },
      ),
    );
  }

  void _detectPlatformFromUrl(String url, String platformKey) {
    if (url.isEmpty) return;

    // Auto-detect platform from pasted URL
    final lowerUrl = url.toLowerCase();

    if (lowerUrl.contains('instagram.com') && platformKey != 'instagram') {
      widget.socialControllers['instagram']?.text = url;
      widget.socialControllers[platformKey]?.clear();
    } else if (lowerUrl.contains('linkedin.com') && platformKey != 'linkedin') {
      widget.socialControllers['linkedin']?.text = url;
      widget.socialControllers[platformKey]?.clear();
    } else if (lowerUrl.contains('tiktok.com') && platformKey != 'tiktok') {
      widget.socialControllers['tiktok']?.text = url;
      widget.socialControllers[platformKey]?.clear();
    } else if (lowerUrl.contains('youtube.com') && platformKey != 'youtube') {
      widget.socialControllers['youtube']?.text = url;
      widget.socialControllers[platformKey]?.clear();
    } else if (lowerUrl.contains('twitter.com') && platformKey != 'twitter') {
      widget.socialControllers['twitter']?.text = url;
      widget.socialControllers[platformKey]?.clear();
    } else if (lowerUrl.contains('facebook.com') && platformKey != 'facebook') {
      widget.socialControllers['facebook']?.text = url;
      widget.socialControllers[platformKey]?.clear();
    } else if (lowerUrl.contains('snapchat.com') && platformKey != 'snapchat') {
      widget.socialControllers['snapchat']?.text = url;
      widget.socialControllers[platformKey]?.clear();
    } else if (lowerUrl.contains('wa.me') && platformKey != 'whatsapp') {
      widget.socialControllers['whatsapp']?.text = url;
      widget.socialControllers[platformKey]?.clear();
    }
  }
}
