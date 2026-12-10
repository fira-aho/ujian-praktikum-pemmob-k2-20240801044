import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uprak/l10n/app_localizations.dart';
import 'package:uprak/models/room_booking.dart';
import 'package:uprak/screens/home_shell.dart';
import 'package:uprak/screens/room_detail_screen.dart';
import 'package:uprak/services/api_service.dart';
import 'package:uprak/services/location_service.dart';
import 'package:uprak/services/storage_service.dart';
import 'package:uprak/state/booking_controller.dart';

class FakeApiService extends ApiService {
  final List<RoomBooking> rooms;

  FakeApiService(this.rooms);

  @override
  Future<List<RoomBooking>> fetchInitialRooms() async => rooms;

  @override
  Future<void> postBooking(RoomBooking booking) async {}

  @override
  Future<void> deleteRoom(int id) async {}
}

class FakeStorageService extends StorageService {
  List<RoomBooking> stored = [];

  @override
  Future<List<RoomBooking>> loadRooms() async => stored;

  @override
  Future<void> saveRooms(List<RoomBooking> rooms) async {
    stored = List<RoomBooking>.from(rooms);
  }
}

class FakeLocationService extends LocationService {
  @override
  Future<LocationCoordinates> getCurrentCoordinates() async {
    return const LocationCoordinates(
      latitude: -6.1754,
      longitude: 106.8272,
      isFallback: true,
    );
  }
}

void main() {
  group('1. Unit Test Model (RoomBooking.fromJson)', () {
    test('parses JSONPlaceholder post format into RoomBooking', () {
      final json = {
        'id': 1,
        'title': 'Ruang Diskusi A',
        'body': 'Kapasitas 6 orang, proyektor',
      };

      final room = RoomBooking.fromJson(json);

      expect(room.id, 1);
      expect(room.roomName, 'Ruang Diskusi A');
      expect(room.notes, 'Kapasitas 6 orang, proyektor');
      expect(room.bookerName, '');
      expect(room.isBooked, false);
      expect(room.latitude, 0.0);
      expect(room.longitude, 0.0);
    });

    test('parses full RoomBooking JSON format', () {
      final json = {
        'id': 2,
        'roomName': 'Ruang Diskusi Perpus B',
        'bookerName': 'Siti Aminah',
        'notes': 'Diskusi kelompok Pemrograman Mobile',
        'isBooked': true,
        'latitude': -6.1754,
        'longitude': 106.8272,
      };

      final room = RoomBooking.fromJson(json);

      expect(room.id, 2);
      expect(room.roomName, 'Ruang Diskusi Perpus B');
      expect(room.bookerName, 'Siti Aminah');
      expect(room.notes, 'Diskusi kelompok Pemrograman Mobile');
      expect(room.isBooked, true);
      expect(room.latitude, -6.1754);
      expect(room.longitude, 106.8272);
    });

    test('maps JSONPlaceholder Latin posts to readable campus study rooms',
        () async {
      final mockClient = MockClient((request) async {
        final posts = [
          {
            'id': 1,
            'title':
                'sunt aut facere repellat provident occaecati excepturi optio reprehenderit',
            'body': 'quia et suscipit\nsuscipit recusandae',
          },
          {
            'id': 2,
            'title': 'qui est esse',
            'body': 'est rerum tempore vitae',
          },
        ];
        return http.Response(jsonEncode(posts), 200);
      });

      final api = ApiService(client: mockClient);
      final rooms = await api.fetchInitialRooms();

      expect(rooms.length, 2);
      expect(rooms[0].roomName, 'Ruang Diskusi Perpus A');
      expect(rooms[0].notes, 'Kapasitas 6 orang, AC, proyektor, papan tulis');
      expect(rooms[1].roomName, 'Ruang Diskusi Perpus B');
      expect(rooms[1].notes, 'Kapasitas 8 orang, meja bundar, Wi-Fi kampus');
    });
  });

  group('2. Unit Test Ringkasan Reservasi', () {
    test('counts booked rooms after booking and cancellation', () async {
      final initialRooms = [
        const RoomBooking(id: 1, roomName: 'Room 1', notes: 'Notes 1'),
        const RoomBooking(id: 2, roomName: 'Room 2', notes: 'Notes 2'),
      ];

      final controller = BookingController(
        apiService: FakeApiService(initialRooms),
        storageService: FakeStorageService(),
        locationService: FakeLocationService(),
        initialRooms: initialRooms,
      );

      expect(countBookedRooms(controller.rooms), 0);

      await controller.bookRoom(roomId: 1, bookerName: 'Budi');
      expect(countBookedRooms(controller.rooms), 1);

      await controller.bookRoom(roomId: 2, bookerName: 'Ani');
      expect(countBookedRooms(controller.rooms), 2);

      await controller.cancelBooking(1);
      expect(countBookedRooms(controller.rooms), 1);
    });

    test('sanitizes cached JSONPlaceholder Latin rooms while keeping bookings',
        () async {
      final storage = FakeStorageService();
      storage.stored = const [
        RoomBooking(
          id: 1,
          roomName:
              'sunt aut facere repellat provident occaecati excepturi optio reprehenderit',
          notes: 'quia et suscipit',
          bookerName: 'Siti Aminah',
          isBooked: true,
        ),
      ];

      final controller = BookingController(
        apiService: FakeApiService([]),
        storageService: storage,
        locationService: FakeLocationService(),
      );

      await controller.initializeRooms();

      expect(controller.rooms.first.roomName, 'Ruang Diskusi Perpus A');
      expect(
        controller.rooms.first.notes,
        'Kapasitas 6 orang, AC, proyektor, papan tulis',
      );
      expect(controller.rooms.first.isBooked, true);
      expect(controller.rooms.first.bookerName, 'Siti Aminah');
    });
  });

  group('3. Widget Test Antarmuka', () {
    testWidgets('AppBar displays #044 format for NIM 20240801044', (tester) async {
      final controller = BookingController(
        apiService: FakeApiService([
          const RoomBooking(id: 1, roomName: 'Room 1', notes: 'Notes 1'),
        ]),
        storageService: FakeStorageService(),
        locationService: FakeLocationService(),
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeShell(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Study Room Booking (#044)'), findsOneWidget);
    });

    testWidgets('Booking form validates empty booker name', (tester) async {
      final initialRooms = [
        const RoomBooking(id: 1, roomName: 'Room A', notes: 'Notes A'),
      ];
      final controller = BookingController(
        apiService: FakeApiService(initialRooms),
        storageService: FakeStorageService(),
        locationService: FakeLocationService(),
        initialRooms: initialRooms,
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RoomDetailScreen(controller: controller, roomId: 1),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Book Room'));
      await tester.pumpAndSettle();

      expect(find.text('Booker name cannot be empty'), findsOneWidget);
    });
  });
}
