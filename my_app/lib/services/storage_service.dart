import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads a file and returns the download URL
  Future<String> uploadFile({
    required String path,
    required File file,
  }) async {
    final ref = _storage.ref().child(path);
    final uploadTask = await ref.putFile(file);
    return await uploadTask.ref.getDownloadURL();
  }

  /// Uploads image data (bytes) and returns the download URL
  Future<String> uploadBytes({
    required String path,
    required List<int> bytes,
    String contentType = 'image/jpeg',
  }) async {
    final ref = _storage.ref().child(path);
    final metadata = SettableMetadata(contentType: contentType);
    final uploadTask = await ref.putData(
      bytes is! Uint8List ? Uint8List.fromList(bytes) : bytes,
      metadata,
    );
    return await uploadTask.ref.getDownloadURL();
  }

  /// Deletes a file from storage
  Future<void> deleteFile(String path) async {
    await _storage.ref().child(path).delete();
  }

  /// Gets download URL for an existing file
  Future<String> getDownloadUrl(String path) async {
    return await _storage.ref().child(path).getDownloadURL();
  }
}
