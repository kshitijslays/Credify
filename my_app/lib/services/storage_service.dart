import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  final _supabase = Supabase.instance.client;
  static const String _bucketName = 'post_media';

  /// Uploads a file and returns the public download URL
  Future<String> uploadFile({
    required String path,
    required File file,
  }) async {
    await _supabase.storage.from(_bucketName).upload(
          path,
          file,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );
    return _supabase.storage.from(_bucketName).getPublicUrl(path);
  }

  /// Uploads image data (bytes) and returns the public download URL
  Future<String> uploadBytes({
    required String path,
    required List<int> bytes,
    String? contentType,
  }) async {
    final uint8List = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);

    await _supabase.storage.from(_bucketName).uploadBinary(
          path,
          uint8List,
          fileOptions: FileOptions(
            contentType: contentType,
            cacheControl: '3600',
            upsert: true,
          ),
        );

    return _supabase.storage.from(_bucketName).getPublicUrl(path);
  }

  /// Deletes a file from storage
  Future<void> deleteFile(String path) async {
    await _supabase.storage.from(_bucketName).remove([path]);
  }

  /// Gets download URL for an existing file
  Future<String> getDownloadUrl(String path) async {
    return _supabase.storage.from(_bucketName).getPublicUrl(path);
  }
}
