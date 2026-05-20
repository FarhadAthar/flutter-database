import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/features/home/viewmodels/home_view_model.dart';
import 'package:flutter_application_1/data/repositories/user_repository.dart';
import 'package:flutter_application_1/models/data_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SavedDataPage extends StatefulWidget {
  const SavedDataPage({super.key, required this.logoPath});

  final String logoPath;

  @override
  State<SavedDataPage> createState() => _SavedDataPageState();
}

class _SavedDataPageState extends State<SavedDataPage> {
  final HomeViewModel viewModel = Get.find<HomeViewModel>();

  @override
  void initState() {
    super.initState();
    viewModel.loadCombinedData();
  }

  @override
  void dispose() {
    FocusManager.instance.primaryFocus?.unfocus();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Hero(
              tag: AppConstants.logoHeroTag,
              child: Image.asset(widget.logoPath, height: 45.h, width: 45.h),
            ),
            SizedBox(width: 12.w),
            Text(AppConstants.allSavedData),
          ],
        ),
        centerTitle: false,
        elevation: 2,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: TextField(
              autofocus: false,
              decoration: InputDecoration(
                hintText: AppConstants.searchByName,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              onChanged: viewModel.updateSearch,
            ),
          ),
          Expanded(
            child: Obx(() {
              if (viewModel.isLoading.value && viewModel.savedItems.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final list = viewModel.filteredData;

              if (list.isEmpty) {
                return const _EmptyState();
              }

              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final item = list[index];
                  return _SavedDataCard(
                    item: item,
                    onEdit: () => _openUpdateDialog(item),
                    onDelete: () => _showDeleteDialog(item),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  void _openUpdateDialog(SavedDataItem item) {
    Get.to(() => _UpdateSavedDataPage(item: item, viewModel: viewModel));
  }

  Future<void> _showDeleteDialog(SavedDataItem item) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppConstants.deleteData),
          content: const Text(AppConstants.confirmDelete),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(AppConstants.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.errorColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(AppConstants.delete),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      final isDeleted = await viewModel.deleteSavedData(item);
      if (!mounted) return;
      _showMessage(
        isDeleted ? AppConstants.dataDeleted : AppConstants.dataDeleteFailed,
        isDeleted ? AppConstants.successColor : AppConstants.errorColor,
      );
    }
  }

  void _showMessage(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _UpdateSavedDataPage extends StatefulWidget {
  const _UpdateSavedDataPage({required this.item, required this.viewModel});

  final SavedDataItem item;
  final HomeViewModel viewModel;

  @override
  State<_UpdateSavedDataPage> createState() => _UpdateSavedDataPageState();
}

class _UpdateSavedDataPageState extends State<_UpdateSavedDataPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.data.name);
    _emailController = TextEditingController(text: widget.item.data.email);
    _passwordController = TextEditingController(
      text: widget.item.data.password,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.updateData)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: AppConstants.nameLabel,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? AppConstants.nameRequired
                      : null,
                ),
                SizedBox(height: 16.h),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: AppConstants.emailLabel,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (!GetUtils.isEmail(email)) {
                      return AppConstants.emailRequired;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: AppConstants.passwordLabel,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? AppConstants.passwordRequired
                      : null,
                ),
                SizedBox(height: 24.h),
                ElevatedButton(
                  onPressed: _isUpdating ? null : _updateData,
                  child: _isUpdating
                      ? SizedBox(
                          height: 20.h,
                          width: 20.h,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(AppConstants.update),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _updateData() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isUpdating = true);

    final updatedData = DataModel(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    final isUpdated = await widget.viewModel.updateSavedData(
      widget.item,
      updatedData,
    );

    if (!mounted) return;
    setState(() => _isUpdating = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isUpdated ? AppConstants.dataUpdated : AppConstants.dataUpdateFailed,
        ),
        backgroundColor: isUpdated
            ? AppConstants.successColor
            : AppConstants.errorColor,
        duration: const Duration(seconds: 2),
      ),
    );

    if (isUpdated) {
      Get.back();
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 80.sp, color: Colors.grey),
          SizedBox(height: 16.h),
          Text(
            AppConstants.noDataFound,
            style: TextStyle(fontSize: 18.sp, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _SavedDataCard extends StatelessWidget {
  const _SavedDataCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final SavedDataItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final data = item.data;

    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        leading: CircleAvatar(
          backgroundColor: item.color.withValues(alpha: 0.2),
          child: Text(
            data.name.isNotEmpty ? data.name[0].toUpperCase() : '?',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(data.name, style: AppConstants.headingStyle),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4.h),
            Text('${AppConstants.emailPrefix}: ${data.email}'),
            SizedBox(height: 8.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text(item.source),
                backgroundColor: item.color.withValues(alpha: 0.15),
                labelStyle: TextStyle(
                  color: item.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<_SavedDataAction>(
          tooltip: 'Actions',
          onSelected: (action) {
            switch (action) {
              case _SavedDataAction.update:
                onEdit();
              case _SavedDataAction.delete:
                onDelete();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: _SavedDataAction.update,
              child: Row(
                children: [
                  Icon(Icons.edit_rounded, color: AppConstants.primaryColor),
                  SizedBox(width: 10),
                  Text(AppConstants.update),
                ],
              ),
            ),
            const PopupMenuItem(
              value: _SavedDataAction.delete,
              child: Row(
                children: [
                  Icon(Icons.delete_rounded, color: AppConstants.errorColor),
                  SizedBox(width: 10),
                  Text(AppConstants.delete),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _SavedDataAction { update, delete }
