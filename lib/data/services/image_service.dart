import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class ImageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  /// Upload 1 ảnh và trả về URL
  Future<String> uploadImage({
    required File file,
    required String folder,
  }) async {
    try {
      final String fileName = '${_uuid.v4()}.jpg';
      final Reference ref = _storage.ref().child('$folder/$fileName');

      final UploadTask uploadTask = ref.putFile(file);
      final TaskSnapshot snapshot = await uploadTask;

      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  /// Upload nhiều ảnh và trả về List URL
  Future<List<String>> uploadMultipleImages({
    required List<File> files,
    required String folder,
  }) async {
    List<String> urls = [];

    try {
      for (final file in files) {
        final String url = await uploadImage(
          file: file,
          folder: folder,
        );
        urls.add(url);
      }
      return urls;
    } catch (e) {
      rethrow;
    }
  }
}
