import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/ui/route_names.dart';
import '../commutes/commute_plan.dart';
import 'place.dart';

class LocationDetailsScreen extends StatelessWidget {
  const LocationDetailsScreen({
    required this.place,
    required this.picking,
    super.key,
  });

  final Place place;
  final bool picking;

  Future<void> _open(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(
        place.mapUri,
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      // The external browser could not be opened.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть карту.')),
      );
    }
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
        Text([place.city ?? 'Алматы', ?place.street].join(' · ')),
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
          onPressed: () => _open(context),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Открыть в OpenStreetMap'),
        ),
      ],
    ),
  );
}
