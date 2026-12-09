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

  CommuteDetails returnDraft() => CommuteDetails(
    plan: CommutePlan(
      id: '',
      originPlaceKey: plan.destinationPlaceKey,
      destinationPlaceKey: plan.originPlaceKey,
      originSearch: plan.destinationSearch,
      destinationSearch: plan.originSearch,
      startDate: plan.startDate,
      weekdays: plan.weekdays,
      arrivalTime: plan.arrivalTime,
      maxWalkMinutes: plan.maxWalkMinutes,
      tripType: plan.tripType,
    ),
    origin: destination,
    destination: origin,
  );

  Uri? get directionsUri {
    final from = origin?.geometry;
    final to = destination?.geometry;
    if (from == null || to == null) return null;
    return Uri.https('www.openstreetmap.org', '/directions', {
      'engine': 'fossgis_osrm_car',
      'route':
          '${from.latitude},${from.longitude};${to.latitude},${to.longitude}',
    });
  }
}
