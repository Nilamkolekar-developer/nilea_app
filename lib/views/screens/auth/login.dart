import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/logic/controller/login/login_controller.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageLayout(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Form(
                    key: controller.formKey,
                    child: Obx(() => _fields(context)),
                  ),
                  const SizedBox(height: 24),
                  // Never shown in the released app.
                  if (kDebugMode)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.goldLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Demo admin: admin@nilea.com / admin123\n'
                        'Demo customer: customer@nilea.com / customer123',
                        style: TextStyle(fontSize: 13, height: 1.6),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fields(BuildContext context) {
    final isNew = controller.isNewAccount.value;
    final loading = controller.auth.isLoading.value;
    final error = controller.auth.loginError.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isNew ? 'Create account' : 'Sign in',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          isNew
              ? 'Save your bag and wishlist for next time.'
              : 'Welcome back. Your bag and wishlist are waiting.',
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 32),
        if (isNew) ...[
          TextFormField(
            controller: controller.name,
            validator: controller.validName,
            maxLength: 60,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Your name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          key: const ValueKey('email'),
          controller: controller.email,
          validator: controller.validEmail,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const ValueKey('password'),
          controller: controller.password,
          validator: controller.validPassword,
          obscureText: true,
          onFieldSubmitted: (_) => controller.submit(),
          decoration: InputDecoration(
            labelText: 'Password',
            helperText: isNew ? 'At least 8 characters' : null,
            border: const OutlineInputBorder(),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(
            error,
            style: const TextStyle(color: Colors.redAccent, fontSize: 13),
          ),
        ],
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: loading ? null : controller.submit,
          child: Text(
            loading ? 'PLEASE WAIT...' : (isNew ? 'CREATE ACCOUNT' : 'SIGN IN'),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: loading ? null : controller.changeMode,
          child: Text(
            isNew
                ? 'Already have an account? Sign in'
                : 'New here? Create an account',
          ),
        ),
      ],
    );
  }
}