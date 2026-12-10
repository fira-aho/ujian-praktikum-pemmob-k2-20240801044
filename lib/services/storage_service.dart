import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/room_booking.dart';

class StorageService {
  static const String _fileName = 'room_bookings.json';

  Future<File> _getLocalFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  Future<List<RoomBooking>> loadRooms() async {
    try {
      final file = await _getLocalFile();
      if (!await file.exists()) {
        return [];
      }
      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        return [];
      }
      final List<dynamic> jsonList = jsonDecode(content) as List<dynamic>;
      return jsonList
          .map((item) => RoomBooking.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveRooms(List<RoomBooking> rooms) async {
    final file = await _getLocalFile();
    final jsonList = rooms.map((room) => room.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
  }
}
