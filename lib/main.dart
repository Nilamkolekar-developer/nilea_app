import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jewellery_app/services/account_storage.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await AccountStorage.removeOldPhotos();
  runApp(const NileaApp());
}