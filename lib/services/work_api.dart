import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/work.dart';

class WorkApi {
  // JSON Server port 3002
  static const String _baseUrl = 'http://localhost:3002';

  Uri _uri(String path, [Map<String, String>? query]) {
    return Uri.parse('$_baseUrl$path').replace(queryParameters: query);
  }

  Future<List<Work>> getWorks({String? search}) async {
    final uri = (search == null || search.trim().isEmpty)
        ? _uri('/works')
        : _uri('/works', {'q': search.trim()});

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('GET works failed: ${res.statusCode}');
    }

    final List data = jsonDecode(res.body) as List;
    return data.map((e) => Work.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Work> createWork(Work work) async {
    final res = await http.post(
      _uri('/works'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(work.toJson()),
    );

    if (res.statusCode != 201) {
      throw Exception('POST work failed: ${res.statusCode}');
    }

    return Work.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Work> updateWork(Work work) async {
    if (work.id == null) {
      throw Exception('Cannot update work without id');
    }

    final res = await http.put(
      _uri('/works/${work.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(work.toJson()),
    );

    if (res.statusCode != 200) {
      throw Exception('PUT work failed: ${res.statusCode}');
    }

    return Work.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> deleteWork(int id) async {
    final res = await http.delete(_uri('/works/$id'));
    if (res.statusCode != 200) {
      throw Exception('DELETE work failed: ${res.statusCode}');
    }
  }
}
