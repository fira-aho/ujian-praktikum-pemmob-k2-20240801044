import 'package:flutter/material.dart';
import '../models/room_booking.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';

class BookingController extends ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storageService;
  final LocationService _locationService;

  BookingController({
    ApiService? apiService,
    StorageService? storageService,
    LocationService? locationService,
    List<RoomBooking>? initialRooms,
  })  : _apiService = apiService ?? ApiService(),
        _storageService = storageService ?? StorageService(),
        _locationService = locationService ?? LocationService(),
        _rooms = initialRooms ?? [];

  List<RoomBooking> _rooms;
  bool _isLoading = false;
  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('en'); // Default English for NIM Genap

  List<RoomBooking> get rooms => List.unmodifiable(_rooms);
  List<RoomBooking> get bookedRooms =>
      _rooms.where((room) => room.isBooked).toList();
  int get bookedCount => countBookedRooms(_rooms);
  bool get isLoading => _isLoading;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  Locale get locale => _locale;

  void toggleTheme(bool dark) {
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setLocale(Locale newLocale) {
    if (_locale == newLocale) return;
    _locale = newLocale;
    notifyListeners();
  }

  /// Sync flow: load from local JSON first; if empty, fetch 5 rooms from API GET and save.
  Future<void> initializeRooms() async {
    _isLoading = true;
    notifyListeners();
    try {
      final saved = await _storageService.loadRooms();
      if (saved.isNotEmpty) {
        bool hadPlaceholderText = false;
        final sanitized = <RoomBooking>[];
        for (var i = 0; i < saved.length; i++) {
          final room = saved[i];
          if (ApiService.isPlaceholderLatinRoom(room)) {
            hadPlaceholderText = true;
            sanitized.add(
              ApiService.sanitizeLegacyPlaceholderRoom(room, fallbackIndex: i),
            );
          } else {
            sanitized.add(room);
          }
        }
        _rooms = sanitized;
        if (hadPlaceholderText) {
          await _storageService.saveRooms(_rooms);
        }
      } else {
        final fetched = await _apiService.fetchInitialRooms();
        _rooms = fetched;
        await _storageService.saveRooms(_rooms);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Force refresh 5 rooms from API GET and save to local JSON.
  Future<void> refreshFromApi() async {
    _isLoading = true;
    notifyListeners();
    try {
      final fetched = await _apiService.fetchInitialRooms();
      _rooms = fetched;
      await _storageService.saveRooms(_rooms);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Book a room: fetch LBS coordinates, POST to API with NIM in notes, and save locally.
  Future<LocationCoordinates> bookRoom({
    required int roomId,
    required String bookerName,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final coords = await _locationService.getCurrentCoordinates();
      final index = _rooms.indexWhere((r) => r.id == roomId);
      if (index == -1) {
        throw Exception('Room not found');
      }

      final updated = _rooms[index].copyWith(
        bookerName: bookerName.trim(),
        isBooked: true,
        latitude: coords.latitude,
        longitude: coords.longitude,
      );

      await _apiService.postBooking(updated);
      _rooms[index] = updated;
      await _storageService.saveRooms(_rooms);
      return coords;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cancel an active booking and persist locally.
  Future<void> cancelBooking(int roomId) async {
    final index = _rooms.indexWhere((r) => r.id == roomId);
    if (index == -1) return;

    _rooms[index] = _rooms[index].copyWith(
      bookerName: '',
      isBooked: false,
      latitude: 0.0,
      longitude: 0.0,
    );
    await _storageService.saveRooms(_rooms);
    notifyListeners();
  }

  /// Delete room via HTTP DELETE and update local JSON storage.
  Future<void> deleteRoom(int roomId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.deleteRoom(roomId);
      _rooms.removeWhere((r) => r.id == roomId);
      await _storageService.saveRooms(_rooms);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
