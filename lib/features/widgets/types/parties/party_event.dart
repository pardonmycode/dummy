import 'package:freezed_annotation/freezed_annotation.dart';

part 'party_event.freezed.dart';
part 'party_event.g.dart';

/// Event on the parties map.
@freezed
abstract class PartyEvent with _$PartyEvent {
  const factory PartyEvent({
    required String name,
    required String venue,
    required String time,

    /// Null when the event has no coordinates: it is listed, but not on
    /// the map.
    double? lat,
    double? lng,
    String? genre,
    String? link,
  }) = _PartyEvent;

  factory PartyEvent.fromJson(Map<String, dynamic> json) =>
      _$PartyEventFromJson(json);
}

/// Typed data model for parties widget.
@freezed
abstract class PartiesData with _$PartiesData {
  const factory PartiesData({
    required List<PartyEvent> events,
  }) = _PartiesData;

  factory PartiesData.fromJson(Map<String, dynamic> json) =>
      _$PartiesDataFromJson(json);
}

/// Reads the events the backend sends for `parties`.
///
/// The format is the backend's `party_recommendations` schema
/// (backend/app/ai/validation.py, example in contracts/widget_data/parties.json):
/// `name`, `location`, `start` (ISO date and time), optional
/// `coordinates: {lat, lon}`, `genre` and `link`. The older keys `venue`,
/// `time`, `lat` and `lng` are still read. Events without a name are
/// skipped.
PartiesData partiesFromJson(Map<String, dynamic> data) {
  final events = <PartyEvent>[];
  for (final raw in data['events'] as List? ?? const []) {
    if (raw is! Map) continue;
    final event = _partyEvent(raw);
    if (event != null) events.add(event);
  }
  return PartiesData(events: events);
}

PartyEvent? _partyEvent(Map<dynamic, dynamic> e) {
  final name = _text(e['name']);
  if (name == null) return null;
  final coordinates = e['coordinates'] is Map ? e['coordinates'] as Map : null;
  final lat = _number(e['lat']) ?? _number(coordinates?['lat']);
  final lng = _number(e['lng']) ?? _number(coordinates?['lon']) ??
      _number(coordinates?['lng']);
  final onMap = lat != null && lng != null && !(lat == 0 && lng == 0);
  return PartyEvent(
    name: name,
    venue: _text(e['venue']) ?? _text(e['location']) ?? '',
    time: _text(e['time']) ?? _clockTime(e['start']) ?? '',
    lat: onMap ? lat : null,
    lng: onMap ? lng : null,
    genre: _text(e['genre']),
    link: _text(e['link']),
  );
}

String? _text(Object? value) {
  if (value == null) return null;
  final text = '$value'.trim();
  return text.isEmpty ? null : text;
}

double? _number(Object? value) =>
    value is num && value.isFinite ? value.toDouble() : null;

/// "22:00" from an ISO timestamp, in the device's time zone when the
/// timestamp has one.
String? _clockTime(Object? start) {
  final parsed = start is String ? DateTime.tryParse(start) : null;
  if (parsed == null) return null;
  final local = parsed.isUtc ? parsed.toLocal() : parsed;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)}';
}
