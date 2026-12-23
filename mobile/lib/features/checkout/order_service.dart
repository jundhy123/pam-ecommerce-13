import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../cart/cart_item.dart';

class Api {
  // 10.0.2.2 = localhost laptop, dilihat dari emulator Android
  static String baseUrl = 'http://10.0.2.2:8000/api/v1';

  // Diisi dari login (Hanny): kembalikan token yang dipakai API
  static Future<String> Function() token = () async => '';

  static Future<Map<String, String>> headers() async => {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${await token()}',
      };

  static dynamic decode(http.Response r) {
    final body = r.body.isEmpty ? null : jsonDecode(r.body);
    if (r.statusCode >= 400) {
      var msg = 'Terjadi kesalahan (${r.statusCode})';
      if (body is Map) {
        msg = body['message']?.toString() ?? msg;
        final errors = body['errors'];
        if (errors is Map && errors.isNotEmpty) {
          msg = (errors.values.first as List).first.toString();
        }
      }
      throw Exception(msg);
    }
    return body;
  }
}

class OrderService {
  // F08
  static Future<Map<String, dynamic>> createOrder({
    required List<CartItem> items,
    required String courier,
    required String address,
  }) async {
    final r = await http.post(
      Uri.parse('${Api.baseUrl}/orders'),
      headers: {...await Api.headers(), 'Content-Type': 'application/json'},
      body: jsonEncode({
        'courier': courier,
        'shipping_address': address,
        'items': [
          for (final i in items) {'product_id': i.productId, 'qty': i.qty}
        ],
      }),
    );
    return Map<String, dynamic>.from(Api.decode(r));
  }

  // F09
  static Future<void> uploadPayment({
    required int orderId,
    required String bank,
    required String sender,
    required File proof,
  }) async {
    final req = http.MultipartRequest(
        'POST', Uri.parse('${Api.baseUrl}/orders/$orderId/payments'))
      ..headers.addAll(await Api.headers())
      ..fields['bank_name'] = bank
      ..fields['sender_name'] = sender
      ..files.add(await http.MultipartFile.fromPath('proof', proof.path));
    Api.decode(await http.Response.fromStream(await req.send()));
  }

  // F10
  static Future<List<Map<String, dynamic>>> pendingPayments() async {
    final r = await http.get(Uri.parse('${Api.baseUrl}/admin/payments'),
        headers: await Api.headers());
    return List<Map<String, dynamic>>.from(Api.decode(r));
  }

  static Future<void> verify(int paymentId, bool approve,
      {String? note}) async {
    final r = await http.patch(
      Uri.parse('${Api.baseUrl}/admin/payments/$paymentId'),
      headers: {...await Api.headers(), 'Content-Type': 'application/json'},
      body: jsonEncode({
        'status': approve ? 'approved' : 'rejected',
        if (note != null) 'note': note,
      }),
    );
    Api.decode(r);
  }
}