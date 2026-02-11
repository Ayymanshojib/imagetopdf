import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:vibration/vibration.dart';
import '../theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/pdf_settings.dart';
import 'pdf_settings_screen.dart';
import 'generating_screen.dart';

/// Screen for selecting and ordering images for PDF conversion
class ImageSelectionScreen extends StatefulWidget {
  const ImageSelectionScreen({super.key});

  @override
  State<ImageSelectionScreen> createState() => _ImageSelectionScreenState();
}

class _ImageSelectionScreenState extends State<ImageSelectionScreen> {
  List<SelectedImage> selectedImages = [];
  List<AssetEntity> availableImages = [];
  bool isLoading = true;
  bool isSelecting = false;

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async {
    try {
      // Request permissions
      final permission = await PhotoManager.requestPermissionExtend();
      if (!permission.isAuth) {
        _showPermissionDenied();
        return;
      }

      // Load images from gallery
      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
      );
      if (albums.isNotEmpty) {
        final recentAlbum = albums.first;
        final images = await recentAlbum.getAssetListPaged(page: 0, size: 50);

        setState(() {
          availableImages = images;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showErrorSnackBar('Failed to load images: $e');
    }
  }

  Future<void> _pickImagesFromCamera() async {
    try {
      final picker = ImagePicker();
      final images = await picker.pickMultiImage();

      if (images.isNotEmpty) {
        for (int i = 0; i < images.length; i++) {
          final image = images[i];
          final selectedImage = SelectedImage(
            id: DateTime.now().millisecondsSinceEpoch.toString() + i.toString(),
            path: image.path,
            order: selectedImages.length + 1,
            selectedAt: DateTime.now(),
          );
          selectedImages.add(selectedImage);
        }

        await _triggerHapticFeedback();
        setState(() {});
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick images: $e');
    }
  }

  void _toggleImageSelection(AssetEntity image) {
    setState(() {
      final isSelected = selectedImages.any((img) => img.path == image.id);

      if (isSelected) {
        // Remove image and update orders
        selectedImages.removeWhere((img) => img.path == image.id);
        _updateImageOrders();
      } else {
        // Add image
        final selectedImage = SelectedImage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          path: image.id,
          order: selectedImages.length + 1,
          selectedAt: DateTime.now(),
        );
        selectedImages.add(selectedImage);
      }
    });

    _triggerHapticFeedback();
  }

  void _updateImageOrders() {
    for (int i = 0; i < selectedImages.length; i++) {
      selectedImages[i] = selectedImages[i].copyWith(order: i + 1);
    }
  }

  void _reorderImages(int oldIndex, int newIndex) {
    setState(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = selectedImages.removeAt(oldIndex);
      selectedImages.insert(newIndex, item);
      _updateImageOrders();
    });

    _triggerHapticFeedback();
  }

  void _removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
      _updateImageOrders();
    });

    _triggerHapticFeedback();
  }

  Future<void> _navigateToSettings() async {
    final settings = await Navigator.of(context).push<PdfSettings>(
      MaterialPageRoute(builder: (context) => const PdfSettingsScreen()),
    );

    if (settings != null) {
      // Navigate to generating screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => GeneratingScreen(
            images: selectedImages.map((img) => img.path).toList(),
            settings: settings,
          ),
        ),
      );
    }
  }

  Future<void> _triggerHapticFeedback() async {
    try {
      await Vibration.vibrate(duration: 50);
    } catch (e) {
      // Ignore haptic feedback errors
    }
  }

  void _showPermissionDenied() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text('Please grant gallery access to select images.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              PhotoManager.openSetting();
            },
            child: const Text('Settings'),
          ),
        ],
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('Select Images (${selectedImages.length})'),
        backgroundColor: AppTheme.surfaceColor,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          if (selectedImages.isNotEmpty)
            IconButton(
              onPressed: _navigateToSettings,
              icon: const Icon(Icons.arrow_forward),
              tooltip: 'Next',
            ),
        ],
      ),
      body: Column(
        children: [
          // Selected Images Section
          if (selectedImages.isNotEmpty) _buildSelectedImagesSection(),

          // Available Images Section
          Expanded(child: _buildAvailableImagesSection()),
        ],
      ),
      bottomNavigationBar: _buildBottomActionBar(),
    );
  }

  Widget _buildSelectedImagesSection() {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(AppConstants.spacing),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border(bottom: BorderSide(color: AppTheme.borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selected Images (${selectedImages.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.smallSpacing),
          Expanded(
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: selectedImages.length,
              onReorder: _reorderImages,
              itemBuilder: (context, index) {
                final image = selectedImages[index];
                return Container(
                  key: ValueKey(image.id),
                  width: 80,
                  margin: const EdgeInsets.only(
                    right: AppConstants.smallSpacing,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.primaryColor),
                  ),
                  child: Stack(
                    children: [
                      // Image thumbnail
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: AppTheme.backgroundColor,
                        ),
                        child: const Icon(
                          Icons.image,
                          color: AppTheme.textTertiary,
                        ),
                      ),

                      // Order badge
                      Positioned(
                        top: 4,
                        left: 4,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${image.order}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Remove button
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: AppTheme.errorColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableImagesSection() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (availableImages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 64,
              color: AppTheme.textTertiary,
            ),
            const SizedBox(height: AppConstants.spacing),
            Text(
              'No images found',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              'Take some photos to get started',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return AnimationLimiter(
      child: GridView.builder(
        padding: const EdgeInsets.all(AppConstants.spacing),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: AppConstants.gridCrossAxisCount,
          childAspectRatio: AppConstants.gridChildAspectRatio,
          crossAxisSpacing: AppConstants.gridSpacing,
          mainAxisSpacing: AppConstants.gridSpacing,
        ),
        itemCount: availableImages.length,
        itemBuilder: (context, index) {
          final image = availableImages[index];
          final isSelected = selectedImages.any((img) => img.path == image.id);

          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: AppConstants.mediumAnimation,
            columnCount: AppConstants.gridCrossAxisCount,
            child: ScaleAnimation(
              child: FadeInAnimation(
                child: GestureDetector(
                  onTap: () => _toggleImageSelection(image),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected
                          ? Border.all(color: AppTheme.primaryColor, width: 3)
                          : null,
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Image
                        FutureBuilder<Uint8List?>(
                          future: image.thumbnailData,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                    ConnectionState.done &&
                                snapshot.data != null) {
                              return Image.memory(
                                snapshot.data!,
                                fit: BoxFit.cover,
                              );
                            }
                            return Container(
                              color: AppTheme.backgroundColor,
                              child: const Icon(
                                Icons.image,
                                color: AppTheme.textTertiary,
                              ),
                            );
                          },
                        ),

                        // Selection overlay
                        if (isSelected)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.check_circle,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacing),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Camera button
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickImagesFromCamera,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Camera'),
              ),
            ),

            const SizedBox(width: AppConstants.spacing),

            // Gallery button
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickImagesFromCamera,
                icon: const Icon(Icons.photo_library),
                label: const Text('Gallery'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
