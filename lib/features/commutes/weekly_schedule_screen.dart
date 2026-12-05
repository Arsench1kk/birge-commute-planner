import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/resource_view.dart';
import '../../core/ui/route_names.dart';
import 'commute_card.dart';
import 'commute_plan.dart';
import 'commutes_notifier.dart';

part 'weekly_schedule_screen_state.dart';

class WeeklyScheduleScreen extends StatefulWidget {
  const WeeklyScheduleScreen({super.key});

  @override
  State<WeeklyScheduleScreen> createState() => _WeeklyScheduleScreenState();
}
