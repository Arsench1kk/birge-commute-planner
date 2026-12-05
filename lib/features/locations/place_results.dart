import 'place.dart';

final class PlaceResults {
  PlaceResults(Iterable<Place> places, {this.stale = false})
    : places = List.unmodifiable(places);

  final List<Place> places;
  final bool stale;
}
