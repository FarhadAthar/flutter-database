import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/data/repositories/user_repository.dart';
import 'package:flutter_application_1/features/home/viewmodels/home_view_model.dart';
import 'package:flutter_application_1/features/home/widgets/custom_appbar.dart';
import 'package:flutter_application_1/features/saved_data/views/saved_data_page.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final HomeViewModel viewModel = Get.find<HomeViewModel>();
  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;

  Future<void> _pickImage() async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppConstants.selectImageSource,
          style: AppConstants.dialogTitleStyle,
        ),
        content: Text(
          AppConstants.chooseImageSource,
          style: AppConstants.dialogContentStyle,
        ),
        actions: [
          TextButton.icon(
            icon: Icon(Icons.photo_library, size: 24.sp),
            label: Text(
              AppConstants.gallery,
              style: AppConstants.dialogButtonStyle,
            ),
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
          ),
          TextButton.icon(
            icon: Icon(Icons.camera_alt, size: 24.sp),
            label: Text(
              AppConstants.camera,
              style: AppConstants.dialogButtonStyle,
            ),
            onPressed: () => Navigator.pop(context, ImageSource.camera),
          ),
        ],
      ),
    );

    if (source == null) return;

    final image = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (!mounted || image == null) return;
    setState(() => _selectedImage = image);
  }

  Future<void> _saveData() async {
    final storageType = await showDialog<StorageType>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppConstants.saveToDatabase,
          style: AppConstants.dialogTitleStyle,
        ),
        content: Text(
          AppConstants.whichDatabase,
          style: AppConstants.dialogContentStyle,
        ),
        actions: StorageType.values
            .map(
              (type) => TextButton(
                onPressed: () => Navigator.pop(context, type),
                child: Text(type.label, style: TextStyle(color: type.color)),
              ),
            )
            .toList(),
      ),
    );

    if (storageType == null) return;
    await viewModel.saveData(storageType);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: const CustomAppBar(title: AppConstants.appName),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg1.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          color: Colors.black.withValues(alpha: 0.18),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape =
                    constraints.maxWidth > constraints.maxHeight;
                final maxWidth = isLandscape ? constraints.maxWidth : 430.w;

                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Padding(
                      padding: isLandscape
                          ? EdgeInsets.symmetric(
                              horizontal: 14.h,
                              vertical: 8.h,
                            )
                          : EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 16.h,
                            ),
                      child: Form(
                        key: viewModel.formKey,
                        child: isLandscape
                            ? _LandscapeHomeLayout(
                                viewModel: viewModel,
                                selectedImage: _selectedImage,
                                inputDecoration: _inputDecoration,
                                validateEmail: _validateEmail,
                                onPickImage: _pickImage,
                                onSave: _saveData,
                                onViewData: _openSavedData,
                              )
                            : _PortraitHomeLayout(
                                viewModel: viewModel,
                                selectedImage: _selectedImage,
                                inputDecoration: _inputDecoration,
                                validateEmail: _validateEmail,
                                onPickImage: _pickImage,
                                onSave: _saveData,
                                onViewData: _openSavedData,
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _openSavedData() {
    FocusManager.instance.primaryFocus?.unfocus();
    Get.to(
      () => const SavedDataPage(logoPath: 'assets/images/logo.png'),
    )?.then((_) => FocusManager.instance.primaryFocus?.unfocus());
  }

  InputDecoration _inputDecoration(String label) {
    const fieldFillColor = Colors.white;
    final borderRadius = BorderRadius.circular(16.r);
    final labelRadius = BorderRadius.only(
      topLeft: Radius.circular(8.r),
      topRight: Radius.circular(8.r),
    );

    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: fieldFillColor,
      border: OutlineInputBorder(borderRadius: borderRadius, gapPadding: 0),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        gapPadding: 0,
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.58)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        gapPadding: 0,
        borderSide: const BorderSide(
          color: AppConstants.primaryColor,
          width: 1.5,
        ),
      ),
      label: Container(
        padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: fieldFillColor,
          borderRadius: labelRadius,
        ),
        child: Text(label),
      ),
      labelStyle: AppConstants.labelTextStyle,
      floatingLabelStyle: AppConstants.labelTextStyle.copyWith(
        color: AppConstants.primaryColor,
        fontWeight: FontWeight.w600,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    final atIndex = email.indexOf('@');
    final dotIndex = email.lastIndexOf('.');
    final isValid =
        atIndex > 0 && dotIndex > atIndex + 1 && dotIndex < email.length - 1;
    return isValid ? null : AppConstants.emailRequired;
  }
}

class _PortraitHomeLayout extends StatelessWidget {
  const _PortraitHomeLayout({
    required this.viewModel,
    required this.selectedImage,
    required this.inputDecoration,
    required this.validateEmail,
    required this.onPickImage,
    required this.onSave,
    required this.onViewData,
  });

  final HomeViewModel viewModel;
  final XFile? selectedImage;
  final InputDecoration Function(String label) inputDecoration;
  final String? Function(String? value) validateEmail;
  final VoidCallback onPickImage;
  final VoidCallback onSave;
  final VoidCallback onViewData;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _LogoHeader(logoSize: 88.h),
        SizedBox(height: 14.h),
        _GlassPanel(
          child: _FormFields(
            viewModel: viewModel,
            fieldGap: 11.h,
            inputDecoration: inputDecoration,
            validateEmail: validateEmail,
          ),
        ),
        SizedBox(height: 14.h),
        _ImagePickerCard(
          selectedImage: selectedImage,
          height: 112.h,
          onPickImage: onPickImage,
        ),
        const Spacer(),
        _ActionButtons(onSave: onSave, onViewData: onViewData),
      ],
    );
  }
}

class _LandscapeHomeLayout extends StatelessWidget {
  const _LandscapeHomeLayout({
    required this.viewModel,
    required this.selectedImage,
    required this.inputDecoration,
    required this.validateEmail,
    required this.onPickImage,
    required this.onSave,
    required this.onViewData,
  });

  final HomeViewModel viewModel;
  final XFile? selectedImage;
  final InputDecoration Function(String label) inputDecoration;
  final String? Function(String? value) validateEmail;
  final VoidCallback onPickImage;
  final VoidCallback onSave;
  final VoidCallback onViewData;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxHeight < 360;
        final logoSize = isCompact ? 62.h : 82.h;
        final fieldGap = isCompact ? 8.h : 10.h;
        final imageHeight = isCompact
            ? constraints.maxHeight * 0.34
            : constraints.maxHeight * 0.38;

        return Row(
          children: [
            Expanded(
              flex: 32,
              child: _GlassPanel(
                fillHeight: true,
                padding: EdgeInsets.all(12.h),
                child: Column(
                  children: [
                    _LogoHeader(logoSize: logoSize, padding: 8.h),
                    const Spacer(),
                    _ActionButtons(
                      onSave: onSave,
                      onViewData: onViewData,
                      buttonHeight: isCompact ? 42.h : 46.h,
                      gap: isCompact ? 8.h : 10.h,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 12.h),
            Expanded(
              flex: 68,
              child: _GlassPanel(
                fillHeight: true,
                padding: EdgeInsets.all(12.h),
                child: Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: _FormFields(
                        viewModel: viewModel,
                        fieldGap: fieldGap,
                        inputDecoration: inputDecoration,
                        validateEmail: validateEmail,
                      ),
                    ),
                    SizedBox(width: 10.h),
                    Expanded(
                      flex: 4,
                      child: _ImagePickerCard(
                        selectedImage: selectedImage,
                        height: imageHeight.clamp(96.h, 150.h),
                        onPickImage: onPickImage,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LogoHeader extends StatelessWidget {
  const _LogoHeader({required this.logoSize, this.padding});

  final double logoSize;
  final double? padding;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'logo_hero',
      child: Container(
        height: logoSize,
        width: logoSize,
        padding: EdgeInsets.all(padding ?? 10.w),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 18.r,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.child,
    this.fillHeight = false,
    this.padding,
  });

  final Widget child;
  final bool fillHeight;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: fillHeight ? double.infinity : null,
      padding: padding ?? EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.36)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 18.r,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _FormFields extends StatelessWidget {
  const _FormFields({
    required this.viewModel,
    required this.fieldGap,
    required this.inputDecoration,
    required this.validateEmail,
  });

  final HomeViewModel viewModel;
  final double fieldGap;
  final InputDecoration Function(String label) inputDecoration;
  final String? Function(String? value) validateEmail;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormField(
          controller: viewModel.nameController,
          style: AppConstants.inputTextStyle,
          decoration: inputDecoration(
            AppConstants.nameLabel,
          ).copyWith(prefixIcon: const Icon(Icons.person_outline)),
          validator: (value) => value == null || value.trim().isEmpty
              ? AppConstants.nameRequired
              : null,
        ),
        SizedBox(height: fieldGap),
        TextFormField(
          controller: viewModel.emailController,
          keyboardType: TextInputType.emailAddress,
          style: AppConstants.inputTextStyle,
          decoration: inputDecoration(
            AppConstants.emailLabel,
          ).copyWith(prefixIcon: const Icon(Icons.mail_outline)),
          validator: validateEmail,
        ),
        SizedBox(height: fieldGap),
        TextFormField(
          controller: viewModel.passwordController,
          style: AppConstants.inputTextStyle,
          obscureText: true,
          decoration: inputDecoration(
            AppConstants.passwordLabel,
          ).copyWith(prefixIcon: const Icon(Icons.lock_outline)),
          validator: (value) => value == null || value.isEmpty
              ? AppConstants.passwordRequired
              : null,
        ),
      ],
    );
  }
}

class _ImagePickerCard extends StatelessWidget {
  const _ImagePickerCard({
    required this.selectedImage,
    required this.height,
    required this.onPickImage,
  });

  final XFile? selectedImage;
  final double height;
  final VoidCallback onPickImage;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPickImage,
        borderRadius: BorderRadius.circular(22.r),
        child: Ink(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.72)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 18.r,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: selectedImage == null
              ? _EmptyImagePicker(height: height)
              : ClipRRect(
                  borderRadius: BorderRadius.circular(22.r),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(File(selectedImage!.path), fit: BoxFit.cover),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 9.h,
                          ),
                          color: Colors.black.withValues(alpha: 0.48),
                          child: Text(
                            AppConstants.selectImageSource,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _EmptyImagePicker extends StatelessWidget {
  const _EmptyImagePicker({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 180;
        final iconSize = (height * 0.38).clamp(30.0, 52.0);

        if (isNarrow) {
          return Padding(
            padding: EdgeInsets.all(6.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ImagePickerIcon(size: iconSize),
                SizedBox(height: 4.h),
                Text(
                  AppConstants.noImage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppConstants.noImageTextStyle.copyWith(
                    color: AppConstants.primaryColor,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ImagePickerIcon(size: iconSize),
              SizedBox(width: 12.h),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.selectImageSource,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppConstants.headingStyle.copyWith(
                        fontSize: 15.sp,
                        color: AppConstants.textColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${AppConstants.gallery} / ${AppConstants.camera}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppConstants.hintColor,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ImagePickerIcon extends StatelessWidget {
  const _ImagePickerIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: AppConstants.primaryColor.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.add_photo_alternate_outlined,
        color: AppConstants.primaryColor,
        size: size * 0.56,
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.onSave,
    required this.onViewData,
    this.buttonHeight,
    this.gap,
  });

  final VoidCallback onSave;
  final VoidCallback onViewData;
  final double? buttonHeight;
  final double? gap;

  @override
  Widget build(BuildContext context) {
    final resolvedButtonHeight = buttonHeight ?? 48.h;
    final resolvedGap = gap ?? 10.h;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ModernButton(
          text: AppConstants.saveButton,
          icon: Icons.save_outlined,
          isPrimary: true,
          height: resolvedButtonHeight,
          onPressed: onSave,
        ),
        SizedBox(height: resolvedGap),
        _ModernButton(
          text: AppConstants.viewDataButton,
          icon: Icons.storage_outlined,
          isPrimary: false,
          height: resolvedButtonHeight,
          onPressed: onViewData,
        ),
      ],
    );
  }
}

class _ModernButton extends StatelessWidget {
  const _ModernButton({
    required this.text,
    required this.icon,
    required this.isPrimary,
    required this.height,
    required this.onPressed,
  });

  final String text;
  final IconData icon;
  final bool isPrimary;
  final double height;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isPrimary
        ? AppConstants.buttonColor
        : Colors.white.withValues(alpha: 0.94);
    final foregroundColor = isPrimary ? Colors.white : AppConstants.buttonColor;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20.sp),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: isPrimary ? 5 : 2,
          shadowColor: Colors.black.withValues(alpha: 0.26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
        ),
      ),
    );
  }
}
