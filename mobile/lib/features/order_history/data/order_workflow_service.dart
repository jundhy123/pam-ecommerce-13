import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../auth/data/auth_service.dart';

class OrderWorkflowService {
  static const _baseUrl = 'http://10.0.2.2:8000/api/v1';

  Future<Map<String, String>> _headers({bool json = false}) async {
    final token = await AuthService.readApiToken();
    if (token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan. Silakan masuk kembali.');
    }
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      if (json) 'Content-Type': 'application/json',
    };
  }

  dynamic _decode(http.Response response) {
    final body = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode >= 400) {
      final message = body is Map
          ? body['message']?.toString() ?? 'Permintaan gagal.'
          : 'Permintaan gagal (${response.statusCode}).';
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
      default:
        throw ArgumentError('HTTP method tidak didukung: $method');
    }
    return _decode(response);
  }

  Future<List<Map<String, dynamic>>> customerOrders() async {
    final result = await _request('GET', '/customer/orders');
    return _rows(result);
  }

  Future<Map<String, dynamic>> customerOrder(int id) async {
    final result = await _request('GET', '/customer/orders/$id');
    return Map<String, dynamic>.from(result as Map);
  }

  Future<void> confirmReceived(int id) async {
    await _request('POST', '/customer/orders/$id/received');
  }

  Future<String> downloadInvoice(int orderId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/orders/$orderId/invoice'),
      headers: await _headers(),
    );
    if (response.statusCode >= 400) {
      final body = response.body.isEmpty ? null : jsonDecode(response.body);
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Invoice gagal diunduh.'
            : 'Invoice gagal diunduh (${response.statusCode}).',
      );
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'invoice-pesanan-$orderId.pdf'));
    await file.writeAsBytes(response.bodyBytes, flush: true);

    final opened = await OpenFilex.open(file.path, type: 'application/pdf');
    if (opened.type != ResultType.done) {
      throw Exception(
        'PDF sudah disimpan, tetapi tidak dapat dibuka: ${opened.message}',
      );
    }
    return file.path;
  }

  Future<List<Map<String, dynamic>>> adminOrders({String? status}) async {
    final result = await _request(
      'GET',
      '/admin/orders',
      query: status == null ? null : {'status': status},
    );
    return _rows(result);
  }

  Future<void> updateOrderStatus(
    int id, {
    required String status,
    String? trackingNumber,
  }) async {
    await _request(
      'PUT',
      '/admin/orders/$id/status',
      data: {
        'status': status,
        if (trackingNumber != null) 'tracking_number': trackingNumber,
      },
    );
  }

  Future<Map<String, dynamic>> adminDashboardSummary() async {
    final result = await _request('GET', '/admin/dashboard/summary');
    return Map<String, dynamic>.from(result as Map);
  }

  Future<List<Map<String, dynamic>>> adminSalesReport() async {
    final result = await _request('GET', '/admin/dashboard/sales-report');
    return _rows(result);
  }

  List<Map<String, dynamic>> _rows(dynamic result) {
    final rows = result is List ? result : result['data'] as List;
    return rows.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }
}
