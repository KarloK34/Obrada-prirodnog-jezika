import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// Servis za snimanje audio
class RecordingService {
  final AudioRecorder _recorder = AudioRecorder();
  String? _currentRecordingPath;

  /// Provjeri i zatraži dozvole za mikrofon
  Future<bool> requestPermissions() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// Provjeri ima li aplikacija dozvole za mikrofon
  Future<bool> hasPermission() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  /// Započni snimanje
  Future<bool> startRecording() async {
    try {
      // Provjeri dozvole
      if (!await hasPermission()) {
        final granted = await requestPermissions();
        if (!granted) {
          return false;
        }
      }

      // Provjeri je li već u tijeku snimanje
      if (await _recorder.isRecording()) {
        return false;
      }

      // Kreiraj privremenu datoteku za snimanje
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _currentRecordingPath = path.join(
        directory.path,
        'voicebrief_$timestamp.wav',
      );

      // Započni snimanje u WAV formatu
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000, // Whisper preporučuje 16kHz
          bitRate: 128000,
        ),
        path: _currentRecordingPath!,
      );

      return true;
    } catch (e) {
      print('Error starting recording: $e');
      return false;
    }
  }

  /// Zaustavi snimanje i vrati audio file
  Future<File?> stopRecording() async {
    try {
      if (!await _recorder.isRecording()) {
        return null;
      }

      final path = await _recorder.stop();
      if (path == null || path.isEmpty) {
        return null;
      }

      final file = File(path);
      if (await file.exists()) {
        return file;
      }

      return null;
    } catch (e) {
      print('Error stopping recording: $e');
      return null;
    }
  }

  /// Provjeri je li u tijeku snimanje
  Future<bool> isRecording() async {
    return await _recorder.isRecording();
  }

  /// Oslobodi resurse
  Future<void> dispose() async {
    await _recorder.dispose();
  }
}
