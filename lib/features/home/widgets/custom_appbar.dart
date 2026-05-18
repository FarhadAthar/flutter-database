import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/constants/app_constants.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: AppConstants.appBarTitleStyle),
      backgroundColor: AppConstants.appBarColor,
      centerTitle: true,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
