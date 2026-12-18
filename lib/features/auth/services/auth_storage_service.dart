import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/log/services/log_service.dart';
import '../configs/auth_config.dart';
import '../models/auth_stored_account_model.dart';

class AuthStorageService {
  final FlutterSecureStorage storage;
  final LogService logService;

  AuthStorageService({
    required this.storage,
    required this.logService,
  });

  Future<List<AuthStoredAccountModel>> readAccounts() async {
    final String raw = await storage.read(key: AuthConfig.storageAccountsKey) ?? '';
    if (raw.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> items = jsonDecode(raw) as List<dynamic>;
      final List<AuthStoredAccountModel> accounts = [
        for (final dynamic item in items) AuthStoredAccountModel.fromMap(item as Map<String, dynamic>),
      ];
      return accounts.where((AuthStoredAccountModel stored) {
        return !stored.isEmpty;
      }).toList();
    } on FormatException catch (error) {
      logService.send('auth_storage_read_failed error=$error');
      return [];
    } on TypeError catch (error) {
      logService.send('auth_storage_read_failed error=$error');
      return [];
    }
  }

  Future<void> writeAccounts({
    required List<AuthStoredAccountModel> accounts,
  }) async {
    final String raw = jsonEncode([
      for (final AuthStoredAccountModel stored in accounts) stored.toMap(),
    ]);
    await storage.write(key: AuthConfig.storageAccountsKey, value: raw);
  }
}
