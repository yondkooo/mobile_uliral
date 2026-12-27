import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/cargo_rules.dart';
import '../core/formatters.dart';
import '../core/validators.dart';
import '../models/parcel_status.dart';
import '../providers/parcel_detail_provider.dart';
import '../widgets/common.dart';
import '../widgets/load_view.dart';
import '../widgets/parcel_info.dart';

/// Админы дэлгэрэнгүй: жин бүртгэх, төлөвийг нэг алхам урагшлуулах.
class AdminParcelScreen extends StatelessWidget {
  const AdminParcelScreen({super.key});

  Future<void> _advance(
      BuildContext context, ParcelDetailProvider provider, ParcelStatus next) async {
    // Буцаах боломжгүй үйлдэл тул баталгаажуулна.
    final ok = await confirm(context,
        title: 'Төлөв солих уу?',
        message: '«${provider.parcel!.status.label}» → «${next.label}». Буцаах боломжгүй.',
        action: 'Солих');
    if (!ok) return;
    final error = await provider.advance(next);
    if (context.mounted) showMessage(context, error ?? '«${next.label}» болголоо');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParcelDetailProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ачаа боловсруулах')),
      body: LoadView(
        source: provider,
        onRetry: provider.load,
        builder: (context) {
          final parcel = provider.parcel!;
          final next = parcel.status.next;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ParcelInfo(parcel: parcel, showOwner: true),
              if (weighError(provider.user, parcel) == null) ...[
                const SizedBox(height: 12),
                _WeightForm(provider: provider),
              ],
              if (next != null) ...[
                const SizedBox(height: 16),
                // Жингүй үед ч дарагдана: дүрэм зөрчсөн шалтгааныг мессежээр хэлнэ.
                SubmitButton(
                  label: '«${next.label}» болгох',
                  busy: provider.busy,
                  onPressed: () => _advance(context, provider, next),
                ),
              ],
              const SizedBox(height: 16),
              StatusTimeline(history: parcel.history),
            ],
          );
        },
      ),
    );
  }
}

class _WeightForm extends StatefulWidget {
  const _WeightForm({required this.provider});

  final ParcelDetailProvider provider;

  @override
  State<_WeightForm> createState() => _WeightFormState();
}

class _WeightFormState extends State<_WeightForm> {
  final _formKey = GlobalKey<FormState>();
  final _weight = TextEditingController();

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final error = await widget.provider.setWeight(parseWeight(_weight.text)!);
    if (mounted) showMessage(context, error ?? 'Жин бүртгэлээ');
  }

  @override
  Widget build(BuildContext context) {
    final valid = validateWeight(_weight.text) == null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('weight'),
                controller: _weight,
                decoration: InputDecoration(
                  labelText: 'Жин (кг)',
                  helperText: valid
                      ? 'Үнэ: ${formatPrice(calculatePrice(parseWeight(_weight.text)!))}'
                      : '1 кг = ${formatPrice(tariffPerKg)}, доод үнэ ${formatPrice(minPrice)}',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                validator: validateWeight,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: widget.provider.busy ? null : _save,
                child: const Text('Жин хадгалах'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
