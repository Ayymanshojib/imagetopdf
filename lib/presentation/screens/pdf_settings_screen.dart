import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/pdf_settings.dart';
import '../../core/services/storage_service.dart';
import '../widgets/developer_attribution.dart';

/// Screen for configuring PDF settings before generation
class PdfSettingsScreen extends StatefulWidget {
  const PdfSettingsScreen({super.key});

  @override
  State<PdfSettingsScreen> createState() => _PdfSettingsScreenState();
}

class _PdfSettingsScreenState extends State<PdfSettingsScreen> {
  late TextEditingController _fileNameController;
  late String _selectedPageSize;
  late String _selectedOrientation;
  late int _quality;

  @override
  void initState() {
    super.initState();
    _fileNameController = TextEditingController(text: 'My PDF');
    _selectedPageSize = AppConstants.defaultPageSize;
    _selectedOrientation = AppConstants.defaultOrientation;
    _quality = 90;

    _loadSavedSettings();
  }

  Future<void> _loadSavedSettings() async {
    try {
      final savedSettings = await StorageService.instance.getPdfSettings();
      setState(() {
        _fileNameController.text = savedSettings.fileName.isNotEmpty
            ? savedSettings.fileName
            : 'My PDF';
        _selectedPageSize = savedSettings.pageSize;
        _selectedOrientation = savedSettings.orientation;
        _quality = savedSettings.quality;
      });
    } catch (e) {
      // Use default settings if loading fails
    }
  }

  Future<void> _saveSettings() async {
    try {
      final settings = PdfSettings(
        fileName: _fileNameController.text.trim(),
        pageSize: _selectedPageSize,
        orientation: _selectedOrientation,
        quality: _quality,
      );

      await StorageService.instance.savePdfSettings(settings);
    } catch (e) {
      // Continue even if saving fails
    }
  }

  void _generatePdf() {
    if (_fileNameController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter a file name');
      return;
    }

    _saveSettings();

    final settings = PdfSettings(
      fileName: _fileNameController.text.trim(),
      pageSize: _selectedPageSize,
      orientation: _selectedOrientation,
      quality: _quality,
    );

    Navigator.of(context).pop(settings);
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

  @override
  void dispose() {
    _fileNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('PDF Settings'),
        backgroundColor: AppTheme.surfaceColor,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          TextButton(onPressed: _generatePdf, child: const Text('Generate')),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // File Name Section
            _buildSection(
              title: 'File Name',
              child: TextField(
                controller: _fileNameController,
                decoration: const InputDecoration(
                  hintText: 'Enter PDF file name',
                  prefixIcon: Icon(Icons.description),
                ),
                textCapitalization: TextCapitalization.words,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s_-]')),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacing * 2),

            // Page Size Section
            _buildSection(
              title: 'Page Size',
              child: Column(
                children: AppConstants.pageSizes.map((size) {
                  return RadioListTile<String>(
                    title: Text(size),
                    value: size,
                    groupValue: _selectedPageSize,
                    onChanged: (value) {
                      setState(() {
                        _selectedPageSize = value!;
                      });
                    },
                    activeColor: AppTheme.primaryColor,
                    contentPadding: EdgeInsets.zero,
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: AppConstants.spacing * 2),

            // Orientation Section
            _buildSection(
              title: 'Orientation',
              child: Column(
                children: AppConstants.orientations.map((orientation) {
                  return RadioListTile<String>(
                    title: Text(orientation),
                    value: orientation,
                    groupValue: _selectedOrientation,
                    onChanged: (value) {
                      setState(() {
                        _selectedOrientation = value!;
                      });
                    },
                    activeColor: AppTheme.primaryColor,
                    contentPadding: EdgeInsets.zero,
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: AppConstants.spacing * 2),

            // Quality Section
            _buildSection(
              title: 'Image Quality',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quality: $_quality%',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppConstants.smallSpacing),
                  Slider(
                    value: _quality.toDouble(),
                    min: 50,
                    max: 100,
                    divisions: 10,
                    activeColor: AppTheme.primaryColor,
                    onChanged: (value) {
                      setState(() {
                        _quality = value.round();
                      });
                    },
                  ),
                  Text(
                    'Higher quality means larger file size',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacing * 2),

            // Preview Section
            _buildSection(
              title: 'Preview',
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadius,
                  ),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.picture_as_pdf,
                        size: 48,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(height: AppConstants.smallSpacing),
                      Text(
                        '${_fileNameController.text.trim()}.pdf',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_selectedPageSize • $_selectedOrientation',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppConstants.spacing * 3),

            // Generate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _generatePdf,
                child: const Text('Generate PDF'),
              ),
            ),
          ],
        ),
      ),
      persistentFooterButtons: const [DeveloperAttribution()],
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.spacing),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppConstants.spacing),
          child,
        ],
      ),
    );
  }
}
