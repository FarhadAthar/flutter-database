import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/features/home/viewmodels/home_view_model.dart';
import 'package:flutter_application_1/data/repositories/user_repository.dart';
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
                  return _SavedDataCard(item: list[index]);
                },
              );
            }),
          ),
        ],
      ),
    );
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
  const _SavedDataCard({required this.item});

  final SavedDataItem item;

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
            Text('${AppConstants.passwordPrefix}: ${data.password}'),
          ],
        ),
        trailing: Chip(
          label: Text(item.source),
          backgroundColor: item.color.withValues(alpha: 0.15),
          labelStyle: TextStyle(color: item.color, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
