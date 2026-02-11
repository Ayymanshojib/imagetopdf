import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/pdf_service.dart';
import '../widgets/developer_attribution.dart';

/// Screen shown after successful PDF generation
class SuccessScreen extends StatelessWidget {
  final String pdfPath;
  final String fileName;
  final int pageCount;

  const SuccessScreen({
    super.key,
    required this.pdfPath,
    required this.fileName,
    required this.pageCount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacing * 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Success Animation
              _buildSuccessIcon(),

              const SizedBox(height: AppConstants.spacing * 2),

              // Success Message
              Text(
                'PDF Created Successfully!',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppConstants.spacing),

              // PDF Info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.spacing),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadius,
                  ),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.picture_as_pdf,
                      size: 48,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(height: AppConstants.smallSpacing),
                    Text(
                      '$fileName.pdf',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$pageCount pages',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Action Buttons
              Column(
                children: [
                  // Open Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openPdf(context),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open PDF'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacing * 2,
                          vertical: AppConstants.spacing,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacing),

                  // Share Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _sharePdf(context),
                      icon: const Icon(Icons.share),
                      label: const Text('Share PDF'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacing * 2,
                          vertical: AppConstants.spacing,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacing),

                  // Home Button
                  TextButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).popUntil((route) => route.isFirst),
                    child: const Text('Back to Home'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      persistentFooterButtons: const [DeveloperAttribution()],
    );
  }

  Widget _buildSuccessIcon() {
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
          Icon(Icons.check_circle, size: 60, color: AppTheme.successColor),
        ],
      ),
    );
  }

  Future<void> _openPdf(BuildContext context) async {
    try {
      await PdfService.instance.openPdf(pdfPath);
    } catch (e) {
      _showErrorSnackBar(context, 'Failed to open PDF: $e');
    }
  }

  Future<void> _sharePdf(BuildContext context) async {
    try {
      await PdfService.instance.sharePdf(pdfPath);
    } catch (e) {
      _showErrorSnackBar(context, 'Failed to share PDF: $e');
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
    );
  }
}
