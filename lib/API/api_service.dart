import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

// ============= ENUM MODEL =============
enum ChatModel { model1, model2 }

extension ChatModelExt on ChatModel {
  String get value => name;
}

// ============= API SERVICE =============
class ApiService {
  // -------------------- BASE URL ---------------------
  // Emulator Android  : http://10.0.2.2:8000
  // Device fisik      : http://<IP_LAPTOP>:8000  (ipconfig di cmd)
  // Setelah deploy    : https://yourdomain.com
  // TODO : Ganti sesuai alamat IP yang ingin di develop
  static const String _baseUrl = 'http://192.168.56.1:8000';

  // Endpoint
  static const String _chatEndpoint = '$_baseUrl/api/chat';
  static const String _uploadEndpoint = '$_baseUrl/api/chat/upload-pdf';

  // Koneksi timeout ketika tidak ada koneksi
  static const Duration _timeout = Duration(seconds: 30);

  // ============== Send chat message (SSE Streaming) ===============
  // Kirim pesan ke chatbot dan terima secara streaming
  Future<void> sendMessage({
    required String query,
    ChatModel model = ChatModel.model2,
    String? category,
    required void Function(String chunk) onChunk,
    required void Function() onDone,
    required void Function(String error) onError,
  }) async {
    try {
      // Build request body
      final Map<String, dynamic> body = {'query': query, 'model': model.value};

      // Kategori hanya untuk model1
      if (model == ChatModel.model1 && category != null) {
        body['category'] = category;
      }

      // Buat HTTP request manual supaaya bisa baca stream AI
      final request = http.Request('POST', Uri.parse(_chatEndpoint));
      request.headers['Content-Type'] = 'application/json';
      request.headers['Accept'] = 'text/event-stream';
      request.body = jsonEncode(body);

      // Kirim request & tunggu response
      final streamedResponse = await request.send().timeout(
        _timeout,
        onTimeout: () {
          throw TimeoutException(
            'Koneksi timeout. Pastikan System sedang berjalan',
          );
        },
      );

      // Cek status kode
      if (streamedResponse.statusCode != 200) {
        final errorBody = await streamedResponse.stream.bytesToString();
        onError('Server error ${streamedResponse.statusCode}: $errorBody');
        return;
      }

      // Baca SSE Stream
      // Backend mengirim format : "data: <teks> \n\n"
      final StringBuffer buffer = StringBuffer();

      await for (final bytes in streamedResponse.stream) {
        final raw = utf8.decode(bytes);
        buffer.write(raw);

        // Proses semua baris yang lengkap
        String content = buffer.toString();
        while (content.contains('\n\n')) {
          final splitIndex = content.indexOf('\n\n');
          final line = content.substring(0, splitIndex).trim();
          content = content.substring(splitIndex + 2);

          if (line.startsWith('data: ')) {
            final chunk = line.substring(6);

            // Skip marker errornya backend
            if (chunk.startsWith('[ERROR]')) {
              onError(chunk.replaceFirst('[ERROR] ', ''));
              return;
            }

            // Kembalikan \n yang di-encode backend menjadi \\n
            final decoded = chunk.replaceAll('\\n', '\n');
            if (decoded.isNotEmpty) {
              onChunk(decoded);
            }
          }
        }

        // Simpan sisa buffer untuk chunk berikutnya
        buffer.clear();
        buffer.write(content);
      }

      onDone();
    } on TimeoutException catch (e) {
      onError(e.message ?? 'Request timeout');
    } on http.ClientException catch (e) {
      onError(
        'Tidak bisa terhubung ke server: ${e.message}\n'
        'Pastikan System sedang berjalan dan IP sudah benar.',
      );
    } catch (e) {
      onError('Terjadi kesalahan: $e');
    }
  }

  // Upload PDF untuk dijadikan knowledge base
  Future<UploadResult> uploadPdf({
    required String filePath,
    required String category,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_uploadEndpoint));

      request.fields['category'] = category;
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      final streamedResponse = await request.send().timeout(_timeout);
      final responseBody = await streamedResponse.stream.bytesToString();
      final json = jsonDecode(responseBody);

      if (streamedResponse.statusCode == 200) {
        return UploadResult(
          success: true,
          message: json['message'] ?? 'Upload berhasil',
          chunks: json['chunks'] ?? 0,
          category: json['category'] ?? category,
        );
      } else {
        return UploadResult(
          success: false,
          message: json['error'] ?? 'Upload gagal',
        );
      }
    } on TimeoutException {
      return UploadResult(success: false, message: 'Request timeout');
    } catch (e) {
      return UploadResult(success: false, message: 'Error: $e');
    }
  }
}

// ============== Upload result model ==============
class UploadResult {
  final bool success;
  final String message;
  final int chunks;
  final String category;

  UploadResult({
    required this.success,
    required this.message,
    this.chunks = 0,
    this.category = '',
  });
}
