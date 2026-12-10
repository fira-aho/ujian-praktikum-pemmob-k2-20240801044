/// Model representing a study room and its booking status.
class RoomBooking {
  final int id;
  final String roomName;
  final String bookerName;
  final String notes;
  final bool isBooked;
  final double latitude;
  final double longitude;

  const RoomBooking({
    required this.id,
    required this.roomName,
    this.bookerName = '',
    this.notes = '',
    this.isBooked = false,
    this.latitude = 0.0,
    this.longitude = 0.0,
  });

  /// Creates a [RoomBooking] from either local storage JSON or JSONPlaceholder API JSON.
  factory RoomBooking.fromJson(Map<String, dynamic> json) {
    return RoomBooking(
      id: (json['id'] as num?)?.toInt() ?? 0,
      roomName:
          (json['roomName'] as String?) ?? (json['title'] as String?) ?? '',
      bookerName: (json['bookerName'] as String?) ?? '',
      notes: (json['notes'] as String?) ?? (json['body'] as String?) ?? '',
      isBooked: (json['isBooked'] as bool?) ?? false,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomName': roomName,
      'bookerName': bookerName,
      'notes': notes,
      'isBooked': isBooked,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  RoomBooking copyWith({
    int? id,
    String? roomName,
    String? bookerName,
    String? notes,
    bool? isBooked,
    double? latitude,
    double? longitude,
  }) {
    return RoomBooking(
      id: id ?? this.id,
      roomName: roomName ?? this.roomName,
      bookerName: bookerName ?? this.bookerName,
      notes: notes ?? this.notes,
      isBooked: isBooked ?? this.isBooked,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

/// Counts how many rooms currently have [RoomBooking.isBooked] == true.
int countBookedRooms(List<RoomBooking> rooms) {
  return rooms.where((room) => room.isBooked).length;
}
