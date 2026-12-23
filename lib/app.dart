import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/bindings/app_binding.dart';
import 'package:jewellery_app/routes/routes.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/themes/app_theme.dart';

class NileaApp extends StatelessWidget {
  const NileaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Nila',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: AppBinding(),
      initialRoute: Routes.homeScreen,
      getPages: AppRoutes.routes,
    );
  }
}