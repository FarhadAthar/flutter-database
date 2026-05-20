import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppConstants {
  static const String appName = 'Rated-Sol';
  static const String appVersion = '1.0.0';

  static const String dataBoxName = 'dataBox';
  static const String sharedUsersKey = 'shared_users';
  static const String databaseName = 'app_database.db';
  static const String usersTable = 'users';
  static const String orderByName = 'LOWER(name) ASC';

  static const String logoImagePath = 'assets/images/logo.png';
  static const String backgroundImagePath = 'assets/images/bg1.jpg';
  static const String logoHeroTag = 'logo_hero';

  static const Color primaryColor = Color(0xFF1E88E5);
  static const Color secondaryColor = Color(0xFF42A5F5);
  static const Color accentColor = Color(0xFFFFC107);

  static const Color successColor = Color(0xFF4CAF50);
  static const Color errorColor = Color(0xFFE53935);
  static const Color warningColor = Color(0xFFFF9800);

  static const Color textColor = Color(0xFF212121);
  static const Color hintColor = Color(0xFF757575);
  static const Color cardColor = Colors.white;

  static const Color appBarColor = Color(0xFF4A148C);

  static TextStyle get appBarTitleStyle => TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    fontSize: 22.sp,
  );

  static const Color buttonColor = Color(0xFF4A148C);
  static const double buttonHeight = 55.0;
  static const double buttonRadius = 20.0;

  static TextStyle get buttonTextStyle => TextStyle(
    color: Colors.white,
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
  );

  static TextStyle get inputTextStyle =>
      TextStyle(fontSize: 16.sp, color: textColor);

  static TextStyle get labelTextStyle =>
      TextStyle(fontSize: 15.sp, color: hintColor);

  static TextStyle get headingStyle =>
      TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: textColor);

  static TextStyle get dialogTitleStyle =>
      TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold);

  static TextStyle get dialogContentStyle => TextStyle(fontSize: 16.sp);

  static TextStyle get dialogButtonStyle => TextStyle(fontSize: 16.sp);

  static TextStyle get noImageTextStyle =>
      TextStyle(color: Colors.white70, fontSize: 13.sp);

  static const String nameLabel = 'Name';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Password';

  static const String saveButton = 'Save';
  static const String viewDataButton = 'View Saved Data';

  static const String selectImageSource = 'Select Image Source';
  static const String chooseImageSource =
      'Choose from where you want to pick image';
  static const String gallery = 'Gallery';
  static const String camera = 'Camera';
  static const String noImage = 'No Image';

  static const String saveToDatabase = 'Save To Database';
  static const String whichDatabase = 'Which database do you want to save to?';

  static const String hive = 'Hive';
  static const String sqflite = 'SQflite';
  static const String sharedPref = 'SharedPref';

  static const String successTitle = 'Success';
  static const String errorTitle = 'Error';
  static const String dataSavedTo = 'Data saved to';
  static const String updateData = 'Update Data';
  static const String deleteData = 'Delete Data';
  static const String dataUpdated = 'Data updated successfully';
  static const String dataDeleted = 'Data deleted successfully';
  static const String dataUpdateFailed = 'Data update failed';
  static const String dataDeleteFailed = 'Data delete failed';
  static const String confirmDelete =
      'Are you sure you want to delete this data?';
  static const String cancel = 'Cancel';
  static const String update = 'Update';
  static const String delete = 'Delete';

  static const String nameRequired = 'Please enter your name';
  static const String emailRequired = 'Please enter valid email';
  static const String passwordRequired = 'Please enter password';

  static const String allSavedData = 'All Saved Data';
  static const String searchByName = 'Search by Name';
  static const String noDataFound = 'Koi data nahi mila';
  static const String emailPrefix = 'Email';
  static const String passwordPrefix = 'Password';
}
