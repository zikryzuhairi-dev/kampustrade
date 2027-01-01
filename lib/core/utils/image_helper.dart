import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageHelper {
  static final ImagePicker _picker = ImagePicker();
  static final Map<String, Uint8List> _decodedCache = <String, Uint8List>{};

  /// Picks an image from [source], compresses it for Firestore storage,
  /// and returns a `data:image/jpeg;base64,...` URI (or null if cancelled).
  // AI-assisted: Google Antigravity, see AI Log #4
  static Future<String?> pickAndEncodeImage(
    ImageSource source, {
    double maxDimension = 640,
    int quality = 60,
  }) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: maxDimension,
      maxHeight: maxDimension,
      imageQuality: quality,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    // Guard Firestore 1 MiB document size limit (base64 expands ~33%).
    if (bytes.lengthInBytes > 450 * 1024) {
      throw Exception(
        'Selected image is too large (${(bytes.lengthInBytes / 1024).round()} KB). Please pick a smaller photo.',
      );
    }

    final encoded = base64Encode(bytes);
    final dataUri = 'data:image/jpeg;base64,$encoded';
    _cacheBytes(dataUri, bytes);
    return dataUri;
  }

  /// Shows a bottom sheet letting the user choose Camera or Gallery.
  static Future<String?> showImageSourcePicker(
    BuildContext context, {
    double maxDimension = 640,
    int quality = 60,
  }) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () => Navigator.pop(sheetCtx, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a Photo'),
                onTap: () => Navigator.pop(sheetCtx, ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return null;
    return pickAndEncodeImage(
      source,
      maxDimension: maxDimension,
      quality: quality,
    );
  }

  static bool isDataUri(String value) {
    return value.startsWith('data:image/') && value.contains(',');
  }

  static bool isNetworkUrl(String value) {
    return value.startsWith('http://') || value.startsWith('https://');
  }

  // AI-assisted: Google Antigravity, see AI Log #4
  static Uint8List? decodeDataUri(String dataUri) {
    if (!isDataUri(dataUri)) return null;
    final cached = _decodedCache[dataUri];
    if (cached != null) return cached;

    try {
      final commaIndex = dataUri.indexOf(',');
      final bytes = base64Decode(dataUri.substring(commaIndex + 1));
      _cacheBytes(dataUri, bytes);
      return bytes;
    } catch (_) {
      return null;
    }
  }

  static void _cacheBytes(String key, Uint8List bytes) {
    if (_decodedCache.length > 60) {
      _decodedCache.remove(_decodedCache.keys.first);
    }
    _decodedCache[key] = bytes;
  }
}
