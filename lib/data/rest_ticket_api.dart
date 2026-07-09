import 'dart:convert';
import 'dart:io';

class RestTicketApi {
  RestTicketApi({required this.baseUrl, HttpClient? client})
      : _client = client ?? HttpClient();

  final String baseUrl;
  final HttpClient _client;
  String? jwtToken;

  /// Dipertahankan untuk kompatibilitas: sama seperti [getRaw] tapi
  /// hasilnya di-cast ke Map (hanya cocok untuk endpoint yang me-return
  /// objek tunggal, bukan daftar/array).
  Future<Map<String, dynamic>> getJson(String path) async {
    return await getRaw(path) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    return await postRaw(path, body) as Map<String, dynamic>;
  }

  /// GET yang bisa mengembalikan `List` (endpoint daftar, misalnya
  /// `/tickets.php`, `/users.php`) maupun `Map` (endpoint detail/aksi).
  Future<dynamic> getRaw(String path) async {
    final request = await _client.getUrl(Uri.parse('$baseUrl$path'));
    _attachHeaders(request);
    final response = await request.close();
    return _decode(response);
  }

  Future<dynamic> postRaw(String path, Object body) async {
    final request = await _client.postUrl(Uri.parse('$baseUrl$path'));
    _attachHeaders(request);
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode(body));
    final response = await request.close();
    return _decode(response);
  }

  Future<dynamic> putRaw(String path, Object body) async {
    final request = await _client.putUrl(Uri.parse('$baseUrl$path'));
    _attachHeaders(request);
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode(body));
    final response = await request.close();
    return _decode(response);
  }

  Future<dynamic> deleteRaw(String path) async {
    final request = await _client.deleteUrl(Uri.parse('$baseUrl$path'));
    _attachHeaders(request);
    final response = await request.close();
    return _decode(response);
  }

  void _attachHeaders(HttpClientRequest request) {
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final token = jwtToken;
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
  }

  Future<dynamic> _decode(HttpClientResponse response) async {
    final text = await response.transform(utf8.decoder).join();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('API error ${response.statusCode}: $text');
    }
    if (text.isEmpty) return null;
    return jsonDecode(text);
  }
}
