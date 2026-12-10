import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_shell.dart';
import 'screens/room_detail_screen.dart';
import 'screens/splash_screen.dart';
import 'state/booking_controller.dart';

void main() {
  runApp(StudyRoomBookingApp());
}

class StudyRoomBookingApp extends StatelessWidget {
  final BookingController controller;

  StudyRoomBookingApp({super.key, BookingController? controller})
      : controller = controller ?? BookingController();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Study Room Booking (#044)',
          themeMode: controller.themeMode,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          locale: controller.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/home': (context) => HomeShell(controller: controller),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/detail') {
              final roomId = settings.arguments as int;
              return MaterialPageRoute(
                builder: (context) => RoomDetailScreen(
                  controller: controller,
                  roomId: roomId,
                ),
              );
            }
            return null;
          },
        );
      },
    );
  }
}
