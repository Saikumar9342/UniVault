import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;
  final _uuid = const Uuid();

  // ── Upload ─────────────────────────────────────────
  Future<({String url, String fileName, int size, String type})> uploadFile({
    required String uid,
    required File file,
    required String folder,
    void Function(double progress)? onProgress,
  }) async {
    final ext      = p.extension(file.path).replaceAll('.', '');
    final fileName = '${_uuid.v4()}.$ext';
    final path     = 'users/$uid/$folder/$fileName';
    final ref      = _storage.ref().child(path);
    final size     = await file.length();

    final task = ref.putFile(
      file,
      SettableMetadata(contentType: _mimeType(ext)),
    );

    if (onProgress != null) {
      task.snapshotEvents.listen((snap) {
        if (snap.totalBytes > 0) {
          onProgress(snap.bytesTransferred / snap.totalBytes);
        }
      });
    }

    await task;
    final url = await ref.getDownloadURL();
    return (url: url, fileName: fileName, size: size, type: ext);
  }

  // ── Delete ─────────────────────────────────────────
  Future<void> deleteFile(String uid, String folder, String fileName) async {
    final path = 'users/$uid/$folder/$fileName';
    await _storage.ref().child(path).delete();
  }

  // ── Delete by URL ──────────────────────────────────
  Future<void> deleteByUrl(String url) async {
    await _storage.refFromURL(url).delete();
  }

  // ── Mime ───────────────────────────────────────────
  String _mimeType(String ext) => switch (ext.toLowerCase()) {
        'pdf'  => 'application/pdf',
        'jpg'  => 'image/jpeg',
        'jpeg' => 'image/jpeg',
        'png'  => 'image/png',
        'webp' => 'image/webp',
        'csv'  => 'text/csv',
        _      => 'application/octet-stream',
      };
}
