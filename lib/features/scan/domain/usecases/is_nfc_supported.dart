import 'package:dartz/dartz.dart';

import '../../../../core/failures.dart';
import '../repositories/nfc_repository.dart';

class IsNfcSupported {
  final NFCRepository repository;

  IsNfcSupported(this.repository);

  Future<Either<Failure, bool>> call() async {
    return await repository.checkNfcSupport();
  }
}
