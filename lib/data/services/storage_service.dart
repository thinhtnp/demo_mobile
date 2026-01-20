import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ================= UPLOAD SINGLE IMAGE =================
  Future<String> uploadImage({
    required File file,
    required String folder,
  }) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${basename(file.path)}';

      final ref = _storage.ref('$folder/$fileName');

      final taskSnapshot = await ref.putFile(file);
      return await taskSnapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Upload image failed: $e');
    }
  }

  // ================= UPLOAD MULTIPLE IMAGES =================
  Future<List<String>> uploadImages({
    required List<File> files,
    required String folder,
  }) async {
    List<String> urls = [];

    for (final file in files) {
      final url = await uploadImage(file: file, folder: folder);
      urls.add(url);
    }

    return urls;
  }

  // ================= DELETE IMAGE (OPTIONAL) =================
  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (_) {
      // ignore delete error
    }
  }
}
