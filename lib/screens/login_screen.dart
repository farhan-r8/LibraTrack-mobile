import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import 'dashboard_screen.dart';
import 'welcome_screen.dart'; // <-- Import halaman Welcome

class LoginScreen extends StatefulWidget {
  final bool initialLoginMode; 
  const LoginScreen({super.key, this.initialLoginMode = true});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late bool _isLoginMode; 
  bool _isPasswordVisible = false;
  final Color _primaryColor = const Color(0xFF16439C);

  @override
  void initState() {
    super.initState();
    _isLoginMode = widget.initialLoginMode; 
  }

  void _showSweetAlert({required bool isSuccess, required String title, required String text}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        if (isSuccess) {
          Future.delayed(const Duration(milliseconds: 1500), () {
            if (Navigator.canPop(context)) Navigator.pop(context);
            if (_isLoginMode) {
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const DashboardScreen()), (route) => false);
            } else {
              setState(() {
                _isLoginMode = true;
                _nameController.clear();
              });
            }
          });
        }

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isSuccess ? Icons.check_circle : Icons.error, color: isSuccess ? Colors.green : Colors.red, size: 64),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
              if (!isSuccess) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK', style: TextStyle(color: Colors.white)),
                  ),
                )
              ]
            ],
          ),
        );
      },
    );
  }

  void _submitForm() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    bool success;

    if (_isLoginMode) {
      success = await authProvider.login(_emailController.text.trim(), _passwordController.text);
      if (success) {
        _showSweetAlert(isSuccess: true, title: 'Welcome Back!', text: 'Memasuki Dashboard...');
      } else {
        _showSweetAlert(isSuccess: false, title: 'Oops...', text: authProvider.errorMessage);
      }
    } else {
      success = await authProvider.register(_nameController.text.trim(), _emailController.text.trim(), _passwordController.text);
      if (success) {
        _showSweetAlert(isSuccess: true, title: 'Account Created!', text: 'Pendaftaran berhasil. Silakan Sign In.');
      } else {
        _showSweetAlert(isSuccess: false, title: 'Oops...', text: authProvider.errorMessage);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        // TAMBAHAN: Memaksa memunculkan tombol kembali ke WelcomeScreen
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const WelcomeScreen()),
              (route) => false,
            );
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Card(
              color: cardColor,
              elevation: isDark ? 0 : 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: isDark ? Colors.grey! : Colors.transparent)),
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Text(_isLoginMode ? 'Sign In' : 'Create Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textColor)),
                          const SizedBox(height: 8),
                          Text(_isLoginMode ? 'Please enter your details to sign in' : 'Sign up to start building your library', style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    if (!_isLoginMode) ...[
                      Text('Full Name', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameController,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          hintText: 'e.g. John Doe', hintStyle: const TextStyle(color: Colors.grey),
                          prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
                          filled: true, fillColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.grey! : Colors.grey)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _primaryColor, width: 2)),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    Text('Email Address', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'e.g. user@example.com', hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.mail_outline, color: Colors.grey),
                        filled: true, fillColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.grey! : Colors.grey)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _primaryColor, width: 2)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Password', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                        if (_isLoginMode) TextButton(onPressed: () {}, child: Text('Forgot password?', style: TextStyle(color: _primaryColor))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: '••••••••', hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                        filled: true, fillColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                        suffixIcon: IconButton(
                          icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                          onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.grey! : Colors.grey)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _primaryColor, width: 2)),
                      ),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity, height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: authProvider.isLoading ? null : _submitForm,
                        child: authProvider.isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(_isLoginMode ? 'Sign In' : 'Sign Up', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 8),
                                  Icon(_isLoginMode ? Icons.arrow_forward : Icons.person_add),
                                ],
                              ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_isLoginMode ? "Don't have an account?" : "Already have an account?", style: TextStyle(color: textColor)),
                        TextButton(
                          onPressed: () => setState(() => _isLoginMode = !_isLoginMode),
                          child: Text(_isLoginMode ? 'Create an account' : 'Sign in', style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}