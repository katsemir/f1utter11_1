import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/api_service.dart';

class CreateEditScreen extends StatefulWidget {
  const CreateEditScreen({
    super.key,
    required this.apiService,
    this.user,
  });

  final ApiService apiService;
  final User? user;

  @override
  State<CreateEditScreen> createState() => _CreateEditScreenState();
}

class _CreateEditScreenState extends State<CreateEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  bool _isSaving = false;

  bool get _isEditMode => widget.user != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.user?.name ?? '',
    );
    _emailController = TextEditingController(
      text: widget.user?.email ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.user?.phone ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Введіть ім’я';
    }
    if (text.length < 2) {
      return 'Ім’я має містити мінімум 2 символи';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Введіть email';
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(text)) {
      return 'Введіть коректний email';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Введіть номер телефону';
    }
    return null;
  }

  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final preparedUser = User(
        id: widget.user?.id,
        name: _nameController.text.trim(),
        username: widget.user?.username ?? '',
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        website: widget.user?.website ?? '',
        address: widget.user?.address ??
            Address(
              street: '',
              suite: '',
              city: '',
              zipcode: '',
              geo: Geo(
                lat: '0',
                lng: '0',
              ),
            ),
        company: widget.user?.company ??
            Company(
              name: '',
              catchPhrase: '',
              bs: '',
            ),
      );

      if (_isEditMode) {
        final updatedUser = await widget.apiService.updateUser(
          widget.user!.id!,
          preparedUser,
        );

        if (!mounted) return;
        Navigator.pop(context, updatedUser);
      } else {
        final createdUser = await widget.apiService.createUser(preparedUser);

        if (!mounted) return;
        Navigator.pop(context, createdUser);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Редагувати користувача' : 'Створити користувача'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _isEditMode ? 'Редагування даних' : 'Новий користувач',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Ім’я',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: _validateName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Телефон',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                    ),
                    validator: _validatePhone,
                    onFieldSubmitted: (_) => _isSaving ? null : _saveUser(),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _saveUser,
                    icon: _isSaving
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : Icon(_isEditMode ? Icons.save : Icons.add),
                    label: Text(_isEditMode ? 'Зберегти зміни' : 'Створити'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}