import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_layout.dart';
import '../widgets/common.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    // Амжилттай бол router-ийн redirect ролийнх нь нүүр рүү шилжүүлнэ.
    context.read<AuthProvider>().login(_phone.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Form(
      key: _formKey,
      child: AuthLayout(
        title: 'Карго',
        subtitle: 'Ачаагаа бүртгүүлж, явцыг нь хянаарай',
        children: [
          TextFormField(
            key: const Key('login-phone'),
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
            key: const Key('login-password'),
            controller: _password,
            decoration: const InputDecoration(
                labelText: 'Нууц үг', prefixIcon: Icon(Icons.lock_outline)),
            obscureText: true,
            onFieldSubmitted: (_) => _submit(),
            validator: validatePassword,
          ),
          const SizedBox(height: 16),
          ErrorText(auth.error),
          SubmitButton(label: 'Нэвтрэх', busy: auth.busy, onPressed: _submit),
          TextButton(
            onPressed: auth.busy
                ? null
                : () {
                    auth.clearError();
                    context.go('/register');
                  },
            child: const Text('Шинээр бүртгүүлэх'),
          ),
        ],
      ),
    );
  }
}
