import 'package:flutter/material.dart';

import '../../core/ui/route_names.dart';
import 'commute_plan.dart';

class CommuteCard extends StatelessWidget {
  const CommuteCard({required this.plan, super.key});

  final CommutePlan plan;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed<void>(
          context,
          Routes.commuteDetails,
          arguments: plan.id,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.route_outlined, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      plan.tripType.label,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${plan.originSearch} → ${plan.destinationSearch}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'К ${plan.arrivalTime} · ${plan.weekdays.map((day) => weekdayLabels[day - 1]).join(', ')}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
