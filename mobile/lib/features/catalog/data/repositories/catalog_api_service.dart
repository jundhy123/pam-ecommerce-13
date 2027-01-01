import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../auth/data/auth_service.dart';

class CatalogApiService {
  static const _baseUrl = 'http://10.0.2.2:8000/api/v1';

  Future<Map<String, String>> _headers({bool json = false}) async {
    final token = await AuthService.readApiToken();
    return {
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (json) 'Content-Type': 'application/json',
    };
  }

  dynamic _decode(http.Response response) {
    final body = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode >= 400) {
      var message = 'Permintaan gagal (${response.statusCode}).';
      if (body is Map) {
        message = body['message']?.toString() ?? message;
        final errors = body['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) {
            message = first.first.toString();
          }
        }
      }
      throw Exception(message);
    }
    return body;
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? data,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final headers = await _headers(json: data != null);
    late final http.Response response;

    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;
      case 'POST':
        response = await http.post(
          uri,
          headers: headers,
          body: jsonEncode(data ?? const {}),
        );
        break;
      case 'PUT':
        response = await http.put(
          uri,
          headers: headers,
          body: jsonEncode(data ?? const {}),
        );
        break;
      case 'DELETE':
        response = await http.delete(uri, headers: headers);
        break;
      default:
        throw ArgumentError('HTTP method tidak didukung: $method');
    }

    return _decode(response);
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final result = await _request('GET', '/categories');
    if (result is List) {
      return result.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    }
    return List<Map<String, dynamic>>.from(result['data'] as List);
  }

  Future<List<Map<String, dynamic>>> getAdminProducts() async {
    final result = await _request('GET', '/products');
    final rows = result is List ? result : result['data'] as List;
    return rows.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> getAllCatalogProducts() async {
    final products = <Map<String, dynamic>>[];
    var page = 1;
    var lastPage = 1;

    do {
      final result = await _request(
        'GET',
        '/catalog/products',
        query: {'page': '$page'},
      );
      products.addAll(
        (result['data'] as List)
            .map((item) => Map<String, dynamic>.from(item as Map)),
      );
      lastPage = result['last_page'] as int? ?? page;
      page++;
    } while (page <= lastPage);

    return products;
  }

  Future<Map<String, dynamic>> getProduct(int productId) async {
    final result = await _request('GET', '/catalog/products/$productId');
    return Map<String, dynamic>.from(result as Map);
  }

  Future<List<Map<String, dynamic>>> getReviews(int productId) async {
    final result = await _request('GET', '/products/$productId/reviews');
    final rows = result is List ? result : result['data'] as List;
    return rows.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<Map<String, dynamic>> createReview(
    int productId, {
    required int rating,
    required String comment,
  }) async {
    final result = await _request(
      'POST',
      '/products/$productId/reviews',
      data: {'rating': rating, 'comment': comment},
    );
    return Map<String, dynamic>.from(result as Map);
  }

  Future<void> saveCategory({
    int? id,
    required String name,
    String? description,
  }) async {
    await _request(
      id == null ? 'POST' : 'PUT',
      id == null ? '/categories' : '/categories/$id',
      data: {'name': name.trim(), 'description': description?.trim()},
    );
  }

  Future<void> deleteCategory(int id) async {
    await _request('DELETE', '/categories/$id');
  }

  Future<void> saveProduct({
    int? id,
    required int categoryId,
    required String name,
    required String description,
    required int price,
    required int stock,
    required int weight,
    required String size,
    required String color,
    File? image,
  }) async {
    final uri = Uri.parse('$_baseUrl/products${id == null ? '' : '/$id'}');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(await _headers())
      ..fields.addAll({
        if (id != null) '_method': 'PUT',
        'category_id': '$categoryId',
        'name': name.trim(),
        'description': description.trim(),
        'price': '$price',
        'stock': '$stock',
        'weight': '$weight',
        'size': size.trim(),
        'color': color.trim(),
      });
    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    final streamed = await request.send();
    _decode(await http.Response.fromStream(streamed));
  }

  Future<void> deleteProduct(int id) async {
    await _request('DELETE', '/products/$id');
  }
}
