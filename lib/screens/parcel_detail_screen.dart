import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/cargo_rules.dart';
import '../providers/parcel_detail_provider.dart';
import '../widgets/common.dart';
import '../widgets/load_view.dart';
import '../widgets/parcel_info.dart';

/// Хэрэглэгчийн дэлгэрэнгүй: жин, үнэ, төлөвийн түүх, засах/устгах.
class ParcelDetailScreen extends StatelessWidget {
  const ParcelDetailScreen({super.key});

  Future<void> _delete(BuildContext context, ParcelDetailProvider provider) async {
    final ok = await confirm(context,
        title: 'Ачаа устгах уу?',
        message: '${provider.parcel!.trackCode} бүртгэлийг буцаах боломжгүй.',
        action: 'Устгах');
    if (!ok) return;
    final error = await provider.delete();
    if (!context.mounted) return;
    showMessage(context, error ?? 'Устгалаа');
    if (error == null) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParcelDetailProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ачааны дэлгэрэнгүй')),
      body: LoadView(
        source: provider,
        onRetry: provider.load,
        builder: (context) {
          final parcel = provider.parcel!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ParcelInfo(parcel: parcel),
              const SizedBox(height: 8),
              StatusTimeline(history: parcel.history),
              if (modifyError(provider.user, parcel) == null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: provider.busy
                      ? null
                      : () => context.go('/home/parcel/${parcel.id}/edit'),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Засах'),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: provider.busy ? null : () => _delete(context, provider),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Устгах'),
                  style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
