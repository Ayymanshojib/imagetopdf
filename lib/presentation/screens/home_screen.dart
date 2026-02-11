import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'dart:io';
import '../theme/app_theme.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/pdf_service.dart';
import '../../core/models/pdf_settings.dart';
import '../../core/constants/app_constants.dart';
import '../widgets/recent_pdf_card.dart';
import 'image_selection_screen.dart';

/// Home Screen with recent PDFs and main action button
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<RecentPdf> recentPdfs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecentPdfs();
  }

  Future<void> _loadRecentPdfs() async {
    try {
      final pdfs = await StorageService.instance.getRecentPdfs();
      setState(() {
        recentPdfs = pdfs;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _refreshRecentPdfs() async {
    setState(() {
      isLoading = true;
    });
    await _loadRecentPdfs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('PictoPDF'),
        backgroundColor: AppTheme.surfaceColor,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.spacing),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Section
                    _buildHeroSection(),

                    const SizedBox(height: AppConstants.spacing * 2),

                    // Recent PDFs Section
                    _buildRecentPdfsSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return AnimationConfiguration.staggeredList(
      position: 0,
      duration: AppConstants.mediumAnimation,
      child: SlideAnimation(
        verticalOffset: 50.0,
        child: FadeInAnimation(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spacing * 2),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // App Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.picture_as_pdf,
                    size: 40,
                    color: AppTheme.primaryColor,
                  ),
                ),

                const SizedBox(height: AppConstants.spacing),

                // Title
                Text(
                  'Convert Images to PDF',
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: AppConstants.smallSpacing),

                // Subtitle
                Text(
                  'Complete offline conversion with privacy protection',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: AppConstants.spacing * 1.5),

                // Primary Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _navigateToImageSelection,
                    icon: const Icon(Icons.add_photo_alternate),
                    label: const Text('Select Images'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacing * 2,
                        vertical: AppConstants.spacing,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentPdfsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent PDFs',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (recentPdfs.isNotEmpty)
              TextButton.icon(
                onPressed: _refreshRecentPdfs,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Refresh'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.smallSpacing,
                    vertical: AppConstants.smallSpacing / 2,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: AppConstants.spacing),

        // Recent PDFs List
        if (isLoading)
          const Center(child: CircularProgressIndicator())
        else if (recentPdfs.isEmpty)
          _buildEmptyState()
        else
          _buildRecentPdfsList(),
      ],
    );
  }

  Widget _buildEmptyState() {
    return AnimationConfiguration.staggeredList(
      position: 1,
      duration: AppConstants.mediumAnimation,
      child: SlideAnimation(
        verticalOffset: 30.0,
        child: FadeInAnimation(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spacing * 2),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Column(
              children: [
                Icon(Icons.folder_open, size: 48, color: AppTheme.textTertiary),
                const SizedBox(height: AppConstants.spacing),
                Text(
                  'No PDFs yet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppConstants.smallSpacing),
                Text(
                  'Create your first PDF by selecting images',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentPdfsList() {
    return AnimationLimiter(
      child: Column(
        children: List.generate(recentPdfs.length, (index) {
          final pdf = recentPdfs[index];
          return AnimationConfiguration.staggeredList(
            position: index + 1,
            duration: AppConstants.mediumAnimation,
            child: SlideAnimation(
              verticalOffset: 30.0,
              child: FadeInAnimation(
                child: RecentPdfCard(
                  pdf: pdf,
                  onTap: () => _openPdf(pdf),
                  onShare: () => _sharePdf(pdf),
                  onDelete: () => _deletePdf(pdf),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  void _navigateToImageSelection() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const ImageSelectionScreen()),
    );
  }

  void _openPdf(RecentPdf pdf) async {
    try {
      await PdfService.instance.openPdf(pdf.filePath);
    } catch (e) {
      _showErrorSnackBar('Failed to open PDF: $e');
    }
  }

  void _sharePdf(RecentPdf pdf) async {
    try {
      await PdfService.instance.sharePdf(pdf.filePath);
    } catch (e) {
      _showErrorSnackBar('Failed to share PDF: $e');
    }
  }

  void _deletePdf(RecentPdf pdf) async {
    try {
      // Remove from storage
      await StorageService.instance.removeRecentPdf(pdf.id);

      // Delete file
      final file = File(pdf.filePath);
      if (await file.exists()) {
        await file.delete();
      }

      // Refresh list
      await _refreshRecentPdfs();

      _showSuccessSnackBar('PDF deleted successfully');
    } catch (e) {
      _showErrorSnackBar('Failed to delete PDF: $e');
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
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
