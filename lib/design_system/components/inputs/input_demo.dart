import 'package:flutter/material.dart';
import 'text_field_widget.dart';
import '../../tokens/app_spacing.dart';

/// Demo screen to showcase input field components
class InputDemo extends StatefulWidget {
  const InputDemo({super.key});

  @override
  State<InputDemo> createState() => _InputDemoState();
}

class _InputDemoState extends State<InputDemo> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  
  String? _emailError;
  String? _nameSuccess;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _validateEmail(String value) {
    setState(() {
      if (value.isEmpty) {
        _emailError = null;
      } else if (!value.contains('@')) {
        _emailError = 'Please enter a valid email address';
      } else {
        _emailError = null;
      }
    });
  }

  void _validateName(String value) {
    setState(() {
      if (value.length >= 3) {
        _nameSuccess = 'Name looks good!';
      } else {
        _nameSuccess = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Field Demo'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Basic text field
            TextFieldWidget(
              label: 'Name',
              hint: 'Enter your name',
              controller: _nameController,
              onChanged: _validateName,
              successText: _nameSuccess,
              prefixIcon: const Icon(Icons.person_outline, size: 20),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Email field with validation
            TextFieldWidget(
              label: 'Email',
              hint: 'Enter your email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              onChanged: _validateEmail,
              errorText: _emailError,
              prefixIcon: const Icon(Icons.email_outlined, size: 20),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Password field with toggle
            TextFieldWidget(
              label: 'Password',
              hint: 'Enter your password',
              controller: _passwordController,
              obscureText: true,
              showPasswordToggle: true,
              prefixIcon: const Icon(Icons.lock_outline, size: 20),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Multi-line text field
            TextFieldWidget(
              label: 'Bio',
              hint: 'Tell us about yourself',
              controller: _bioController,
              maxLines: 4,
              minLines: 4,
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Disabled field
            const TextFieldWidget(
              label: 'Disabled Field',
              hint: 'This field is disabled',
              enabled: false,
              prefixIcon: Icon(Icons.block, size: 20),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Field with custom suffix
            TextFieldWidget(
              label: 'Search',
              hint: 'Search for something',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear, size: 20),
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
