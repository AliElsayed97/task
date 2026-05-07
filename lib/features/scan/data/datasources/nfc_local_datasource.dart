import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants.dart';
import '../models/scan_log_model.dart';

abstract class NFCLocalDataSource {
  Future<List<ScanLogModel>> getScanHistory();
  Future<void> saveScanLog(ScanLogModel log);
  Future<void> clearScanHistory();
}

class NFCLocalDataSourceImpl implements NFCLocalDataSource {
  final SharedPreferences sharedPreferences;

  NFCLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<ScanLogModel>> getScanHistory() async {
    final String? data = sharedPreferences.getString(
      AppConstants.scanHistoryKey,
    );
    if (data == null) return [];

    final List<dynamic> list = json.decode(data);
    return list.map((item) => ScanLogModel.fromJson(item)).toList();
  }

  @override
  Future<void> saveScanLog(ScanLogModel log) async {
    final logs = await getScanHistory();
    logs.insert(0, log);

    final String jsonData = json.encode(
      logs.map((log) => log.toJson()).toList(),
    );
    await sharedPreferences.setString(AppConstants.scanHistoryKey, jsonData);
  }

  @override
  Future<void> clearScanHistory() async {
    await sharedPreferences.remove(AppConstants.scanHistoryKey);
  }
}
