import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TemplatePickerSection extends StatefulWidget {
  final String selectedTemplate;
  final Function(String) onTemplateSelected;
  final Color selectedColor;
  final Function(Color) onColorSelected;

  const TemplatePickerSection({
    Key? key,
    required this.selectedTemplate,
    required this.onTemplateSelected,
    required this.selectedColor,
    required this.onColorSelected,
  }) : super(key: key);

  @override
  State<TemplatePickerSection> createState() => _TemplatePickerSectionState();
}

class _TemplatePickerSectionState extends State<TemplatePickerSection> {
  final List<Map<String, dynamic>> templates = [
    {
      'id': 'modern',
      'name': 'Modern',
      'description': 'Clean and professional design',
      'preview':
          'https://images.unsplash.com/photo-1586953208448-b95a79798f07?w=300&h=200&fit=crop',
    },
    {
      'id': 'creative',
      'name': 'Creative',
      'description': 'Bold and artistic layout',
      'preview':
          'https://images.unsplash.com/photo-1558655146-d09347e92766?w=300&h=200&fit=crop',
    },
    {
      'id': 'minimal',
      'name': 'Minimal',
      'description': 'Simple and elegant style',
      'preview':
          'https://images.unsplash.com/photo-1586953208448-b95a79798f07?w=300&h=200&fit=crop',
    },
    {
      'id': 'corporate',
      'name': 'Corporate',
      'description': 'Professional business look',
      'preview':
          'https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=300&h=200&fit=crop',
    },
    {
      'id': 'gradient',
      'name': 'Gradient',
      'description': 'Colorful gradient background',
      'preview':
          'https://images.unsplash.com/photo-1557683316-973673baf926?w=300&h=200&fit=crop',
    },
  ];

  final List<Color> colorOptions = [
    Color(0xFF2563EB), // Blue
    Color(0xFF059669), // Green
    Color(0xFFDC2626), // Red
    Color(0xFFD97706), // Orange
    Color(0xFF7C3AED), // Purple
    Color(0xFFDB2777), // Pink
    Color(0xFF0891B2), // Cyan
    Color(0xFF65A30D), // Lime
    Color(0xFF374151), // Gray
    Color(0xFF1F2937), // Dark Gray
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
            'Visual Customization',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Choose a template and customize colors',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 3.h),

          // Template Selection
          Text(
            'Template',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),

          SizedBox(
            height: 25.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: templates.length,
              itemBuilder: (context, index) {
                final template = templates[index];
                final isSelected = widget.selectedTemplate == template['id'];

                return GestureDetector(
                  onTap: () => widget.onTemplateSelected(template['id']),
                  child: Container(
                    width: 40.w,
                    margin: EdgeInsets.only(right: 3.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3.w),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.lightTheme.colorScheme.primary
                            : AppTheme.lightTheme.colorScheme.outline
                                .withValues(alpha: 0.3),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(3.w),
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(3.w),
                              ),
                              child: CustomImageWidget(
                                imageUrl: template['preview'],
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(3.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                template['name'],
                                style: AppTheme.lightTheme.textTheme.titleSmall
                                    ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? AppTheme.lightTheme.colorScheme.primary
                                      : AppTheme
                                          .lightTheme.colorScheme.onSurface,
                                ),
                              ),
                              SizedBox(height: 0.5.h),
                              Text(
                                template['description'],
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                  color: AppTheme
                                      .lightTheme.colorScheme.onSurfaceVariant,
                                  fontSize: 10.sp,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: 4.h),

          // Color Selection
          Text(
            'Primary Color',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),

          Wrap(
            spacing: 3.w,
            runSpacing: 2.h,
            children: colorOptions.map((color) {
              final isSelected = widget.selectedColor.value == color.value;

              return GestureDetector(
                onTap: () => widget.onColorSelected(color),
                child: Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.lightTheme.colorScheme.onSurface
                          : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                          child: CustomIconWidget(
                            iconName: 'check',
                            color: Colors.white,
                            size: 5.w,
                          ),
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
