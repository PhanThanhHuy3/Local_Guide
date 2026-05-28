import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  ApiService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  // API 1: GET /posts
  Future<List<dynamic>> getPosts() async {
    final response = await _client.get(Uri.parse('$_baseUrl/posts'));
    _ensureSuccess(response);
    return jsonDecode(response.body) as List<dynamic>;
  }

  // API 2: GET /posts/{id}
  Future<Map<String, dynamic>> getPostById(int id) async {
    final response = await _client.get(Uri.parse('$_baseUrl/posts/$id'));
    _ensureSuccess(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // API 3: GET /users
  Future<List<dynamic>> getUsers() async {
    final response = await _client.get(Uri.parse('$_baseUrl/users'));
    _ensureSuccess(response);
    return jsonDecode(response.body) as List<dynamic>;
  }

  // API 4: GET /comments?postId={postId}
  Future<List<dynamic>> getCommentsByPostId(int postId) async {
    final response =
        await _client.get(Uri.parse('$_baseUrl/comments?postId=$postId'));
    _ensureSuccess(response);
    return jsonDecode(response.body) as List<dynamic>;
  }

  // API 5: GET /albums
  Future<List<dynamic>> getAlbums() async {
    final response = await _client.get(Uri.parse('$_baseUrl/albums'));
    _ensureSuccess(response);
    return jsonDecode(response.body) as List<dynamic>;
  }

  // API 6: GET /photos?albumId={albumId}
  Future<List<dynamic>> getPhotosByAlbumId(int albumId) async {
    final response =
        await _client.get(Uri.parse('$_baseUrl/photos?albumId=$albumId'));
    _ensureSuccess(response);
    return jsonDecode(response.body) as List<dynamic>;
  }

  // API 7: GET /todos
  Future<List<dynamic>> getTodos() async {
    final response = await _client.get(Uri.parse('$_baseUrl/todos'));
    _ensureSuccess(response);
    return jsonDecode(response.body) as List<dynamic>;
  }

  // API 8: POST /posts
  Future<Map<String, dynamic>> createPost({
    required String title,
    required String body,
    required int userId,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/posts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'body': body,
        'userId': userId,
      }),
    );
    _ensureSuccess(response, acceptedCodes: {201});
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // API 9: PUT /posts/{id}
  Future<Map<String, dynamic>> updatePost({
    required int id,
    required String title,
    required String body,
    required int userId,
  }) async {
    final response = await _client.put(
      Uri.parse('$_baseUrl/posts/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id,
        'title': title,
        'body': body,
        'userId': userId,
      }),
    );
    _ensureSuccess(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // API 10: DELETE /posts/{id}
  Future<void> deletePost(int id) async {
    final response = await _client.delete(Uri.parse('$_baseUrl/posts/$id'));
    _ensureSuccess(response, acceptedCodes: {200});
  }

  void dispose() {
    _client.close();
  }

  void _ensureSuccess(
    http.Response response, {
    Set<int> acceptedCodes = const {200},
  }) {
    if (!acceptedCodes.contains(response.statusCode)) {
      throw Exception(
        'API Error: ${response.statusCode} - ${response.reasonPhrase}',
      );
    }
  }
}
