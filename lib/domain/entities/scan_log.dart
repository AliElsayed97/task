import 'package:equatable/equatable.dart';

class ScanLog extends Equatable {
  final String id;
  final String data;
  final DateTime timestamp;
  final String status;

  const ScanLog({
    required this.id,
    required this.data,
    required this.timestamp,
    required this.status,
  });

  @override
  List<Object?> get props => [id, data, timestamp, status];
}
