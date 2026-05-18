import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/data/local/database_helper.dart';
import 'package:flutter_application_1/models/data_model.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum StorageType {
  hive('hive', AppConstants.hive, AppConstants.successColor),
  sqflite('sqflite', AppConstants.sqflite, AppConstants.primaryColor),
  shared('shared', AppConstants.sharedPref, AppConstants.accentColor);

  const StorageType(this.key, this.label, this.color);

  final String key;
  final String label;
  final Color color;
}

class SavedDataItem {
  const SavedDataItem({
    required this.data,
    required this.source,
    required this.color,
  });

  final DataModel data;
  final String source;
  final Color color;
}

class UserRepository {
  UserRepository({
    required Box<DataModel> hiveBox,
    required DatabaseHelper databaseHelper,
  }) : _hiveBox = hiveBox,
       _databaseHelper = databaseHelper;

  static const _sharedUsersKey = 'shared_users';

  final Box<DataModel> _hiveBox;
  final DatabaseHelper _databaseHelper;

  Future<List<SavedDataItem>> getAllUsers() async {
    final items = <SavedDataItem>[
      ..._hiveBox.values.map(
        (data) => SavedDataItem(
          data: data,
          source: StorageType.hive.label,
          color: StorageType.hive.color,
        ),
      ),
    ];

    try {
      final sqfliteUsers = await _databaseHelper.getAllData();
      items.addAll(
        sqfliteUsers.map(
          (data) => SavedDataItem(
            data: data,
            source: StorageType.sqflite.label,
            color: StorageType.sqflite.color,
          ),
        ),
      );
    } catch (error, stackTrace) {
      log('SQflite load failed', error: error, stackTrace: stackTrace);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final sharedUsers = prefs.getStringList(_sharedUsersKey) ?? [];

      items.addAll(
        sharedUsers.map((jsonString) {
          final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
          return SavedDataItem(
            data: DataModel.fromJson(jsonMap),
            source: StorageType.shared.label,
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
        final users = prefs.getStringList(_sharedUsersKey) ?? [];

        users.add(jsonEncode(data.toJson()));
        await prefs.setStringList(_sharedUsersKey, users);
    }
  }
}
