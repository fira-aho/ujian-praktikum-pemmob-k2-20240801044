import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/room_booking.dart';

class _CampusRoomTemplate {
  final String roomName;
  final String notes;

  const _CampusRoomTemplate({
    required this.roomName,
    required this.notes,
  });
}

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/posts';
  static const String studentNim = '20240801044';

  static const List<_CampusRoomTemplate> _campusRoomTemplates = [
    _CampusRoomTemplate(
      roomName: 'Ruang Diskusi Perpus A',
      notes: 'Kapasitas 6 orang, AC, proyektor, papan tulis',
    ),
    _CampusRoomTemplate(
      roomName: 'Ruang Diskusi Perpus B',
      notes: 'Kapasitas 8 orang, meja bundar, Wi-Fi kampus',
    ),
    _CampusRoomTemplate(
      roomName: 'Ruang Belajar Gedung C-201',
      notes: 'Kapasitas 4 orang, stopkontak lengkap, tenang',
    ),
    _CampusRoomTemplate(
      roomName: 'Ruang Seminar Mini D-102',
      notes: 'Kapasitas 12 orang, layar TV & HDMI',
    ),
    _CampusRoomTemplate(
      roomName: 'Ruang Kolaborasi Lab E',
      notes: 'Kapasitas 10 orang, whiteboard & marker',
    ),
  ];

  static const List<String> _placeholderLatinPrefixes = [
    'sunt aut facere',
    'qui est esse',
    'ea molestias quasi',
    'eum et est occaecati',
    'nesciunt quas odio',
  ];

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Replaces raw JSONPlaceholder Latin text with readable campus study room info.
  static RoomBooking mapToCampusRoom(RoomBooking room, {int? fallbackIndex}) {
    final index = room.id > 0 ? room.id - 1 : (fallbackIndex ?? 0);
    if (index >= 0 && index < _campusRoomTemplates.length) {
      final template = _campusRoomTemplates[index];
      return room.copyWith(
        roomName: template.roomName,
        notes: template.notes,
      );
    }
    return room.copyWith(
      roomName: 'Ruang Diskusi Kampus ${room.id}',
      notes: 'Ruang belajar dan diskusi kampus',
    );
  }

  /// Detects if a room still contains raw JSONPlaceholder Latin dummy text.
  static bool isPlaceholderLatinRoom(RoomBooking room) {
    final lowerName = room.roomName.trim().toLowerCase();
    for (final prefix in _placeholderLatinPrefixes) {
      if (lowerName.startsWith(prefix)) {
        return true;
      }
    }
    return false;
  }

  /// Sanitizes previously cached rooms that still contain raw JSONPlaceholder Latin text.
  static RoomBooking sanitizeLegacyPlaceholderRoom(
    RoomBooking room, {
    int? fallbackIndex,
  }) {
    if (!isPlaceholderLatinRoom(room)) return room;
    return mapToCampusRoom(room, fallbackIndex: fallbackIndex);
  }

  /// GET 5 initial rooms from JSONPlaceholder and map them to readable campus rooms.
  Future<List<RoomBooking>> fetchInitialRooms() async {
    final response = await _client.get(Uri.parse('$baseUrl?_limit=5'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load rooms (${response.statusCode})');
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    final List<RoomBooking> rooms = [];
    for (var i = 0; i < data.length; i++) {
      final parsed = RoomBooking.fromJson(data[i] as Map<String, dynamic>);
      rooms.add(mapToCampusRoom(parsed, fallbackIndex: i));
    }
    return rooms;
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
