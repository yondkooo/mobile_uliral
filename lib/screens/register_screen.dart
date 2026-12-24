import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/common.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthProvider>().register(_name.text, _phone.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Бүртгүүлэх')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              key: const Key('register-name'),
              controller: _name,
              decoration: const InputDecoration(labelText: 'Нэр'),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: validateName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('register-phone'),
              controller: _phone,
              decoration: const InputDecoration(labelText: 'Утас'),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              textInputAction: TextInputAction.next,
              validator: validatePhone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('register-password'),
              controller: _password,
              decoration: const InputDecoration(
                  labelText: 'Нууц үг', helperText: 'Хамгийн багадаа 6 тэмдэгт'),
              obscureText: true,
              onFieldSubmitted: (_) => _submit(),
              validator: validatePassword,
            ),
            const SizedBox(height: 24),
            ErrorText(auth.error),
            SubmitButton(label: 'Бүртгүүлэх', busy: auth.busy, onPressed: _submit),
            TextButton(
              onPressed: auth.busy
                  ? null
                  : () {
                      auth.clearError();
                      context.go('/login');
                    },
              child: const Text('Бүртгэлтэй юу? Нэвтрэх'),
            ),
          ],
        ),
      ),
    );
  }
}
