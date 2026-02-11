import '../constants/app_constants.dart';

/// PDF generation settings model
class PdfSettings {
  final String pageSize;
  final String orientation;
  final String fileName;
  final int quality;

  const PdfSettings({
    this.pageSize = AppConstants.defaultPageSize,
    this.orientation = AppConstants.defaultOrientation,
    this.fileName = '',
    this.quality = 90,
  });

  PdfSettings copyWith({
    String? pageSize,
    String? orientation,
    String? fileName,
    int? quality,
  }) {
    return PdfSettings(
      pageSize: pageSize ?? this.pageSize,
      orientation: orientation ?? this.orientation,
      fileName: fileName ?? this.fileName,
      quality: quality ?? this.quality,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pageSize': pageSize,
      'orientation': orientation,
      'fileName': fileName,
      'quality': quality,
    };
  }

  factory PdfSettings.fromJson(Map<String, dynamic> json) {
    return PdfSettings(
      pageSize: json['pageSize'] ?? AppConstants.defaultPageSize,
      orientation: json['orientation'] ?? AppConstants.defaultOrientation,
      fileName: json['fileName'] ?? '',
      quality: json['quality'] ?? 90,
    );
  }
}

/// Recent PDF information model
class RecentPdf {
  final String id;
  final String fileName;
  final String filePath;
  final DateTime createdAt;
  final int pageCount;
  final double fileSize;

  const RecentPdf({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.createdAt,
    required this.pageCount,
    required this.fileSize,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'filePath': filePath,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'pageCount': pageCount,
      'fileSize': fileSize,
    };
  }

  factory RecentPdf.fromJson(Map<String, dynamic> json) {
    return RecentPdf(
      id: json['id'],
      fileName: json['fileName'],
      filePath: json['filePath'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
      pageCount: json['pageCount'],
      fileSize: json['fileSize'].toDouble(),
    );
  }
}

/// Selected image model
class SelectedImage {
  final String id;
  final String path;
  final int order;
  final DateTime selectedAt;

  const SelectedImage({
    required this.id,
    required this.path,
    required this.order,
    required this.selectedAt,
  });

  SelectedImage copyWith({
    String? id,
    String? path,
    int? order,
    DateTime? selectedAt,
  }) {
    return SelectedImage(
      id: id ?? this.id,
      path: path ?? this.path,
      order: order ?? this.order,
      selectedAt: selectedAt ?? this.selectedAt,
    );
  }
}
