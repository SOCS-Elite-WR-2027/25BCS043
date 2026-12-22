import 'calendar_event.dart';
import 'slot_suggestion.dart';

class ConflictInfo {
  const ConflictInfo({
    required this.hasConflict,
    required this.overlappingEvents,
    required this.suggestedAlternatives,
  });

  final bool hasConflict;
  final List<CalendarEvent> overlappingEvents;
  final List<SlotSuggestion> suggestedAlternatives;

  static const ConflictInfo none = ConflictInfo(
    hasConflict: false,
    overlappingEvents: <CalendarEvent>[],
    suggestedAlternatives: <SlotSuggestion>[],
  );
}
