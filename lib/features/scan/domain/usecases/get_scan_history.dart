import 'package:dartz/dartz.dart';

import '../../../../core/failures.dart';
import '../entities/scan_log.dart';
import '../repositories/nfc_repository.dart';

class GetScanHistory {
  final NFCRepository repository;

  GetScanHistory(this.repository);

  Future<Either<Failure, List<ScanLog>>> call() async {
    return await repository.getScanHistory();
  }
}
