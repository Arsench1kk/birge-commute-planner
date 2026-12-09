import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/api_message.dart';
import '../../core/ui/busy_indicator.dart';
import '../../core/ui/resource_view.dart';
import '../../core/ui/route_names.dart';
import 'commute_details.dart';
import 'commute_plan.dart';
import 'commutes_notifier.dart';

part 'commute_details_screen_state.dart';

class CommuteDetailsScreen extends StatefulWidget {
  const CommuteDetailsScreen({required this.id, super.key});

  final String id;

  @override
  State<CommuteDetailsScreen> createState() => _CommuteDetailsScreenState();
}
