import 'package:flutter/material.dart';

import '../../core/ui/open_map.dart';
import '../../core/ui/route_names.dart';
import '../commutes/commute_plan.dart';
import 'place.dart';

class LocationDetailsScreen extends StatelessWidget {
  const LocationDetailsScreen({
    required this.place,
    required this.picking,
    this.demo = false,
    super.key,
  });

  final Place place;
  final bool picking;
  final bool demo;

  Uri get _mapUri {
    if (!demo) return place.mapUri;
    final point = place.geometry;
    return Uri.https('www.openstreetmap.org', '/', {
      'mlat': '${point.latitude}',
      'mlon': '${point.longitude}',
    }).replace(fragment: 'map=16/${point.latitude}/${point.longitude}');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Место')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Icon(
          Icons.location_on_outlined,
          size: 60,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(place.label, style: Theme.of(context).textTheme.headlineMedium),
        Text(place.address),
        const SizedBox(height: 12),
        Text(
          '${place.geometry.latitude.toStringAsFixed(5)}, ${place.geometry.longitude.toStringAsFixed(5)}',
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () {
            if (picking) {
              Navigator.pop(context, place);
            } else {
              Navigator.pushNamed<CommutePlan>(
                context,
                Routes.commuteForm,
                arguments: place,
              );
            }
          },
          icon: const Icon(Icons.add),
          label: Text(
            picking ? 'Выбрать место' : 'Запланировать поездку отсюда',
          ),
        ),
        TextButton.icon(
          onPressed: () => openMap(context, _mapUri),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Открыть в OpenStreetMap'),
        ),
      ],
    ),
  );
}
