import '../../../../../core/date_helper.dart';
import '../../domain/entities/scan_log.dart';

class ScanLogModel {
  final String id;
  final String data;
  final String timestamp;
  final String status;

  const ScanLogModel({
    required this.id,
    required this.data,
    required this.timestamp,
    required this.status,
  });

  factory ScanLogModel.fromEntity(ScanLog entity) {
    return ScanLogModel(
      id: entity.id,
      data: entity.data,
      timestamp: DateHelper.toStorage(entity.timestamp),
      status: entity.status,
    );
  }

  factory ScanLogModel.fromJson(Map<String, dynamic> json) {
    return ScanLogModel(
      id: json['id'] as String,
      data: json['data'] as String,
      timestamp: json['timestamp'] as String,
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'data': data, 'timestamp': timestamp, 'status': status};
  }

  ScanLog toEntity() {
    return ScanLog(
      id: id,
      data: data,
      timestamp: DateHelper.fromStorage(timestamp),
      status: status,
    );
  }
}
