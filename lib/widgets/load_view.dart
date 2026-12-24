import 'package:material_ui/material_ui.dart';

import '../providers/loadable.dart';

/// Ачаалж буй / алдаа / хоосон / өгөгдөлтэй 4 төлөвийг нэг газар зурна.
class LoadView extends StatelessWidget {
  const LoadView({
    super.key,
    required this.source,
    required this.onRetry,
    required this.builder,
    this.isEmpty = false,
    this.emptyText = '',
  });

  final Loadable source;
  final VoidCallback onRetry;
  final WidgetBuilder builder;
  final bool isEmpty;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return switch (source.state) {
      LoadState.loading => const Center(child: CircularProgressIndicator()),
      LoadState.error => _Message(
          icon: Icons.error_outline,
          text: source.error!,
          action: OutlinedButton(onPressed: onRetry, child: const Text('Дахин оролдох')),
        ),
      LoadState.ready when isEmpty => _Message(icon: Icons.inventory_2_outlined, text: emptyText),
      LoadState.ready => builder(context),
    };
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    // Хоосон үед ч доош татаж шинэчлэх боломжтой байхын тулд scroll-той.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 12),
                Text(text, textAlign: TextAlign.center),
                if (action != null) ...[const SizedBox(height: 16), action!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
