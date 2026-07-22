import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../services/database_service.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  static const Color goldColor = Color(0xFFD4AF37);
  static const Color darkBg = Color(0xFF121212);
  static const Color cardBg = Color(0xFF1E1E1E);

  Future<void> _backupData() async {
    try {
      final filePath = await DatabaseService.backupDataToFile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Backup created at $filePath')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Backup failed: $error')));
    }
  }

  Future<void> _restoreData() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.any, allowCompression: false);
      if (result == null || result.files.single.path == null) {
        return;
      }

      final file = File(result.files.single.path!);
      await DatabaseService.restoreDataFromFile(file.path);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Restore completed successfully')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Restore failed: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: cardBg,
        title: const Text('Backup & Restore', style: TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: goldColor),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Keep your boutique data safe and recover it anytime.', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            Card(
              color: cardBg,
              child: ListTile(
                leading: const Icon(Icons.backup, color: goldColor),
                title: const Text('Create Backup', style: TextStyle(color: Colors.white)),
                subtitle: const Text('Export orders, customers, measurements and designs', style: TextStyle(color: Colors.white70)),
                onTap: _backupData,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              color: cardBg,
              child: ListTile(
                leading: const Icon(Icons.restore, color: goldColor),
                title: const Text('Restore from File', style: TextStyle(color: Colors.white)),
                subtitle: const Text('Load the latest backup into the app', style: TextStyle(color: Colors.white70)),
                onTap: _restoreData,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
