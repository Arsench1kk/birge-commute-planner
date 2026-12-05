import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/busy_indicator.dart';
import '../../core/ui/resource_view.dart';
import '../../core/ui/route_names.dart';
import 'locations_notifier.dart';
import 'place.dart';

part 'locations_screen_state.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({this.picking = false, super.key});

  final bool picking;

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}
