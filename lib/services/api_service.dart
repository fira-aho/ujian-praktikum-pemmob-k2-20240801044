import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/room_booking.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/posts';
  static const String studentNim = '20240801044';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// GET 5 initial rooms from JSONPlaceholder.
  Future<List<RoomBooking>> fetchInitialRooms() async {
    final response = await _client.get(Uri.parse('$baseUrl?_limit=5'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load rooms (${response.statusCode})');
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => RoomBooking.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// POST booking data with NIM included in the notes field (NIM Genap rule).
  Future<void> postBooking(RoomBooking booking) async {
    final String notesWithNim = booking.notes.contains(studentNim)
        ? booking.notes
        : '${booking.notes} (NIM: $studentNim)'.trim();

    final payload = {
      'roomName': booking.roomName,
      'bookerName': booking.bookerName,
      'notes': notesWithNim,
      'isBooked': true,
      'latitude': booking.latitude,
      'longitude': booking.longitude,
      'userId': 1,
    };

    final response = await _client.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to post booking (${response.statusCode})');
    }
  }

  /// DELETE room/booking by ID.
  Future<void> deleteRoom(int id) async {
    final response = await _client.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete room (${response.statusCode})');
    }
  }
}
