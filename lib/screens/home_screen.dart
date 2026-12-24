import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../providers/my_parcels_provider.dart';
import '../widgets/common.dart';
import '../widgets/load_view.dart';
import '../widgets/parcel_card.dart';

/// Хэрэглэгчийн нүүр: нийт төлбөр, өөрийн ачаанууд.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyParcelsProvider>();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Сайн уу, ${provider.user.name}'), actions: const [LogoutButton()]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/home/new'),
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),
      body: Column(
        children: [
          if (provider.offline) const OfflineBanner(),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Нийт төлбөр (олгогдоогүй ачаа)',
                    style: TextStyle(color: scheme.onPrimaryContainer)),
                Text(
                  formatPrice(provider.totalDue),
                  key: const Key('total-due'),
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(color: scheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => provider.load(showLoading: false),
              child: LoadView(
                source: provider,
                onRetry: provider.load,
                isEmpty: provider.parcels.isEmpty,
                emptyText: 'Ачаа алга. «Ачаа нэмэх» товчоор бүртгүүлнэ үү.',
                builder: (context) => ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: provider.parcels.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 4),
                  itemBuilder: (context, i) {
                    final parcel = provider.parcels[i];
                    return ParcelCard(
                      parcel: parcel,
                      onTap: () => context.go('/home/parcel/${parcel.id}'),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
