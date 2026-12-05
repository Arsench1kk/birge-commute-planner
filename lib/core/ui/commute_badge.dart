import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/commutes/commutes_notifier.dart';

class CommuteBadge extends StatelessWidget {
  const CommuteBadge({super.key});

  @override
  Widget build(BuildContext context) {
    // A save or connectivity change only redraws the badge if the count changed.
    final count = context.select<CommutesNotifier, int>(
      (state) => state.items.length,
    );
    return Badge(
      isLabelVisible: count != 0,
      label: Text('$count'),
      child: const Icon(Icons.route_outlined),
    );
  }
}
