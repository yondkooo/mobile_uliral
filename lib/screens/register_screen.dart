import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_layout.dart';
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
    return Form(
      key: _formKey,
      child: AuthLayout(
        title: 'Шинэ бүртгэл',
        subtitle: 'Утасны дугаараар бүртгүүлнэ',
        children: [
          TextFormField(
            key: const Key('register-name'),
            controller: _name,
            decoration: const InputDecoration(
                labelText: 'Нэр', prefixIcon: Icon(Icons.person_outline)),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: validateName,
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('register-phone'),
            controller: _phone,
            decoration: const InputDecoration(
                labelText: 'Утас', prefixIcon: Icon(Icons.phone_outlined)),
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
                labelText: 'Нууц үг', prefixIcon: Icon(Icons.lock_outline), helperText: 'Хамгийн багадаа 6 тэмдэгт'),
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
    );
  }
}
