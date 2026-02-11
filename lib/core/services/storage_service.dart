import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../models/pdf_settings.dart';

/// Service for local data storage
class StorageService {
  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._();
  
  StorageService._();

  SharedPreferences? _prefs;

  /// Initialize storage service
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Save recent PDFs list
  Future<void> saveRecentPdfs(List<RecentPdf> pdfs) async {
    try {
      await _ensureInitialized();
      
      final jsonList = pdfs.map((pdf) => pdf.toJson()).toList();
      await _prefs!.setStringList(
        AppConstants.recentPdfsKey,
        jsonList.map((json) => jsonEncode(json)).toList(),
      );
    } catch (e) {
      throw Exception('Failed to save recent PDFs: $e');
    }
  }

  /// Get recent PDFs list
  Future<List<RecentPdf>> getRecentPdfs() async {
    try {
      await _ensureInitialized();
      
      final jsonStrings = _prefs!.getStringList(AppConstants.recentPdfsKey) ?? [];
      
      return jsonStrings.map((jsonString) {
        final json = jsonDecode(jsonString);
        return RecentPdf.fromJson(json);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Add PDF to recent list
  Future<void> addRecentPdf(RecentPdf pdf) async {
    try {
      final recentPdfs = await getRecentPdfs();
      
      // Remove if already exists
      recentPdfs.removeWhere((p) => p.id == pdf.id);
      
      // Add to beginning
      recentPdfs.insert(0, pdf);
      
      // Keep only last 20 PDFs
      if (recentPdfs.length > 20) {
        recentPdfs.removeRange(20, recentPdfs.length);
      }
      
      await saveRecentPdfs(recentPdfs);
    } catch (e) {
      throw Exception('Failed to add recent PDF: $e');
    }
  }

  /// Remove PDF from recent list
  Future<void> removeRecentPdf(String pdfId) async {
    try {
      final recentPdfs = await getRecentPdfs();
      recentPdfs.removeWhere((pdf) => pdf.id == pdfId);
      await saveRecentPdfs(recentPdfs);
    } catch (e) {
      throw Exception('Failed to remove recent PDF: $e');
    }
  }

  /// Clear all recent PDFs
  Future<void> clearRecentPdfs() async {
    try {
      await _ensureInitialized();
      await _prefs!.remove(AppConstants.recentPdfsKey);
    } catch (e) {
      throw Exception('Failed to clear recent PDFs: $e');
    }
  }

  /// Save PDF settings
  Future<void> savePdfSettings(PdfSettings settings) async {
    try {
      await _ensureInitialized();
      
      final json = jsonEncode(settings.toJson());
      await _prefs!.setString(AppConstants.settingsKey, json);
    } catch (e) {
      throw Exception('Failed to save PDF settings: $e');
    }
  }

  /// Get PDF settings
  Future<PdfSettings> getPdfSettings() async {
    try {
      await _ensureInitialized();
      
      final jsonString = _prefs!.getString(AppConstants.settingsKey);
      if (jsonString == null) return const PdfSettings();
      
      final json = jsonDecode(jsonString);
      return PdfSettings.fromJson(json);
    } catch (e) {
      return const PdfSettings();
    }
  }

  /// Clear all app data
  Future<void> clearAllData() async {
    try {
      await _ensureInitialized();
      await _prefs!.clear();
    } catch (e) {
      throw Exception('Failed to clear all data: $e');
    }
  }

  /// Ensure SharedPreferences is initialized
  Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await init();
    }
  }
}
