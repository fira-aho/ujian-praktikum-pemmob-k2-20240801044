import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../state/booking_controller.dart';

class BookingSummaryScreen extends StatelessWidget {
  final BookingController controller;

  const BookingSummaryScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bookedRooms = controller.bookedRooms;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.bookmark_added),
              title: Text(l10n.bookingSummary),
              subtitle: Text('${l10n.bookedRooms}: ${controller.bookedCount}'),
            ),
          ),
        ),
        Expanded(
          child: bookedRooms.isEmpty
              ? Center(child: Text(l10n.noBookedRooms))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: bookedRooms.length,
                  itemBuilder: (context, index) {
                    final room = bookedRooms[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              room.roomName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('${l10n.bookerName}: ${room.bookerName}'),
                            Text(
                              '${l10n.location}: ${room.latitude.toStringAsFixed(4)}, ${room.longitude.toStringAsFixed(4)}',
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton(
                                onPressed: () async {
                                  await controller.cancelBooking(room.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.bookingCancelled),
                                      ),
                                    );
                                  }
                                },
                                child: Text(l10n.cancelBooking),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
