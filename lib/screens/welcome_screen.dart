import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    final Color primaryColor = const Color(0xFF16439C);
    final Color bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF2F6FA); 
    final Color textColor = isDark ? Colors.white : const Color(0xFF1E293B);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.menu_book, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('LibraTrack', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: primaryColor)),
                      Text('Book Management System', style: TextStyle(fontSize: 10, color: isDark ? Colors.grey : Colors.grey)),
                    ],
                  ),
                ],
              ),
              
              const Spacer(),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE), 
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, color: Color(0xFF0284C7), size: 16),
                    SizedBox(width: 8),
                    Text('Aplikasi Manajemen Pribadi', style: TextStyle(color: Color(0xFF0284C7), fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Koleksi Terlacak,\nMembaca Lebih\nMudah.',
                style: TextStyle(
                  fontSize: 36, 
                  fontWeight: FontWeight.w900, 
                  color: textColor,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'LibraTrack adalah aplikasi pintar untuk meminimalisir buku yang tidak terlacak di rakmu. Dengan sistem pencatatan yang rapi dan analitik membaca, mari jaga koleksi bukumu bersama!',
                style: TextStyle(
                  fontSize: 15,
                  color: isDark ? Colors.grey : Colors.grey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen(initialLoginMode: false)));
                      },
                      child: const Text('Daftar Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                        foregroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: isDark ? Colors.transparent : Colors.grey!),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen(initialLoginMode: true)));
                      },
                      child: const Text('Masuk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                ],
              ),
              
              const Spacer(),

              Container(
                padding: const EdgeInsets.only(top: 24),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: isDark ? Colors.grey! : Colors.grey!)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatItem('100+', 'Buku Dikelola', primaryColor, textColor),
                    _buildStatItem('Aman', 'Data Cloud', primaryColor, textColor),
                    _buildStatItem('24/7', 'Akses Mudah', primaryColor, textColor),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, Color primary, Color text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: primary)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: text.withOpacity(0.6))),
      ],
    );
  }
}