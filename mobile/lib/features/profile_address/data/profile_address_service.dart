import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../auth/data/auth_service.dart';

class ProfileAddressService {
  static const _baseUrl = 'http://10.0.2.2:8000/api/v1';

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? data,
  }) async {
    final token = await AuthService.readApiToken();

    if (token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan. Silakan masuk kembali.');
    }

    final headers = <String, String>{
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      if (data != null) 'Content-Type': 'application/json',
    };

    final uri = Uri.parse('$_baseUrl$path');
    final encodedBody = data == null ? null : jsonEncode(data);

    late final http.Response response;

    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;
      case 'POST':
        response = await http.post(uri, headers: headers, body: encodedBody);
        break;
      case 'PUT':
        response = await http.put(uri, headers: headers, body: encodedBody);
        break;
      case 'DELETE':
        response = await http.delete(uri, headers: headers);
        break;
      default:
        throw ArgumentError('HTTP method tidak didukung: $method');
    }

    final body = response.body.isEmpty ? null : jsonDecode(response.body);

    if (response.statusCode >= 400) {
      var message = 'Permintaan gagal (${response.statusCode}).';

      if (body is Map) {
        message = body['message']?.toString() ?? message;

        final errors = body['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            message = firstError.first.toString();
          }
        }
      }

      throw Exception(message);
    }

    return body;
  }

  Future<Map<String, dynamic>> getProfile() async {
    final result = await _request('GET', '/profile');
    return Map<String, dynamic>.from(result as Map);
  }

  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? phone,
    String? photoUrl,
  }) async {
    final data = <String, dynamic>{
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (photoUrl != null) 'photo_url': photoUrl,
    };

    final result = await _request('PUT', '/profile', data: data);
    return Map<String, dynamic>.from(result as Map);
  }

  Future<List<Map<String, dynamic>>> getAddresses() async {
    final result = await _request('GET', '/addresses');

    return (result as List)
        .map((address) => Map<String, dynamic>.from(address as Map))
        .toList();
  }

  Future<Map<String, dynamic>> createAddress({
    required String recipientName,
    required String phone,
    required String fullAddress,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    final result = await _request(
      'POST',
      '/addresses',
      data: {
        'recipient_name': recipientName,
        'phone': phone,
        'full_address': fullAddress,
        'latitude': latitude,
        'longitude': longitude,
        'is_default': isDefault,
      },
    );

    return Map<String, dynamic>.from(result as Map);
  }

  Future<Map<String, dynamic>> updateAddress({
    required int id,
    required String recipientName,
    required String phone,
    required String fullAddress,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    final result = await _request(
      'PUT',
      '/addresses/$id',
      data: {
        'recipient_name': recipientName,
        'phone': phone,
        'full_address': fullAddress,
        'latitude': latitude,
        'longitude': longitude,
        'is_default': isDefault,
      },
    );

    return Map<String, dynamic>.from(result as Map);
  }

  Future<void> deleteAddress(int id) async {
    await _request('DELETE', '/addresses/$id');
  }
}
