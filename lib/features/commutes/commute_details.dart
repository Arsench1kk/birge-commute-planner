import '../locations/place.dart';
import 'commute_plan.dart';

final class CommuteDetails {
  const CommuteDetails({required this.plan, this.origin, this.destination});

  factory CommuteDetails.join(CommutePlan plan, Iterable<Place> places) {
    final byKey = {for (final place in places) place.key: place};
    return CommuteDetails(
      plan: plan,
      origin: byKey[plan.originPlaceKey],
      destination: byKey[plan.destinationPlaceKey],
    );
  }

  final CommutePlan plan;
  final Place? origin;
  final Place? destination;

  /// The plan as one line for the clipboard. A point missing from the
  /// catalogue falls back to the text it was searched by.
  String shareText() {
    final days = plan.weekdays.map((day) => weekdayLabels[day - 1]).join(', ');
    final from = origin?.label ?? plan.originSearch;
    final to = destination?.label ?? plan.destinationSearch;
    return '${plan.tripType.label}: $from → $to · к ${plan.arrivalTime} · '
        '$days · с ${dateLabel(plan.startDate)}';
  }
}
