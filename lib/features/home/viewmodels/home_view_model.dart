import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/data/repositories/user_repository.dart';
import 'package:flutter_application_1/models/data_model.dart';
import 'package:get/get.dart';

class HomeViewModel extends GetxController {
  HomeViewModel({required UserRepository repository})
    : _repository = repository;

  final UserRepository _repository;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final savedItems = <SavedDataItem>[].obs;
  final searchQuery = ''.obs;
  final isLoading = false.obs;

  List<SavedDataItem> get filteredData {
    final query = searchQuery.value.toLowerCase();
    if (query.isEmpty) return savedItems;

    return savedItems
        .where((item) => item.data.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadCombinedData();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> loadCombinedData() async {
    isLoading.value = true;

    try {
      savedItems.assignAll(await _repository.getAllUsers());
    } catch (error, stackTrace) {
      log('Unable to load saved data', error: error, stackTrace: stackTrace);
    } finally {
      isLoading.value = false;
    }
  }

  void updateSearch(String query) {
    searchQuery.value = query.trim();
  }

  Future<void> saveData(StorageType storageType) async {
    final formState = formKey.currentState;
    if (formState == null || !formState.validate()) return;

    final data = DataModel(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    await _repository.saveUser(data, storageType);
    _clearForm();
    await loadCombinedData();

    Get.snackbar(
      AppConstants.successTitle,
      '${AppConstants.dataSavedTo} ${storageType.label}!',
      duration: const Duration(seconds: 2),
      backgroundColor: AppConstants.successColor,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
    );
  }

  Future<bool> updateSavedData(SavedDataItem item, DataModel data) async {
    try {
      await _repository.updateUser(item, data);
      await loadCombinedData();
    } catch (error, stackTrace) {
      log('Unable to update saved data', error: error, stackTrace: stackTrace);
      return false;
    }

    return true;
  }

  Future<bool> deleteSavedData(SavedDataItem item) async {
    try {
      await _repository.deleteUser(item);
      await loadCombinedData();
    } catch (error, stackTrace) {
      log('Unable to delete saved data', error: error, stackTrace: stackTrace);
      return false;
    }

    return true;
  }

  void _clearForm() {
    nameController.clear();
    emailController.clear();
    passwordController.clear();
  }
}
