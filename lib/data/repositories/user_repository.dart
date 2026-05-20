import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/data/local/database_helper.dart';
import 'package:flutter_application_1/models/data_model.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum StorageType {
  hive(AppConstants.hive, AppConstants.successColor),
  sqflite(AppConstants.sqflite, AppConstants.primaryColor),
  shared(AppConstants.sharedPref, AppConstants.accentColor);

  const StorageType(this.label, this.color);

  final String label;
  final Color color;
}

class SavedDataItem {
  const SavedDataItem({
    required this.data,
    required this.source,
    required this.storageType,
    required this.storageKey,
    required this.color,
  });

  final DataModel data;
  final String source;
  final StorageType storageType;
  final Object storageKey;
  final Color color;
}

class UserRepository {
  UserRepository({
    required Box<DataModel> hiveBox,
    required DatabaseHelper databaseHelper,
  }) : _hiveBox = hiveBox,
       _databaseHelper = databaseHelper;

  final Box<DataModel> _hiveBox;
  final DatabaseHelper _databaseHelper;

  Future<List<SavedDataItem>> getAllUsers() async {
    final items = <SavedDataItem>[];

    for (final key in _hiveBox.keys) {
      final data = _hiveBox.get(key);
      if (data == null) continue;

      items.add(
        SavedDataItem(
          data: data,
          source: StorageType.hive.label,
          storageType: StorageType.hive,
          storageKey: key,
          color: StorageType.hive.color,
        ),
      );
    }

    try {
      final sqfliteUsers = await _databaseHelper.getAllData();
      items.addAll(
        sqfliteUsers.map(
          (data) => SavedDataItem(
            data: data,
            source: StorageType.sqflite.label,
            storageType: StorageType.sqflite,
            storageKey: data.id ?? -1,
            color: StorageType.sqflite.color,
          ),
        ),
      );
    } catch (error, stackTrace) {
      log('SQflite load failed', error: error, stackTrace: stackTrace);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final sharedUsers =
          prefs.getStringList(AppConstants.sharedUsersKey) ?? [];

      items.addAll(
        sharedUsers.indexed.map((entry) {
          final (index, jsonString) = entry;
          final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
          return SavedDataItem(
            data: DataModel.fromJson(jsonMap),
            source: StorageType.shared.label,
            storageType: StorageType.shared,
            storageKey: index,
            color: StorageType.shared.color,
          );
        }),
      );
    } catch (error, stackTrace) {
      log(
        'SharedPreferences load failed',
        error: error,
        stackTrace: stackTrace,
      );
    }

    items.sort(
      (first, second) => first.data.name.toLowerCase().compareTo(
        second.data.name.toLowerCase(),
      ),
    );
    return items;
  }

  Future<void> saveUser(DataModel data, StorageType storageType) async {
    switch (storageType) {
      case StorageType.hive:
        await _hiveBox.add(data);
      case StorageType.sqflite:
        await _databaseHelper.insertData(data);
      case StorageType.shared:
        final prefs = await SharedPreferences.getInstance();
        final users = prefs.getStringList(AppConstants.sharedUsersKey) ?? [];

        users.add(jsonEncode(data.toJson()));
        await prefs.setStringList(AppConstants.sharedUsersKey, users);
    }
  }

  Future<void> updateUser(SavedDataItem item, DataModel data) async {
    switch (item.storageType) {
      case StorageType.hive:
        await _hiveBox.put(item.storageKey, data);
      case StorageType.sqflite:
        await _databaseHelper.updateData(item.storageKey as int, data);
      case StorageType.shared:
        final prefs = await SharedPreferences.getInstance();
        final users = prefs.getStringList(AppConstants.sharedUsersKey) ?? [];
        final index = item.storageKey as int;

        if (index < 0 || index >= users.length) return;
        users[index] = jsonEncode(data.toJson());
        await prefs.setStringList(AppConstants.sharedUsersKey, users);
    }
  }

  Future<void> deleteUser(SavedDataItem item) async {
    switch (item.storageType) {
      case StorageType.hive:
        await _hiveBox.delete(item.storageKey);
      case StorageType.sqflite:
        await _databaseHelper.deleteData(item.storageKey as int);
      case StorageType.shared:
        final prefs = await SharedPreferences.getInstance();
        final users = prefs.getStringList(AppConstants.sharedUsersKey) ?? [];
        final index = item.storageKey as int;

        if (index < 0 || index >= users.length) return;
        users.removeAt(index);
        await prefs.setStringList(AppConstants.sharedUsersKey, users);
    }
  }
}
