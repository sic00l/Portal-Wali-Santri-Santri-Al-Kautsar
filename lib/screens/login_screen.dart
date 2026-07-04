import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../lib/providers/app_state.dart';
import '../../lib/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  
  String _selectedRole = 'wali'; // default role
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final appState = Provider.of<AppState>(context, listen: false);
    final success = await appState.login(
      _usernameController.text.trim(),
      _passwordController.text,
      _selectedRole,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      if (success) {
        // Navigasi ke main dashboard
        Navigator.of(context).pushReplacementNamed('/dashboard');
      } else {
        setState(() {
          _errorMessage = 'Username atau Password salah (minimal 6 karakter)';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            width: size.width,
            height: size.height,
            decoration: BoxDecoration(
              gradient: isDark 
                ? const LinearGradient(
                    colors: [Color(0xFF030A18), Color(0xFF0C1D3A)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : const LinearGradient(
                    colors: [Color(0xFFE2EAF8), Color(0xFFF4F6F9)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
            ),
          ),
          
          // Outer decorative gold orb
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryGold.withOpacity(isDark ? 0.08 : 0.15),
                restoreBounds: true,
              ),
            ),
          ),
          
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryBlue.withOpacity(isDark ? 0.15 : 0.08),
              ),
            ),
          ),
          
          // Main Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Elegant Logo Header
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? AppColors.cardDark : Colors.white,
                        border: Border.all(color: AppColors.primaryGold, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryGold.withOpacity(isDark ? 0.3 : 0.2),
                            blurRadius: 16,
                            spreadRadius: 2,
                          )
                        ]
                      ),
                      child: Icon(
                        Icons.menu_book_outlined,
                        size: 52,
                        color: isDark ? AppColors.glowGold : AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'AL-KAUTSAR',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        letterSpacing: 3,
                        color: isDark ? AppColors.primaryGold : AppColors.primaryBlue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Islamic Boarding School',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        letterSpacing: 1.2,
                        color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 40),
                    
                    // Auth Container
                    Container(
                      width: double.infinity,
                      decoration: AppTheme.glassDecoration(context: context),
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Masuk Akun',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Silakan masuk untuk mengakses portal santri',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 24),
                            
                            // Role Selector Segmented Control
                            Row(
                              children: [
                                Expanded(
                                  child: _buildRoleButton('wali', 'Wali Santri', Icons.family_restroom),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildRoleButton('santri', 'Santri', Icons.person_pin),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            
                            // Input Username
                            TextFormField(
                              controller: _usernameController,
                              style: TextStyle(color: isDark ? Colors.white : AppColors.textDark),
                              decoration: const InputDecoration(
                                labelText: 'Nama Pengguna',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Nama pengguna wajib diisi';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            
                            // Input Password
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              style: TextStyle(color: isDark ? Colors.white : AppColors.textDark),
                              decoration: InputDecoration(
                                labelText: 'Kata Sandi',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Kata sandi wajib diisi';
                                }
                                if (value.length < 6) {
                                  return 'Kata sandi minimal 6 karakter';
                                }
                                return null;
                              },
                            ),
                            
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.danger.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.danger.withOpacity(0.3)),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(color: AppColors.danger, fontSize: 13),
                                ),
                              ),
                            ],
                            
                            const SizedBox(height: 24),
                            
                            // Submit Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  elevation: 4,
                                  shadowColor: isDark 
                                    ? AppColors.primaryGold.withOpacity(0.2)
                                    : AppColors.primaryBlue.withOpacity(0.2),
                                ),
                                child: _isLoading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [
                                        Text('Masuk Ke Portal'),
                                        SizedBox(width: 8),
                                        Icon(Icons.arrow_forward, size: 18),
                                      ],
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'v1.0.0 © 2026 Ponpes Al-Kautsar',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleButton(String role, String label, IconData icon) {
    final isSelected = _selectedRole == role;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return InkWell(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.primaryGold : AppColors.primaryBlue)
              : (isDark ? AppColors.cardDark.withOpacity(0.5) : Colors.grey.shade100),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppColors.primaryGold : AppColors.primaryBlue)
                : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade300),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? (isDark ? AppColors.backgroundDark : Colors.white)
                  : (isDark ? AppColors.textMutedLight : AppColors.textMuted),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? (isDark ? AppColors.backgroundDark : Colors.white)
                    : (isDark ? AppColors.textMutedLight : AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
