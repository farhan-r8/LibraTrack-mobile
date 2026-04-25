import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book_model.dart';

class BookService {
  // Gunakan 10.0.2.2 untuk Emulator. 
  final String baseUrl = 'http://10.0.2.2:5000/api/books';

  Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // GET ALL BOOKS
  Future<List<Book>> fetchBooks() async {
    String? token = await _getToken();
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      // Di JS kamu menggunakan reverse() agar yang terbaru di atas
      return data.map((json) => Book.fromJson(json)).toList().reversed.toList();
    } else {
      throw Exception('Gagal mengambil data buku');
    }
  }

  // ADD BOOK
  Future<bool> addBook(Book book) async {
    String? token = await _getToken();
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode(book.toJson()),
    );
    return response.statusCode == 201 || response.statusCode == 200;
  }

  // UPDATE BOOK
  Future<bool> updateBook(String id, Book book) async {
    String? token = await _getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode(book.toJson()),
    );
    return response.statusCode == 200;
  }

  // DELETE BOOK
  Future<bool> deleteBook(String id) async {
    String? token = await _getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response.statusCode == 200;
  }
}