import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class LocalFileStorageService {
  static final LocalFileStorageService _instance = LocalFileStorageService._internal();
  factory LocalFileStorageService() => _instance;
  LocalFileStorageService._internal();

  Future<String> getAppDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<String> uploadFile(File file, String storagePath) async {
    try {
      final appDir = await getAppDirectory();
      final fileName = path.basename(file.path);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final newFileName = '${timestamp}_$fileName';
      
      // Create directory structure
      final fullPath = path.join(appDir, storagePath);
      final directory = Directory(fullPath);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // Copy file to new location
      final newPath = path.join(fullPath, newFileName);
      await file.copy(newPath);

      // Return the local path as a "URL"
      return newPath;
    } catch (e) {
      print('Error uploading file: $e');
      rethrow;
    }
  }

  Future<void> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error deleting file: $e');
    }
  }

  // Simulate upload progress
  Stream<double> uploadFileWithProgress(File file, String storagePath) async* {
    final fileSize = await file.length();
    const chunkSize = 1024 * 100; // 100KB chunks
    var uploaded = 0;

    while (uploaded < fileSize) {
      await Future.delayed(const Duration(milliseconds: 50));
      uploaded = (uploaded + chunkSize).clamp(0, fileSize);
      yield uploaded / fileSize;
    }

    // Actually upload the file
    await uploadFile(file, storagePath);
  }

  Future<String> uploadPostImage(String communityId, String userId, File file) async {
    return uploadFile(file, 'postImages/$communityId/$userId');
  }

  Future<String> uploadCommunityHeadImage(String communityId, File file) async {
    return uploadFile(file, 'communityHeads/$communityId');
  }
}