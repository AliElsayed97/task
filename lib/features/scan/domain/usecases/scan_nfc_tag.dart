import 'package:dartz/dartz.dart';

import '../../../../core/failures.dart';
import '../repositories/nfc_repository.dart';

class ScanNfcTag {
  final NFCRepository repository;

  ScanNfcTag(this.repository);

  Future<Either<Failure, String>> call() async {
    return await repository.scanNfcTag();
  }
}
