import 'package:flutter/material.dart';
import 'dart:io';
import '../theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/pdf_settings.dart';
import '../../core/services/pdf_service.dart';
import '../../core/services/storage_service.dart';
import 'success_screen.dart';

/// Screen showing PDF generation progress
class GeneratingScreen extends StatefulWidget {
  final List<String> images;
  final PdfSettings settings;

  const GeneratingScreen({
    super.key,
    required this.images,
    required this.settings,
  });

  @override
  State<GeneratingScreen> createState() => _GeneratingScreenState();
}

class _GeneratingScreenState extends State<GeneratingScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isGenerating = true;
  String _statusMessage = 'Creating your PDF...';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animationController.repeat();

    _generatePdf();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _generatePdf() async {
    try {
      setState(() {
        _statusMessage = 'Processing images...';
      });

      // Simulate processing time for better UX
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _statusMessage = 'Generating PDF...';
      });

      // Generate PDF
      final pdfPath = await PdfService.instance.generatePdfFromImages(
        widget.images,
        widget.settings,
      );

      // Save to recent PDFs
      final file = File(pdfPath);
      final fileSize = await file.length();
      final recentPdf = RecentPdf(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        fileName: widget.settings.fileName,
        filePath: pdfPath,
        createdAt: DateTime.now(),
        pageCount: widget.images.length,
        fileSize: fileSize / (1024 * 1024), // Convert to MB
      );

      await StorageService.instance.addRecentPdf(recentPdf);

      setState(() {
        _isGenerating = false;
        _statusMessage = 'PDF created successfully!';
      });

      // Navigate to success screen after a short delay
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => SuccessScreen(
              pdfPath: pdfPath,
              fileName: widget.settings.fileName,
              pageCount: widget.images.length,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isGenerating = false;
        _statusMessage = 'Failed to create PDF';
      });

      _showErrorDialog(e.toString());
    }
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text('Failed to generate PDF: $error'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacing * 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animation or Icon
              if (_isGenerating)
                _buildLoadingAnimation()
              else
                _buildCompletionIcon(),

              const SizedBox(height: AppConstants.spacing * 2),

              // Status Message
              Text(
                _statusMessage,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppConstants.spacing),

              // Progress Details
              if (_isGenerating) ...[
                Text(
                  'Processing ${widget.images.length} image${widget.images.length == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: AppConstants.smallSpacing),
                Text(
                  '${widget.settings.pageSize} • ${widget.settings.orientation}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppTheme.textTertiary),
                ),
              ],

              const Spacer(),

              // Cancel Button (only while generating)
              if (_isGenerating)
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingAnimation() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),

          // Animated icon
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _animationController.value * 2 * 3.14159,
                child: Icon(
                  Icons.picture_as_pdf,
                  size: 40,
                  color: AppTheme.primaryColor,
                ),
              );
            },
          ),

          // Progress ring
          SizedBox(
            width: 120,
            height: 120,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              backgroundColor: AppTheme.borderColor,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionIcon() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: AppTheme.successColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle, size: 50, color: AppTheme.successColor),
        ],
      ),
    );
  }
}
