part of 'nfc_cubit.dart';

abstract class NfcState extends Equatable {
  const NfcState();

  @override
  List<Object?> get props => [];
}

class NfcInitial extends NfcState {}

class NfcCheckingSupport extends NfcState {}

class NfcSupportChecked extends NfcState {
  final bool isSupported;
  const NfcSupportChecked(this.isSupported);
  @override
  List<Object?> get props => [isSupported];
}

class NfcScanning extends NfcState {}

class NfcScanSuccess extends NfcState {
  final String data;
  const NfcScanSuccess(this.data);
  @override
  List<Object?> get props => [data];
}

class NfcScanFailure extends NfcState {
  final String error;
  const NfcScanFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class NfcHistoryLoading extends NfcState {}

class NfcHistoryLoaded extends NfcState {
  final List<ScanLog> logs;
  const NfcHistoryLoaded(this.logs);
  @override
  List<Object?> get props => [logs];
}

class NfcHistoryEmpty extends NfcState {}

class NfcHistoryCleared extends NfcState {}

class NfcError extends NfcState {
  final String message;
  const NfcError(this.message);
  @override
  List<Object?> get props => [message];
}
