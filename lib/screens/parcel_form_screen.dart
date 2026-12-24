import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/cargo_rules.dart';
import '../core/validators.dart';
import '../providers/new_parcel_provider.dart';
import '../providers/parcel_detail_provider.dart';
import '../widgets/common.dart';
import '../widgets/load_view.dart';

/// /home/new
class NewParcelScreen extends StatelessWidget {
  const NewParcelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NewParcelProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ачаа нэмэх')),
      body: _ParcelForm(
        busy: provider.busy,
        onSubmit: (code, description) =>
            provider.create(trackCode: code, description: description),
        onSaved: () => context.go('/home'),
      ),
    );
  }
}

/// /home/parcel/:id/edit
class EditParcelScreen extends StatelessWidget {
  const EditParcelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParcelDetailProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ачаа засах')),
      body: LoadView(
        source: provider,
        onRetry: provider.load,
        builder: (context) {
          final parcel = provider.parcel!;
          final denied = modifyError(provider.user, parcel);
          if (denied != null) return Center(child: Text(denied));
          return _ParcelForm(
            initialCode: parcel.trackCode,
            initialDescription: parcel.description,
            busy: provider.busy,
            onSubmit: (code, description) =>
                provider.edit(trackCode: code, description: description),
            onSaved: () => context.go('/home/parcel/${parcel.id}'),
          );
        },
      ),
    );
  }
}

class _ParcelForm extends StatefulWidget {
  const _ParcelForm({
    this.initialCode = '',
    this.initialDescription = '',
    required this.busy,
    required this.onSubmit,
    required this.onSaved,
  });

  final String initialCode;
  final String initialDescription;
  final bool busy;

  /// Алдааны мессеж, эсвэл амжилттай бол null.
  final Future<String?> Function(String code, String description) onSubmit;
  final VoidCallback onSaved;

  @override
  State<_ParcelForm> createState() => _ParcelFormState();
}

class _ParcelFormState extends State<_ParcelForm> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.initialCode);
  late final _description = TextEditingController(text: widget.initialDescription);
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final error = await widget.onSubmit(_code.text, _description.text);
    if (!mounted) return;
    if (error == null) {
      showMessage(context, 'Хадгаллаа');
      widget.onSaved();
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextFormField(
            key: const Key('parcel-code'),
            controller: _code,
            decoration: const InputDecoration(
                labelText: 'Трак код', helperText: '8–20 латин үсэг, тоо. Том үсгээр хадгална'),
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            maxLength: 20,
            validator: validateTrackCode,
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('parcel-description'),
            controller: _description,
            decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
            maxLines: 3,
            minLines: 1,
            maxLength: 200,
            validator: validateDescription,
          ),
          const SizedBox(height: 16),
          ErrorText(_error),
          SubmitButton(label: 'Хадгалах', busy: widget.busy, onPressed: _submit),
        ],
      ),
    );
  }
}
