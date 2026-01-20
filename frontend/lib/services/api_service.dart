import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';
import '../models/voice_response.dart';

/// API servis za komunikaciju s backend-om
class ApiService {
  static const String baseUrl = 'http://192.168.1.9:8000';
  
  /// Šalje audio datoteku na backend za obradu
  /// 
  /// [audioFile] - Audio datoteka za slanje
  /// [model] - Whisper model za korištenje (tiny, base, small, medium, large, turbo)
  /// Vraća [VoiceProcessResponse] s transkriptom, entitetima i ključnim riječima
  Future<VoiceProcessResponse> processVoice(File audioFile, String model) async {
    try {
      final isHealthy = await checkHealth();
      if (!isHealthy) {
        throw Exception(
          'Backend server nije dostupan na $baseUrl.\n'
          'Provjerite:\n'
          '1. Je li backend server pokrenut? (uvicorn app.main:app --host 0.0.0.0 --port 8000)\n'
          '2. Je li IP adresa ispravna?\n'
          '3. Jeste li na istoj mreži?\n'
          '4. Blokira li firewall vezu?',
        );
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/process-voice'),
      );

      final fileName = audioFile.path.split(Platform.pathSeparator).last;
      final fileExtension = fileName.split('.').last.toLowerCase();
      
      MediaType contentType;
      switch (fileExtension) {
        case 'wav':
          contentType = MediaType('audio', 'wav');
          break;
        case 'mp3':
          contentType = MediaType('audio', 'mpeg');
          break;
        case 'm4a':
          contentType = MediaType('audio', 'mp4');
          break;
        case 'flac':
          contentType = MediaType('audio', 'flac');
          break;
        default:
          contentType = MediaType('audio', 'wav');
      }
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'audio_file',
          audioFile.path,
          filename: fileName,
          contentType: contentType,
        ),
      );

      request.fields['model'] = model;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return VoiceProcessResponse.fromJson(jsonData);
      } else {
        throw Exception(
          'Server error: ${response.statusCode} - ${response.body}',
        );
      }
    } on SocketException catch (e) {
      throw Exception(
        'Ne mogu se povezati s backend serverom na $baseUrl.\n'
        'Greška: ${e.message}\n\n'
        'Provjerite:\n'
        '1. Je li backend server pokrenut? (uvicorn app.main:app --host 0.0.0.0 --port 8000)\n'
        '2. Je li IP adresa $baseUrl ispravna? (provjerite s ipconfig/ifconfig)\n'
        '3. Jeste li uređaj i laptop na istoj Wi-Fi mreži?\n'
        '4. Blokira li Windows Firewall port 8000?',
      );
    } on HttpException catch (e) {
      throw Exception('HTTP greška: ${e.message}');
    } catch (e) {
      final errorMsg = e.toString();
      if (errorMsg.contains('No route to host') || 
          errorMsg.contains('Connection refused') ||
          errorMsg.contains('Network is unreachable')) {
        throw Exception(
          'Ne mogu se povezati s backend serverom.\n\n'
          'Provjerite:\n'
          '1. Je li backend server pokrenut?\n'
          '   cd backend\n'
          '   uvicorn app.main:app --host 0.0.0.0 --port 8000\n'
          '2. Je li IP adresa $baseUrl ispravna?\n'
          '3. Jeste li na istoj mreži?\n'
          '4. Provjerite firewall postavke.',
        );
      }
      throw Exception('Greška pri obradi: $e');
    }
  }

  /// Health check endpoint
  Future<bool> checkHealth() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          return http.Response('Timeout', 408);
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
