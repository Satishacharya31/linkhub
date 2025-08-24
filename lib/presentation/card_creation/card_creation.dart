import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/basic_info_section.dart';
import './widgets/contact_details_section.dart';
import './widgets/preview_modal.dart';
import './widgets/social_links_section.dart';
import './widgets/template_picker_section.dart';

class CardCreation extends StatefulWidget {
  const CardCreation({Key? key}) : super(key: key);

  @override
  State<CardCreation> createState() => _CardCreationState();
}

class _CardCreationState extends State<CardCreation> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Basic Info Controllers
  final _nameController = TextEditingController();
  final _titleController = TextEditingController();
  final _bioController = TextEditingController();

  // Contact Controllers
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _websiteController = TextEditingController();

  // Social Media Controllers
  late Map<String, TextEditingController> _socialControllers;

  // Visual Customization
  String _selectedTemplate = 'modern';
  Color _selectedColor = Color(0xFF2563EB);
  String? _profileImagePath;

  // UI State
  bool _isLoading = false;
  bool _isDraftSaved = false;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _initializeSocialControllers();
    _loadDraftData();
    _setupAutoSave();
  }

  void _initializeSocialControllers() {
    _socialControllers = {
      'instagram': TextEditingController(),
      'linkedin': TextEditingController(),
      'tiktok': TextEditingController(),
      'youtube': TextEditingController(),
      'twitter': TextEditingController(),
      'facebook': TextEditingController(),
      'snapchat': TextEditingController(),
      'whatsapp': TextEditingController(),
      'custom': TextEditingController(),
    };
  }

  void _loadDraftData() {
    // Load any existing draft data from local storage
    // This would typically use SharedPreferences or local database
    setState(() {
      _isDraftSaved = false;
    });
  }

  void _setupAutoSave() {
    // Setup auto-save functionality to prevent data loss
    _nameController.addListener(_saveDraft);
    _titleController.addListener(_saveDraft);
    _bioController.addListener(_saveDraft);
    _phoneController.addListener(_saveDraft);
    _emailController.addListener(_saveDraft);
    _websiteController.addListener(_saveDraft);

    _socialControllers.values.forEach((controller) {
      controller.addListener(_saveDraft);
    });
  }

  void _saveDraft() {
    if (!_isDraftSaved) {
      // Save draft to local storage
      setState(() {
        _isDraftSaved = true;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _websiteController.dispose();
    _socialControllers.values.forEach((controller) => controller.dispose());
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      elevation: 1,
      leading: GestureDetector(
        onTap: () => _showCancelDialog(),
        child: Center(
          child: Text(
            'Cancel',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.error,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
      leadingWidth: 20.w,
      title: Text(
        'Create Card',
        style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppTheme.lightTheme.colorScheme.onSurface,
        ),
      ),
      centerTitle: true,
      actions: [
        GestureDetector(
          onTap: _isLoading ? null : _saveCard,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            child: Text(
              'Save',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: _isLoading
                    ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    : AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Indicator
            _buildProgressIndicator(),
            SizedBox(height: 3.h),

            // Basic Info Section
            BasicInfoSection(
              nameController: _nameController,
              titleController: _titleController,
              bioController: _bioController,
              onProfilePictureTap: _selectProfilePicture,
              profileImagePath: _profileImagePath,
            ),
            SizedBox(height: 3.h),

            // Contact Details Section
            ContactDetailsSection(
              phoneController: _phoneController,
              emailController: _emailController,
              websiteController: _websiteController,
            ),
            SizedBox(height: 3.h),

            // Social Links Section
            SocialLinksSection(
              socialControllers: _socialControllers,
            ),
            SizedBox(height: 3.h),

            // Template Picker Section
            TemplatePickerSection(
              selectedTemplate: _selectedTemplate,
              onTemplateSelected: (template) {
                setState(() {
                  _selectedTemplate = template;
                });
              },
              selectedColor: _selectedColor,
              onColorSelected: (color) {
                setState(() {
                  _selectedColor = color;
                });
              },
            ),

            SizedBox(height: 10.h), // Space for bottom actions
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    double progress = _calculateProgress();

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primaryContainer
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(3.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Card Completion',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          LinearProgressIndicator(
            value: progress,
            backgroundColor:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(
              AppTheme.lightTheme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _showPreview,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 4.w),
                  side: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.primary,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIconWidget(
                      iconName: 'visibility',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 5.w,
                    ),
                    SizedBox(width: 2.w),
                    Text('Preview Card'),
                  ],
                ),
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveCard,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 4.w),
                ),
                child: _isLoading
                    ? SizedBox(
                        width: 5.w,
                        height: 5.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'save',
                            color: Colors.white,
                            size: 5.w,
                          ),
                          SizedBox(width: 2.w),
                          Text('Save Card'),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateProgress() {
    int completedFields = 0;
    int totalFields = 5; // Name, template, color are minimum required

    if (_nameController.text.isNotEmpty) completedFields++;
    if (_selectedTemplate.isNotEmpty) completedFields++;
    completedFields++;

    // Optional fields that add to completion
    if (_titleController.text.isNotEmpty) completedFields++;
    if (_bioController.text.isNotEmpty) completedFields++;
    if (_phoneController.text.isNotEmpty) completedFields++;
    if (_emailController.text.isNotEmpty) completedFields++;
    if (_websiteController.text.isNotEmpty) completedFields++;
    if (_profileImagePath != null) completedFields++;

    // Check if any social links are filled
    bool hasSocialLinks = _socialControllers.values
        .any((controller) => controller.text.isNotEmpty);
    if (hasSocialLinks) completedFields++;

    totalFields = 10; // Adjust total based on all possible fields

    return (completedFields / totalFields).clamp(0.0, 1.0);
  }

  void _selectProfilePicture() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(5.w)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Profile Picture',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickImage(ImageSource.camera),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 4.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primaryContainer
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(3.w),
                      ),
                      child: Column(
                        children: [
                          CustomIconWidget(
                            iconName: 'camera_alt',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 8.w,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Camera',
                            style: AppTheme.lightTheme.textTheme.bodyMedium
                                ?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickImage(ImageSource.gallery),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 4.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primaryContainer
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(3.w),
                      ),
                      child: Column(
                        children: [
                          CustomIconWidget(
                            iconName: 'photo_library',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 8.w,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Gallery',
                            style: AppTheme.lightTheme.textTheme.bodyMedium
                                ?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.pop(context); // Close bottom sheet

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _profileImagePath = image.path;
        });
        _saveDraft();
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to select image. Please try again.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  void _showPreview() {
    if (_nameController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please enter your name to preview the card",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PreviewModal(
        name: _nameController.text,
        title: _titleController.text,
        bio: _bioController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        website: _websiteController.text,
        socialLinks: Map.fromEntries(
          _socialControllers.entries.map((e) => MapEntry(e.key, e.value.text)),
        ),
        profileImagePath: _profileImagePath,
        selectedTemplate: _selectedTemplate,
        selectedColor: _selectedColor,
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Discard Changes?'),
        content: Text(
            'Are you sure you want to cancel? All unsaved changes will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Continue Editing'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to previous screen
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: Text('Discard'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCard() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_nameController.text.trim().isEmpty) {
      Fluttertoast.showToast(
        msg: "Name is required to save the card",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate saving to local database
      await Future.delayed(Duration(milliseconds: 1500));

      // Create card data structure
      final cardData = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': _nameController.text.trim(),
        'title': _titleController.text.trim(),
        'bio': _bioController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'website': _websiteController.text.trim(),
        'socialLinks': Map.fromEntries(
          _socialControllers.entries
              .where((e) => e.value.text.isNotEmpty)
              .map((e) => MapEntry(e.key, e.value.text.trim())),
        ),
        'profileImagePath': _profileImagePath,
        'template': _selectedTemplate,
        'color': _selectedColor.value,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      // Save to local storage (SQLite/SharedPreferences)
      // This would typically use a database service

      setState(() {
        _isLoading = false;
      });

      Fluttertoast.showToast(
        msg: "Card saved successfully!",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        textColor: Colors.white,
      );

      // Navigate to card detail view
      Navigator.pushReplacementNamed(context, '/card-detail-view');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      Fluttertoast.showToast(
        msg: "Failed to save card. Please try again.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        textColor: Colors.white,
      );
    }
  }
}
