import 'package:dartz/dartz.dart';

import '../../../../core/failures.dart';
import '../repositories/nfc_repository.dart';

class ClearScanHistory {
  final NFCRepository repository;

  ClearScanHistory(this.repository);

  Future<Either<Failure, void>> call() async {
    return await repository.clearScanHistory();
  }
}
