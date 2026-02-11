import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import '../models/pdf_settings.dart';

/// Service for generating PDF files from images
class PdfService {
  static PdfService? _instance;
  static PdfService get instance => _instance ??= PdfService._();

  PdfService._();

  /// Generate PDF from list of image paths
  Future<String> generatePdfFromImages(
    List<String> imagePaths,
    PdfSettings settings,
  ) async {
    try {
      // Create PDF document
      final pdf = pw.Document();

      // Get page format based on settings
      final pageFormat = _getPageFormat(
        settings.pageSize,
        settings.orientation,
      );

      // Process each image and add to PDF
      for (int i = 0; i < imagePaths.length; i++) {
        final imagePath = imagePaths[i];
        final imageBytes = await File(imagePath).readAsBytes();

        // Decode and optimize image
        final optimizedImage = await _optimizeImage(
          imageBytes,
          settings.quality,
        );

        // Add page with image
        pdf.addPage(
          pw.Page(
            pageFormat: pageFormat,
            build: (pw.Context context) {
              return pw.Center(
                child: pw.Expanded(
                  child: pw.Image(
                    pw.MemoryImage(optimizedImage),
                    fit: pw.BoxFit.contain,
                  ),
                ),
              );
            },
          ),
        );
      }

      // Save PDF to local storage
      final savedPath = await _savePdf(pdf, settings.fileName);

      return savedPath;
    } catch (e) {
      throw Exception('Failed to generate PDF: $e');
    }
  }

  /// Get PDF page format based on settings
  PdfPageFormat _getPageFormat(String pageSize, String orientation) {
    PdfPageFormat format;

    switch (pageSize) {
      case 'Letter':
        format = PdfPageFormat.letter;
        break;
      case 'Legal':
        format = PdfPageFormat.legal;
        break;
      case 'A4':
      default:
        format = PdfPageFormat.a4;
        break;
    }

    return orientation == 'Landscape' ? format.landscape : format;
  }

  /// Optimize image for PDF
  Future<Uint8List> _optimizeImage(Uint8List imageBytes, int quality) async {
    try {
      // Decode image
      final originalImage = img.decodeImage(imageBytes);
      if (originalImage == null) return imageBytes;

      // Calculate new dimensions if image is too large
      final maxWidth = 1200;
      final maxHeight = 1600;

      int newWidth = originalImage.width;
      int newHeight = originalImage.height;

      if (originalImage.width > maxWidth || originalImage.height > maxHeight) {
        final aspectRatio = originalImage.width / originalImage.height;

        if (originalImage.width > originalImage.height) {
          newWidth = maxWidth;
          newHeight = (maxWidth / aspectRatio).round();
        } else {
          newHeight = maxHeight;
          newWidth = (maxHeight * aspectRatio).round();
        }

        // Resize image
        final resizedImage = img.copyResize(
          originalImage,
          width: newWidth,
          height: newHeight,
          interpolation: img.Interpolation.average,
        );

        // Encode with quality setting
        return Uint8List.fromList(
          img.encodeJpg(resizedImage, quality: quality),
        );
      }

      // Return original if no resize needed
      return imageBytes;
    } catch (e) {
      // Return original bytes if optimization fails
      return imageBytes;
    }
  }

  /// Save PDF to local storage
  Future<String> _savePdf(pw.Document pdf, String fileName) async {
    try {
      // Get application documents directory
      final directory = await getApplicationDocumentsDirectory();
      final pdfsDirectory = Directory(path.join(directory.path, 'PictoPDFs'));

      // Create directory if it doesn't exist
      if (!await pdfsDirectory.exists()) {
        await pdfsDirectory.create(recursive: true);
      }

      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final finalFileName = fileName.isNotEmpty
          ? '$fileName-$timestamp.pdf'
          : 'PDF-$timestamp.pdf';

      final filePath = path.join(pdfsDirectory.path, finalFileName);

      // Save PDF file
      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      return filePath;
    } catch (e) {
      throw Exception('Failed to save PDF: $e');
    }
  }

  /// Get file size in MB
  double getFileSize(String filePath) {
    try {
      final file = File(filePath);
      final bytes = file.lengthSync();
      return bytes / (1024 * 1024); // Convert to MB
    } catch (e) {
      return 0.0;
    }
  }

  /// Share PDF file
  Future<void> sharePdf(String filePath) async {
    try {
      await Share.shareXFiles([XFile(filePath)]);
    } catch (e) {
      throw Exception('Failed to share PDF: $e');
    }
  }

  /// Open PDF file
  Future<void> openPdf(String filePath) async {
    try {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => File(filePath).readAsBytes(),
        name: path.basenameWithoutExtension(filePath),
      );
    } catch (e) {
      throw Exception('Failed to open PDF: $e');
    }
  }
}
