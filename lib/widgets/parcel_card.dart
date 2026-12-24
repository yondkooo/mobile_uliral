import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';

class ParcelCard extends StatelessWidget {
  const ParcelCard({super.key, required this.parcel, required this.onTap, this.showOwner = false});

  final Parcel parcel;
  final VoidCallback onTap;

  /// Админд эзний нэр, утсыг харуулна.
  final bool showOwner;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(parcel.trackCode, style: text.titleMedium),
              const SizedBox(height: 2),
              Text(parcel.description, maxLines: 1, overflow: TextOverflow.ellipsis),
              if (showOwner) ...[
                const SizedBox(height: 4),
                Text('${parcel.ownerName} · ${parcel.ownerPhone}', style: text.bodySmall),
              ],
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  StatusBadge(status: parcel.status),
                  Text(formatPrice(parcel.price),
                      style: parcel.price == null ? text.bodySmall : text.titleSmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final ParcelStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 16, color: status.color),
          const SizedBox(width: 6),
          Text(status.label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
