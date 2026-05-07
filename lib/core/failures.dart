class Failure {
  final String message;

  const Failure(this.message);

  @override
  String toString() => message;
}

class NfcNotSupportedFailure extends Failure {
  const NfcNotSupportedFailure(String message) : super(message);
}

class NfcReadFailure extends Failure {
  const NfcReadFailure(String message) : super(message);
}

class CacheFailure extends Failure {
  const CacheFailure(String message) : super(message);
}
