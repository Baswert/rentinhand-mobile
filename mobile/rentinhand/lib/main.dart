import 'package:flutter/material.dart';
import 'app.dart';
import 'core/network/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize API client
  await ApiClient().init();

  runApp(const RentInHandApp());
}
