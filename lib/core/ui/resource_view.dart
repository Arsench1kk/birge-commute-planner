import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'api_message.dart';

class ResourceView extends StatelessWidget {
  const ResourceView({
    required this.loading,
    required this.error,
    required this.empty,
    required this.retry,
    required this.emptyText,
    required this.emptyAction,
    required this.emptyLabel,
    required this.child,
    this.retryLabel = 'Повторить',
    super.key,
  });

  final bool loading;
  final ApiException? error;
  final bool empty;
  final VoidCallback retry;
  final String retryLabel;
  final String emptyText;
  final VoidCallback emptyAction;
  final String emptyLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final failure = error;
    if (failure == null && !empty) return child;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              failure == null ? Icons.route_outlined : Icons.cloud_off,
              size: 36,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              failure == null ? emptyText : apiMessage(failure),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: failure == null ? emptyAction : retry,
              child: Text(failure == null ? emptyLabel : retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}
