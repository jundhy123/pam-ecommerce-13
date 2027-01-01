import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../auth/data/auth_service.dart';
import '../cart/cart_item.dart';

class Api {
  // Alamat backend Laravel dari Android emulator.
  static String baseUrl = 'http://10.0.2.2:8000/api/v1';

  // Ambil token Sanctum yang disimpan saat login.
  static Future<String> Function() token = AuthService.readApiToken;

  static Future<Map<String, String>> headers() async => {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${await token()}',
      };

  static dynamic decode(http.Response response) {
    final body = response.body.isEmpty ? null : jsonDecode(response.body);

    if (response.statusCode >= 400) {
      var message = 'Terjadi kesalahan (${response.statusCode})';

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
}

class OrderService {
  // F08 — membuat pesanan.
  static Future<Map<String, dynamic>> createOrder({
    required List<CartItem> items,
    required String courier,
    required String address,
  }) async {
    final response = await http.post(
      Uri.parse('${Api.baseUrl}/orders'),
      headers: {
        ...await Api.headers(),
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'courier': courier,
        'shipping_address': address,
        'items': [
          for (final item in items)
            {
              'product_id': item.productId,
              'qty': item.qty,
            },
        ],
      }),
    );

    return Map<String, dynamic>.from(Api.decode(response));
  }

  // F09 — mengunggah bukti pembayaran.
  static Future<void> uploadPayment({
    required int orderId,
    required String bank,
    required String sender,
    required File proof,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${Api.baseUrl}/orders/$orderId/payments'),
    )
      ..headers.addAll(await Api.headers())
      ..fields['bank_name'] = bank
      ..fields['sender_name'] = sender
      ..files.add(
        await http.MultipartFile.fromPath('proof', proof.path),
      );

    final response = await http.Response.fromStream(await request.send());
    Api.decode(response);
  }

  // F10 — mengambil pembayaran yang menunggu verifikasi admin.
  static Future<List<Map<String, dynamic>>> pendingPayments() async {
    final response = await http.get(
      Uri.parse('${Api.baseUrl}/admin/payments'),
      headers: await Api.headers(),
    );

    return List<Map<String, dynamic>>.from(Api.decode(response));
  }

  // F10 — menyetujui atau menolak pembayaran.
  static Future<void> verify(
    int paymentId,
    bool approve, {
    String? note,
  }) async {
    final response = await http.patch(
      Uri.parse('${Api.baseUrl}/admin/payments/$paymentId'),
      headers: {
        ...await Api.headers(),
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'status': approve ? 'approved' : 'rejected',
        if (note != null) 'note': note,
      }),
    );

    Api.decode(response);
  }
}