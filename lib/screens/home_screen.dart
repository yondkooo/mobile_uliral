import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/parcel_status.dart';
import '../providers/loadable.dart';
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
    final showList = provider.state == LoadState.ready && provider.parcels.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text('Сайн уу, ${provider.user.name}'), actions: const [LogoutButton()]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/home/new'),
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.load(showLoading: false),
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 96),
          // 0 — толгой; дараа нь ачаанууд, эсвэл ачаалж буй/алдаа/хоосон төлөв.
          itemCount: showList ? provider.parcels.length + 1 : 2,
          itemBuilder: (context, i) {
            if (i == 0) return _Header(provider: provider);
            if (!showList) {
              return SizedBox(
                height: 320,
                child: LoadView(
                  source: provider,
                  onRetry: provider.load,
                  isEmpty: true,
                  emptyText: 'Ачаа алга. «Ачаа нэмэх» товчоор бүртгүүлнэ үү.',
                  builder: (_) => const SizedBox.shrink(),
                ),
              );
            }
            final parcel = provider.parcels[i - 1];
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: ParcelCard(
                parcel: parcel,
                onTap: () => context.go('/home/parcel/${parcel.id}'),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Нийт төлбөр, идэвхтэй ачааны тоо.
class _Header extends StatelessWidget {
  const _Header({required this.provider});

  final MyParcelsProvider provider;

  @override
  Widget build(BuildContext context) {
    final active = provider.parcels.where((p) => p.status != ParcelStatus.delivered).length;
    return Column(
      children: [
        if (provider.offline) const OfflineBanner(),
        Container(
          width: double.infinity,
          color: AppColors.ink,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Нийт төлбөр', style: TextStyle(color: AppColors.inkSoft, fontSize: 15)),
              Text(
                formatPrice(provider.totalDue),
                key: const Key('total-due'),
                style: const TextStyle(
                    color: Colors.white, fontSize: 40, height: 1.25, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text('Олгогдоогүй $active ачаа',
                  style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
