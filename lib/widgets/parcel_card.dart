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
    final status = parcel.status;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusIcon(status: status),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(parcel.trackCode,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: trackCodeStyle),
                        const SizedBox(height: 2),
                        Text(parcel.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
              if (showOwner) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 16, color: AppColors.muted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text('${parcel.ownerName} · ${parcel.ownerPhone}',
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              StatusProgress(status: status),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(status.label,
                        style: TextStyle(color: status.color, fontWeight: FontWeight.w600)),
                  ),
                  Text(
                    formatPrice(parcel.price),
                    style: parcel.price == null
                        ? const TextStyle(color: AppColors.muted, fontSize: 13)
                        : const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Төлвийн өнгөтэй дөрвөлжин дүрс.
class StatusIcon extends StatelessWidget {
  const StatusIcon({super.key, required this.status});

  final ParcelStatus status;

  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: status.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(status.icon, color: status.color),
      );
}

/// 5 шатны явц: туулсан шат бүр өнгөтэй.
class StatusProgress extends StatelessWidget {
  const StatusProgress({super.key, required this.status});

  final ParcelStatus status;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (final step in ParcelStatus.values)
            Expanded(
              child: Container(
                height: 6,
                margin: EdgeInsets.only(right: step == ParcelStatus.values.last ? 0 : 4),
                decoration: BoxDecoration(
                  color: step.index <= status.index ? status.color : AppColors.line,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      );
}
