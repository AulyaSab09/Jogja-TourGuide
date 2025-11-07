import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:pa_mobile/screens/login_screen.dart';
import 'package:pa_mobile/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passwordC = TextEditingController();
  final _fullNameC = TextEditingController();
  final _phoneC = TextEditingController();
  final _nationalityC = TextEditingController();
  String? _gender;
  DateTime? _dob;
  File? _imageFile;
  bool _obscure = true;
  bool _submitting = false;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(1950),
      lastDate: now,
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    try {
      final ok = await AuthService().registerExtended(
        username: _usernameC.text.trim(),
        email: _emailC.text.trim(),
        password: _passwordC.text.trim(),
        fullName: _fullNameC.text.trim(),
        phone: _phoneC.text.trim(),
        nationality: _nationalityC.text.trim(),
        gender: _gender,
        dob: _dob != null ? DateFormat('dd MMMM yyyy').format(_dob!) : null,
        photoPath: _imageFile?.path,
      );

      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful! Please log in.')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email already registered')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Register error: $e')),
      );
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF1E88E5);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 🔹 HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                color: blue,
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/icon.png',
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Create your Account',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Fill in the form below to create an account',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              // 🔹 FORM
              Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _buildTextField(_fullNameC, 'Full Name', Icons.badge),
                          const SizedBox(height: 12),
                          _buildTextField(_usernameC, 'Username', Icons.person),
                          const SizedBox(height: 12),
                          _buildTextField(_emailC, 'Email', Icons.email),
                          const SizedBox(height: 12),
                          _buildTextField(_phoneC, 'Phone Number', Icons.phone),
                          const SizedBox(height: 12),
                          _buildTextField(_nationalityC, 'Nationality', Icons.flag),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: RadioListTile(
                                  title: const Text("Male"),
                                  value: "Male",
                                  groupValue: _gender,
                                  onChanged: (v) =>
                                      setState(() => _gender = v as String),
                                ),
                              ),
                              Expanded(
                                child: RadioListTile(
                                  title: const Text("Female"),
                                  value: "Female",
                                  groupValue: _gender,
                                  onChanged: (v) =>
                                      setState(() => _gender = v as String),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),
                          ListTile(
                            title: Text(_dob == null
                                ? 'Select Date of Birth'
                                : DateFormat('dd MMMM yyyy').format(_dob!)),
                            trailing: const Icon(Icons.calendar_today),
                            onTap: _pickDate,
                          ),
                          const SizedBox(height: 12),

                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              height: 120,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: _imageFile == null
                                  ? const Center(child: Text("Tap to upload profile photo"))
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.file(_imageFile!,
                                          fit: BoxFit.cover, width: double.infinity),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 18),
                          _buildPasswordField(),
                          const SizedBox(height: 18),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _submitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: blue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: _submitting
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text("Sign Up"),
                            ),
                          ),

                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Already have an account?  '),
                              GestureDetector(
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const LoginScreen()),
                                  );
                                },
                                child: const Text(
                                  'Log In',
                                  style: TextStyle(
                                    color: blue,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🧱 Field builder agar rapi dan konsisten
  Widget _buildTextField(TextEditingController c, String hint, IconData icon) {
    return TextFormField(
      controller: c,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordC,
      obscureText: _obscure,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.lock),
        hintText: 'Password',
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon:
              Icon(_obscure ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}
