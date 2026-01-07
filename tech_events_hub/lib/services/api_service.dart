import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event_model.dart';
import '../models/category_model.dart';

class ApiService {
  // QUAN TRỌNG:
  // iOS Simulator dùng: http://127.0.0.1:1337
  // Android Emulator dùng: http://10.0.2.2:1337
  static const String baseUrl = "http://10.0.2.2:1337";
  static const String apiUrl = "$baseUrl/api";

  // 1. Lấy danh sách danh mục
  Future<List<Category>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$apiUrl/categories'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception('Lỗi tải danh mục');
      }
    } catch (e) {
      print("Error getCategories: $e");
      return [];
    }
  }

  // 2. Lấy danh sách sự kiện (Có phân trang & Lọc)
  Future<Map<String, dynamic>> getEvents(
      {int page = 1, int? categoryId}) async {
    // populate=* để lấy cả hình ảnh
    String query =
        '$apiUrl/events?populate=*&pagination[page]=$page&pagination[pageSize]=6';

    // Nếu có lọc theo category
    if (categoryId != null) {
      query += '&filters[category][id][\$eq]=$categoryId';
    }

    final response = await http.get(Uri.parse(query));

    if (response.statusCode == 200) {
      var jsonResponse = json.decode(response.body);
      List<dynamic> data = jsonResponse['data'];
      List<Event> events = data.map((e) => Event.fromJson(e, baseUrl)).toList();

      return {
        'events': events,
        'meta': jsonResponse['meta']['pagination'] // Để biết tổng số trang
      };
    } else {
      throw Exception('Lỗi tải sự kiện');
    }
  }

  // 3. Gửi form đăng ký (POST)
  Future<bool> submitRegistration(
      String name, String email, String phone) async {
    try {
      final url = Uri.parse('$apiUrl/registrations');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'data': {
            'fullName': name,
            'email': email,
            'phoneNumber': phone,
          }
        }),
      );
      // 200 OK hoặc 201 Created
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      print("Error submit: $e");
      return false;
    }
  }
}
