import 'package:dartz/dartz.dart';

import '../../../../core/failures.dart';
import '../entities/scan_log.dart';
import '../repositories/nfc_repository.dart';

class SaveScanLog {
  final NFCRepository repository;

  SaveScanLog(this.repository);

  Future<Either<Failure, void>> call(ScanLog log) async {
    return await repository.saveScanLog(log);
  }
}
