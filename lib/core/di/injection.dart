// lib/core/di/injection.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../network/api_client.dart';

final _storage = const FlutterSecureStorage(
  aOptions: AndroidOptions(encryptedSharedPreferences: true),
);

ApiClient get apiClient => ApiClient(_storage);
FlutterSecureStorage get secureStorage => _storage;
