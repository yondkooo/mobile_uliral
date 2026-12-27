import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/parcel_status.dart';
import '../providers/admin_parcels_provider.dart';
import '../providers/loadable.dart';
import '../widgets/common.dart';
import '../widgets/load_view.dart';
import '../widgets/parcel_card.dart';

/// Админы нүүр: бүх ачаа, хайлт, төлвийн шүүлт (тоотойгоо).
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminParcelsProvider>();
    final showList = provider.state == LoadState.ready && provider.parcels.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Бүх ачаа'), actions: const [LogoutButton()]),
      body: RefreshIndicator(
        onRefresh: () => provider.load(showLoading: false),
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          // 0 — хайлт, тоо; дараа нь ачаанууд, эсвэл ачаалж буй/алдаа/хоосон төлөв.
          itemCount: showList ? provider.parcels.length + 1 : 2,
          itemBuilder: (context, i) {
            if (i == 0) return _header(provider);
            if (!showList) {
              return SizedBox(
                height: 260,
                child: LoadView(
                  source: provider,
                  onRetry: provider.load,
                  isEmpty: true,
                  emptyText:
                      provider.isFiltered ? 'Хайлтад тохирох ачаа алга.' : 'Бүртгэлтэй ачаа алга.',
                  builder: (_) => const SizedBox.shrink(),
                ),
              );
            }
            final parcel = provider.parcels[i - 1];
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: ParcelCard(
                parcel: parcel,
                showOwner: true,
                onTap: () => context.go('/admin/parcel/${parcel.id}'),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _header(AdminParcelsProvider provider) {
    // 2 мөр × 3 нүд: «Бүгд» ба 5 төлөв.
    final tiles = [
      _CountTile(
        label: 'Бүгд',
        count: provider.total,
        selected: provider.status == null,
        onTap: () => provider.setStatus(null),
      ),
      for (final status in ParcelStatus.values)
        _CountTile(
          label: status.label,
          count: provider.countOf(status),
          selected: provider.status == status,
          onTap: () => provider.setStatus(status),
        ),
    ];
    return Column(
      children: [
        if (provider.offline) const OfflineBanner(),
        Container(
          color: AppColors.ink,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            children: [
              TextField(
                key: const Key('admin-search'),
                controller: _search,
                onChanged: provider.setQuery,
                decoration: InputDecoration(
                  hintText: 'Трак код эсвэл утас',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Цэвэрлэх',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _search.clear();
                      provider.setQuery('');
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(spacing: 8, children: tiles.sublist(0, 3)),
              const SizedBox(height: 8),
              Row(spacing: 8, children: tiles.sublist(3)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Төлвийн тоо; дарахад тэр төлвөөр шүүнэ.
class _CountTile extends StatelessWidget {
  const _CountTile(
      {required this.label, required this.count, required this.selected, required this.onTap});

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ink : Colors.white;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? AppColors.accent : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$count',
                      style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w800)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, style: TextStyle(color: color, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
