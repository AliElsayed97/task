import 'package:dartz/dartz.dart';

import '../../../../core/failures.dart';
import '../entities/scan_log.dart';

abstract class NFCRepository {
  Future<Either<Failure, bool>> checkNfcSupport();
  Future<Either<Failure, String>> scanNfcTag();
  Future<Either<Failure, List<ScanLog>>> getScanHistory();
  Future<Either<Failure, void>> saveScanLog(ScanLog log);
  Future<Either<Failure, void>> clearScanHistory();
}
