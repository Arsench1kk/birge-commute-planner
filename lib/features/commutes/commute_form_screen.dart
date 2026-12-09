import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/api_message.dart';
import '../../core/ui/busy_indicator.dart';
import '../../core/ui/route_names.dart';
import '../locations/place.dart';
import 'commute_details.dart';
import 'commute_plan.dart';
import 'commutes_notifier.dart';
import 'trip_type.dart';

part 'commute_form_screen_state.dart';

class CommuteFormScreen extends StatefulWidget {
  const CommuteFormScreen({
    this.start,
    this.initial,
    required this.onSave,
    super.key,
  });

  final Place? start;
  final CommuteDetails? initial;
  final Future<CommutePlan?> Function(CommutePlan) onSave;

  @override
  State<CommuteFormScreen> createState() => _CommuteFormScreenState();
}
