import 'package:flutter/material.dart';

import '../../features/account/settings_screen.dart';
import '../../features/commutes/commutes_screen.dart';
import '../../features/commutes/weekly_schedule_screen.dart';
import '../../features/locations/locations_screen.dart';
import 'commute_badge.dart';

part 'passenger_shell_state.dart';

class PassengerShell extends StatefulWidget {
  const PassengerShell({super.key});

  @override
  State<PassengerShell> createState() => _PassengerShellState();
}
