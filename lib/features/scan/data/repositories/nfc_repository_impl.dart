import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:nfc_manager/nfc_manager.dart';

import '../../../../core/constants.dart';
import '../../../../core/failures.dart';
import '../../domain/entities/scan_log.dart';
import '../../domain/repositories/nfc_repository.dart';
import '../datasources/nfc_local_datasource.dart';
import '../models/scan_log_model.dart';

class NFCRepositoryImpl implements NFCRepository {
  final NFCLocalDataSource localDataSource;

  NFCRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, bool>> checkNfcSupport() async {
    try {
      final isAvailable = await NfcManager.instance.isAvailable();
      return Right(isAvailable);
    } catch (e) {
      return Left(NfcNotSupportedFailure('NFC check failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> scanNfcTag() async {
    try {
      final isAvailable = await NfcManager.instance.isAvailable();
      if (!isAvailable) {
        return Left(
          NfcNotSupportedFailure('NFC is not available on this device'),
        );
      }

      final completer = Completer<String>();

      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          try {
            String? data = _parseTagData(tag);

            if (data == null || data.isEmpty) {
              completer.completeError('No readable data found on tag');
            } else {
              completer.complete(data);
            }
          } catch (e) {
            completer.completeError('Error parsing tag: $e');
          } finally {
            await NfcManager.instance.stopSession();
          }
        },
        onError: (NfcError error) async {
          if (!completer.isCompleted) {
            completer.completeError(error.message);
          }
        },
      );

      final result = await completer.future.timeout(
        Duration(seconds: AppConstants.nfcScanTimeout),
        onTimeout: () => throw Exception('Scan timeout - please try again'),
      );

      return Right(result);
    } catch (e) {
      return Left(NfcReadFailure(e.toString()));
    }
  }

  String? _parseTagData(NfcTag tag) {
    try {
      final ndef = Ndef.from(tag);
      if (ndef != null && ndef.cachedMessage != null) {
        final records = ndef.cachedMessage!.records;
        if (records.isNotEmpty) {
          final payload = records[0].payload;
          final decoded = _decodeNdefPayload(payload);
          if (decoded != 'Unable to decode' && decoded != 'Empty tag') {
            return decoded;
          }
        }
      }

      final List<int>? identifier =
          tag.data['nfca']?['identifier'] ??
          tag.data['mifare']?['identifier'] ??
          tag.data['isodep']?['identifier'] ??
          tag.data['mifareultralight']?['identifier'] ??
          tag.data['nfcv']?['identifier'] ??
          tag.data['nfcb']?['identifier'] ??
          tag.data['nfcf']?['identifier'] ??
          tag.data['identifier'];

      if (identifier != null && identifier.isNotEmpty) {
        return 'Tag ID: ${identifier.map((e) => e.toRadixString(16).padLeft(2, '0')).join(':').toUpperCase()}';
      }

      final techList = tag.data['techs'];
      if (techList is List && techList.isNotEmpty) {
        return 'NFC Tag (${techList.first.toString().split('.').last})';
      }

      return null;
    } catch (e) {
      return 'Parse Error: ${e.toString()}';
    }
  }

  String _decodeNdefPayload(List<int> payload) {
    try {
      if (payload.isEmpty) return 'Empty tag';

      final status = payload[0];
      final languageCodeLength = status & 0x3F;

      if (payload.length > 1 + languageCodeLength) {
        final textBytes = payload.sublist(1 + languageCodeLength);
        return String.fromCharCodes(
          textBytes,
        ).replaceAll(RegExp(r'[^\x20-\x7E]'), '');
      }

      return 'Data: ${payload.length} bytes';
    } catch (e) {
      return 'Unable to decode';
    }
  }

  @override
  Future<Either<Failure, List<ScanLog>>> getScanHistory() async {
    try {
      final models = await localDataSource.getScanHistory();
      final entities = models.map((model) => model.toEntity()).toList();
      return Right(entities);
    } catch (e) {
      return Left(CacheFailure('Failed to load history'));
    }
  }

  @override
  Future<Either<Failure, void>> saveScanLog(ScanLog log) async {
    try {
      final model = ScanLogModel.fromEntity(log);
      await localDataSource.saveScanLog(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to save log'));
    }
  }

  @override
  Future<Either<Failure, void>> clearScanHistory() async {
    try {
      await localDataSource.clearScanHistory();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to clear logs'));
    }
  }
}
