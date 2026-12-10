import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/room_booking.dart';
import '../services/location_service.dart';
import '../state/booking_controller.dart';

class RoomDetailScreen extends StatefulWidget {
  final BookingController controller;
  final int roomId;
  final LocationService? locationService;

  const RoomDetailScreen({
    super.key,
    required this.controller,
    required this.roomId,
    this.locationService,
  });

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bookerController = TextEditingController();
  double? _previewLat;
  double? _previewLng;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final room = _findRoom();
    if (room != null && room.bookerName.isNotEmpty) {
      _bookerController.text = room.bookerName;
    }
  }

  @override
  void dispose() {
    _bookerController.dispose();
    super.dispose();
  }

  RoomBooking? _findRoom() {
    for (final room in widget.controller.rooms) {
      if (room.id == widget.roomId) return room;
    }
    return null;
  }

  Future<void> _fetchPreviewLocation() async {
    final service = widget.locationService ?? LocationService();
    final coords = await service.getCurrentCoordinates();
    if (!mounted) return;
    setState(() {
      _previewLat = coords.latitude;
      _previewLng = coords.longitude;
    });
  }

  Future<void> _submitBooking(AppLocalizations l10n) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    try {
      await widget.controller.bookRoom(
        roomId: widget.roomId,
        bookerName: _bookerController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.bookingSuccess)),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final room = _findRoom();

    if (room == null) {
      return Scaffold(
        appBar: AppBar(title: Text('${l10n.appTitle} (#044)')),
        body: const Center(child: Text('Room not found')),
      );
    }

    final displayLat = _previewLat ?? room.latitude;
    final displayLng = _previewLng ?? room.longitude;

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.appTitle} (#044)'),
        actions: [
          Switch(
            value: widget.controller.isDarkMode,
            onChanged: widget.controller.toggleTheme,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.roomName,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        room.roomName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.notes,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(room.notes),
                      const SizedBox(height: 12),
                      Text(
                        '${l10n.location}: ${displayLat.toStringAsFixed(4)}, ${displayLng.toStringAsFixed(4)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bookerController,
                decoration: InputDecoration(
                  labelText: l10n.bookerName,
                  hintText: l10n.enterBookerName,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.bookerNameRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _fetchPreviewLocation,
                icon: const Icon(Icons.my_location),
                label: Text(l10n.getLocation),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : () => _submitBooking(l10n),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.bookRoom),
                ),
              ),
              if (room.isBooked) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            await widget.controller.cancelBooking(room.id);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.bookingCancelled)),
                            );
                            Navigator.pop(context);
                          },
                    child: Text(l10n.cancelBooking),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
