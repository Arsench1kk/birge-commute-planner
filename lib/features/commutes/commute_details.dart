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
}
