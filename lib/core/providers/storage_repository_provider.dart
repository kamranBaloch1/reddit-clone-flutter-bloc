import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;
import 'package:reddit_clone/core/failure.dart';
import 'package:reddit_clone/core/type_defs.dart';

final storageRepositoryProvider = Provider(
  (ref) => StorageRepository(),
);

class StorageRepository {
  final String cloudName = 'djxvvrqnk';
  final String uploadPreset = 'ml_default';

  FutureEither<String> storeFile({
    required String path, 
    required String id,   
    required File? file,
    required Uint8List? webFile,
  }) async {
    try {
      final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset
        ..fields['public_id'] = id;

      if (kIsWeb) {
        // Web: Upload using bytes
        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            webFile!,
            filename: '$id.jpg',
          ),
        );
      } else {
        // Mobile/Desktop: Upload from file
        request.files.add(
          await http.MultipartFile.fromPath(
            'file',
            file!.path,
          ),
        );
      }

      final response = await request.send();
      final resBody = await response.stream.bytesToString();
      final data = jsonDecode(resBody);

      if (response.statusCode == 200) {
        return right(data['secure_url']);
      } else {
        return left(Failure(data['error']?['message'] ?? 'Cloudinary upload failed'));
      }
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
