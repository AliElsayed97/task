import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/scan_log.dart';
import '../../../domain/usecases/clear_scan_history.dart';
import '../../../domain/usecases/get_scan_history.dart';
import '../../../domain/usecases/is_nfc_supported.dart';
import '../../../domain/usecases/save_scan_log.dart';
import '../../../domain/usecases/scan_nfc_tag.dart';

part 'nfc_state.dart';

class NfcCubit extends Cubit<NfcState> {
  final IsNfcSupported isNfcSupported;
  final ScanNfcTag scanNfcTag;
  final GetScanHistory getScanHistory;
  final SaveScanLog saveScanLog;
  final ClearScanHistory clearScanHistory;

  NfcCubit({
    required this.isNfcSupported,
    required this.scanNfcTag,
    required this.getScanHistory,
    required this.saveScanLog,
    required this.clearScanHistory,
  }) : super(NfcInitial());

  Future<void> checkNfcSupport() async {
    emit(NfcCheckingSupport());

    final result = await isNfcSupported();

    result.fold(
      (failure) {
        emit(NfcError(failure.message));
      },
      (isSupported) {
        emit(NfcSupportChecked(isSupported));
      },
    );
  }

  Future<void> scanNfc() async {
    emit(NfcScanning());

    final result = await scanNfcTag();

    await result.fold(
      (failure) async {
        emit(NfcScanFailure(failure.message));
        await _saveLog('Failed: ${failure.message}', 'fail');
      },
      (data) async {
        emit(NfcScanSuccess(data));
        await _saveLog(data, 'success');
      },
    );
  }

  Future<void> _saveLog(String data, String status) async {
    final log = ScanLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      data: data,
      timestamp: DateTime.now(),
      status: status,
    );
    await saveScanLog(log);
  }

  Future<void> loadHistory() async {
    emit(NfcHistoryLoading());

    final result = await getScanHistory();

    result.fold((failure) => emit(NfcError(failure.message)), (logs) {
      if (logs.isEmpty) {
        emit(NfcHistoryEmpty());
      } else {
        emit(NfcHistoryLoaded(logs));
      }
    });
  }

  Future<void> clearHistory() async {
    final result = await clearScanHistory();

    result.fold((failure) => emit(NfcError(failure.message)), (_) {
      emit(NfcHistoryCleared());
      loadHistory();
    });
  }

  void resetScanState() {
    checkNfcSupport();
  }

  void refresh() {
    checkNfcSupport();
    loadHistory();
  }
}
