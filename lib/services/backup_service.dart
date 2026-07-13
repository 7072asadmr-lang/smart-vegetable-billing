import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../config/app_config.dart';
import '../models/backup_metadata.dart';

class BackupService {
  Future<BackupMetadata> backup({required int invoiceCount, required int productCount}) async {
    final appDir = await getApplicationDocumentsDirectory();
    final source = File(p.join(appDir.path, AppConfig.databaseName));
    if (!source.existsSync()) throw StateError('Database file was not found');
    final backupDir = Directory(p.join(appDir.path, 'backups'));
    if (!backupDir.existsSync()) backupDir.createSync(recursive: true);
    final target = File(p.join(backupDir.path, 'smart_billing_backup_${DateTime.now().millisecondsSinceEpoch}.db'));
    await source.copy(target.path);
    final size = await target.length();
    if (size <= 0) throw StateError('Backup verification failed');
    return BackupMetadata(path: target.path, createdAt: DateTime.now(), invoiceCount: invoiceCount, productCount: productCount, sizeBytes: size);
  }

  Future<File?> pickRestoreFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any, allowMultiple: false);
    final path = result?.files.single.path;
    return path == null ? null : File(path);
  }
}
