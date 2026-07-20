import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  // GANTI sesuai alamat server backend PHP kamu.
  // Emulator Android -> gunakan 10.0.2.2, HP fisik -> gunakan IP komputer di jaringan yang sama.
  // Base URL harus sesuai path yang bisa diakses dari browser.
  // Contoh test di browser kamu: http://localhost/UAS_ReservasiTiketEvent/backend/api/
  static const String baseUrl = "http://localhost/reservasi_tiket_api/api";
  static const String uploadBaseUrl = "http://localhost/reservasi_tiket_api";


  // ---------------- AUTH ----------------
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/login.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> register(String nama, String email, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/register.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"nama": nama, "email": email, "password": password}),
    );
    return jsonDecode(res.body);
  }

  // ---------------- EVENTS ----------------
  static Future<Map<String, dynamic>> getEvents({String? query}) async {
    final uri = query != null && query.isNotEmpty
        ? Uri.parse("$baseUrl/events/read.php?q=$query")
        : Uri.parse("$baseUrl/events/read.php");
    final res = await http.get(uri);
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getEventById(int id) async {
    final res = await http.get(Uri.parse("$baseUrl/events/read.php?id=$id"));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> createEvent(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse("$baseUrl/events/create.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateEvent(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse("$baseUrl/events/update.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> deleteEvent(int id) async {
    final res = await http.post(
      Uri.parse("$baseUrl/events/delete.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"id": id}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> uploadImage(File imageFile) async {
    var request = http.MultipartRequest("POST", Uri.parse("$uploadBaseUrl/api/upload/upload_image.php"));
    request.files.add(await http.MultipartFile.fromPath("image", imageFile.path));
    final streamedRes = await request.send();
    final res = await http.Response.fromStream(streamedRes);
    return jsonDecode(res.body);
  }

  static String getImageUrl(String? filename) {
    if (filename == null || filename.isEmpty) return "";
    return "$uploadBaseUrl/uploads/$filename";
  }

  // ---------------- RESERVASI ----------------
  static Future<Map<String, dynamic>> createReservasi(int userId, int eventId, int jumlahTiket) async {
    final res = await http.post(
      Uri.parse("$baseUrl/reservations/create.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"user_id": userId, "event_id": eventId, "jumlah_tiket": jumlahTiket}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getReservasi({int? userId}) async {
    final uri = userId != null
        ? Uri.parse("$baseUrl/reservations/read.php?user_id=$userId")
        : Uri.parse("$baseUrl/reservations/read.php");
    final res = await http.get(uri);
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> cancelReservasi(int id) async {
    final res = await http.post(
      Uri.parse("$baseUrl/reservations/delete.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"id": id}),
    );
    return jsonDecode(res.body);
  }
}
