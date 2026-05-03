import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CloudinaryService {
  static const String cloudName = 'dqmyiedvi';
  static const String uploadPreset = 'parliament_uploads';

  Future<Map<String, String>?> uploadFile({
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    try {
      final ext = fileName.split('.').last.toLowerCase();

      // Set correct resource type per file type
      String resourceType;
      if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext)) {
        resourceType = 'image';
      } else if (['mp4', 'mov', 'avi'].contains(ext)) {
        resourceType = 'video';
      } else {
        // PDF, DOCX, XLSX all go as 'raw'
        resourceType = 'raw';
      }

      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/$resourceType/upload',
      );

      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(
          http.MultipartFile.fromBytes('file', fileBytes, filename: fileName),
        );

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final json = jsonDecode(responseBody);

      if (response.statusCode == 200) {
        final String fileUrl = json['secure_url'];
        return {
          'url': fileUrl,
          'fileName': fileName,
          'resourceType': resourceType,
          'ext': ext,
        };
      } else {
        debugPrint('Cloudinary error: $responseBody');
        return null;
      }
    } catch (e) {
      debugPrint('Upload exception: $e');
      return null;
    }
  }
}
