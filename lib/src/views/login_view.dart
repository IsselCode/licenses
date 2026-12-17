import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/core/app/consts.dart';
import 'package:licenses/core/services/navigation_service.dart';
import 'package:licenses/core/services/reg_exp_service.dart';
import 'package:licenses/core/services/toast_service.dart';
import 'package:licenses/inject_container.dart';
import 'package:licenses/src/controllers/authentication_controller.dart';
import 'package:licenses/src/views/home_view.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSigningIn = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final validation = locator<FormFieldValidationService>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: SizedBox(
              width: 273,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 30,
                  children: [
                    Image.asset(AppAssets.logo, height: 192, width: 192),
                    Text('Ingresar', style: textTheme.displayLarge),
                    Column(
                      spacing: 20,
                      children: [
                        IsselTextFormField(
                          hintText: 'Correo electrónico',
                          prefixIcon: Icons.email_outlined,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: validation.email,
                        ),
                        IsselTextFormField(
                          hintText: 'Contraseña',
                          prefixIcon: Icons.lock_outline,
                          controller: _passwordController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _signIn(),
                          validator: (value) => value == null || value.isEmpty
                              ? 'Campo requerido'
                              : null,
                        ),
                        IsselButton(
                          text: 'Ingresar',
                          onTap: _isSigningIn ? null : _signIn,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _signIn() async {
    if (_isSigningIn || !_formKey.currentState!.validate()) return;

    final controller = context.read<AuthenticationController>();
    final overlay = context.loaderOverlay;
    FocusScope.of(context).unfocus();
    setState(() => _isSigningIn = true);
    overlay.show();

    try {
      final response = await controller.signIn(
        _emailController.text,
        _passwordController.text,
      );
      if (!mounted) return;

      if (response.success) {
        locator<NavigationService>().pushAndRemoveUntil(
          const HomeView(),
          page: AppPage.workspace,
        );
      } else {
        locator<ToastService>().error(response.message ?? '');
      }
    } finally {
      if (mounted) {
        overlay.hide();
        setState(() => _isSigningIn = false);
      }
    }
  }
}
