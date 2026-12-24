import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/parcel_status.dart';
import '../providers/admin_parcels_provider.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('Админ — Бүх ачаа'), actions: const [LogoutButton()]),
      body: Column(
        children: [
          if (provider.offline) const OfflineBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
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
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text('Бүгд (${provider.total})'),
                  selected: provider.status == null,
                  onSelected: (_) => provider.setStatus(null),
                ),
                for (final status in ParcelStatus.values)
                  ChoiceChip(
                    label: Text('${status.label} (${provider.countOf(status)})'),
                    selected: provider.status == status,
                    onSelected: (_) => provider.setStatus(status),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => provider.load(showLoading: false),
              child: LoadView(
                source: provider,
                onRetry: provider.load,
                isEmpty: provider.parcels.isEmpty,
                emptyText:
                    provider.isFiltered ? 'Хайлтад тохирох ачаа алга.' : 'Бүртгэлтэй ачаа алга.',
                builder: (context) => ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: provider.parcels.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 4),
                  itemBuilder: (context, i) {
                    final parcel = provider.parcels[i];
                    return ParcelCard(
                      parcel: parcel,
                      showOwner: true,
                      onTap: () => context.go('/admin/parcel/${parcel.id}'),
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
