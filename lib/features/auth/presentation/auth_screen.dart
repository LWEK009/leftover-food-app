import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/user_roles.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../home/presentation/home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isB2BRegister = false;
  bool _obscurePassword = true;

  // Controllers for Login
  final TextEditingController _loginPhoneController = TextEditingController();
  final TextEditingController _loginPasswordController = TextEditingController();

  // Controllers for signup
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // B2B specific controllers
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _registerOfCommerceController = TextEditingController();
  UserRole _selectedBusinessType = UserRole.bakery;
  final List<String> _selectedDietaryPrefs = [];

  final _loginFormKey = GlobalKey<FormState>();
  final _signupFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginPhoneController.dispose();
    _loginPasswordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _businessNameController.dispose();
    _registerOfCommerceController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_loginFormKey.currentState!.validate()) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;
    
    final success = await authProvider.login(
      phone: _loginPhoneController.text.trim(),
      password: _loginPasswordController.text,
    );
    
    if (!mounted) return;
    
    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.invalidCredentials),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleRegister() async {
    if (!_signupFormKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;

    bool success;
    if (_isB2BRegister) {
      success = await authProvider.signUpB2BUser(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        registerOfCommerce: _registerOfCommerceController.text.trim(),
        businessName: _businessNameController.text.trim(),
        businessType: _selectedBusinessType,
        password: _passwordController.text,
      );
    } else {
      success = await authProvider.signUpNormalUser(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        dietaryPreferences: _selectedDietaryPrefs,
      );
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.registerSuccess),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.phoneExists),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isRTL = localeProvider.locale.languageCode == 'ar';
    final authProvider = Provider.of<AuthProvider>(context);

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF004D2E), // Very dark green
                Color(0xFF006D44), // Deep emerald
                Color(0xFF0A2B1D), // Almost black green
              ],
            ),
          ),
          child: Stack(
            children: [
              // Abstract background elements
              Positioned(
                top: -150,
                right: -50,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                    boxShadow: [
                      BoxShadow(color: Colors.white.withValues(alpha: 0.1), blurRadius: 100),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: -100,
                left: -100,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0F9D58).withValues(alpha: 0.2),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF0F9D58).withValues(alpha: 0.2), blurRadius: 120),
                    ],
                  ),
                ),
              ),
              
              SafeArea(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Language Switcher top right
                            Align(
                              alignment: isRTL ? Alignment.topLeft : Alignment.topRight,
                              child: _buildLanguageDropdown(localeProvider),
                            ),
                            const SizedBox(height: 10),
                            
                            // Premium Header
                            Center(
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.3),
                                          blurRadius: 20,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: ClipOval(
                                      child: Image.asset(
                                        'assets/images/logo.png',
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, o, s) => const Icon(
                                          Icons.restaurant_menu,
                                          size: 50,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ).animate().scale(begin: const Offset(0.8, 0.8), duration: 600.ms, curve: Curves.easeOutBack),
                                  
                                  const SizedBox(height: 16),
                                  Text(
                                    l10n.appName,
                                    style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 1.2,
                                    ),
                                  ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideY(begin: 0.2),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.splashSubtitle,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ).animate().fadeIn(duration: 500.ms, delay: 300.ms),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),
                            
                            // Glassmorphism Card for Auth
                            ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                                  ),
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    children: [
                                      // Tab Bar inside the glass card
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        padding: const EdgeInsets.all(6),
                                        child: TabBar(
                                          controller: _tabController,
                                          indicator: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          labelColor: AppColors.primary,
                                          unselectedLabelColor: Colors.white70,
                                          dividerColor: Colors.transparent,
                                          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                          tabs: [
                                            Tab(text: l10n.login),
                                            Tab(text: l10n.register),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 32),
                                      
                                      // Form Content
                                      AnimatedSize(
                                        duration: const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                        child: authProvider.isLoading
                                            ? const SizedBox(
                                                height: 200,
                                                child: Center(
                                                  child: CircularProgressIndicator(color: Colors.white),
                                                ),
                                              )
                                            : AnimatedBuilder(
                                                animation: _tabController,
                                                builder: (context, child) {
                                                  if (_tabController.index == 0) {
                                                    return _buildLoginForm(l10n);
                                                  } else {
                                                    return _buildRegisterForm(l10n);
                                                  }
                                                },
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ).animate().fadeIn(duration: 800.ms, delay: 400.ms).slideY(begin: 0.1),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageDropdown(LocaleProvider localeProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: DropdownButton<String>(
        value: localeProvider.locale.languageCode,
        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
        dropdownColor: const Color(0xFF004D2E),
        underline: const SizedBox(),
        onChanged: (String? value) {
          if (value != null) {
            localeProvider.setLocale(Locale(value));
          }
        },
        items: const [
          DropdownMenuItem(value: 'ar', child: Text('العربية', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          DropdownMenuItem(value: 'fr', child: Text('Français', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          DropdownMenuItem(value: 'en', child: Text('English', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool isNumeric = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword && _obscurePassword,
      keyboardType: isNumeric ? TextInputType.phone : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: Colors.white70),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              )
            : null,
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white, width: 1.5),
        ),
        errorStyle: const TextStyle(color: Color(0xFFFFB4AB)),
      ),
      validator: validator,
    );
  }

  Widget _buildLoginForm(AppLocalizations l10n) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTextField(
            controller: _loginPhoneController,
            label: l10n.phone,
            icon: Icons.phone_android,
            isNumeric: true,
            validator: (value) => value == null || value.isEmpty ? l10n.emptyFields : null,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _loginPasswordController,
            label: l10n.password,
            icon: Icons.lock_outline,
            isPassword: true,
            validator: (value) => value == null || value.isEmpty ? l10n.emptyFields : null,
          ),
          const SizedBox(height: 32),
          _buildSubmitButton(l10n.login, _handleLogin),
        ].animate(interval: 50.ms).fadeIn(duration: 300.ms).slideY(begin: 0.1, duration: 300.ms),
      ),
    );
  }

  Widget _buildRegisterForm(AppLocalizations l10n) {
    return Form(
      key: _signupFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Segmented control to choose between normal User and B2B Business
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _isB2BRegister = false),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: !_isB2BRegister ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: !_isB2BRegister ? [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)] : null,
                      ),
                      child: Text(
                        l10n.buyerTab,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: !_isB2BRegister ? AppColors.primary : Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _isB2BRegister = true),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: _isB2BRegister ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: _isB2BRegister ? [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)] : null,
                      ),
                      child: Text(
                        l10n.b2bTab,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isB2BRegister ? AppColors.primary : Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _buildTextField(
            controller: _nameController,
            label: _isB2BRegister ? '${l10n.name} (Contact)' : l10n.name,
            icon: Icons.person_outline,
            validator: (value) => value == null || value.isEmpty ? l10n.emptyFields : null,
          ),
          const SizedBox(height: 16),

          _buildTextField(
            controller: _phoneController,
            label: l10n.phone,
            icon: Icons.phone_android,
            isNumeric: true,
            validator: (value) => value == null || value.isEmpty ? l10n.emptyFields : null,
          ),
          const SizedBox(height: 16),

          if (!_isB2BRegister) ...[
            _buildTextField(
              controller: _emailController,
              label: l10n.email,
              icon: Icons.email_outlined,
              validator: (value) {
                if (value == null || value.isEmpty) return l10n.emptyFields;
                if (!value.contains('@')) return 'Invalid Email';
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Dietary Preferences for normal users
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.restaurant_menu, color: Colors.white70, size: 20),
                      SizedBox(width: 8),
                      Text('Dietary Preferences', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['Halal', 'Vegan', 'Vegetarian', 'Gluten-Free', 'Nut-Free'].map((tag) {
                      final isSelected = _selectedDietaryPrefs.contains(tag);
                      return FilterChip(
                        label: Text(tag, style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) { _selectedDietaryPrefs.add(tag); } else { _selectedDietaryPrefs.remove(tag); }
                          });
                        },
                        selectedColor: AppColors.primary,
                        backgroundColor: Colors.black.withValues(alpha: 0.2),
                        checkmarkColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? AppColors.primary : Colors.white.withValues(alpha: 0.2))),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ] else ...[
            _buildTextField(
              controller: _businessNameController,
              label: l10n.businessName,
              icon: Icons.storefront,
              validator: (value) => value == null || value.isEmpty ? l10n.emptyFields : null,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _registerOfCommerceController,
              label: l10n.registerOfCommerce,
              icon: Icons.badge_outlined,
              validator: (value) => value == null || value.isEmpty ? l10n.emptyFields : null,
            ),
            const SizedBox(height: 16),
            
            // Custom Dropdown for Business Type
            DropdownButtonFormField<UserRole>(
              value: _selectedBusinessType,
              dropdownColor: const Color(0xFF006D44),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              decoration: InputDecoration(
                labelText: l10n.businessType,
                labelStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.category_outlined, color: Colors.white70),
                filled: true,
                fillColor: Colors.black.withValues(alpha: 0.15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                ),
              ),
              items: [
                DropdownMenuItem(value: UserRole.bakery, child: Text(l10n.bakery, style: const TextStyle(color: Colors.white))),
                DropdownMenuItem(value: UserRole.restaurant, child: Text(l10n.restaurant, style: const TextStyle(color: Colors.white))),
                DropdownMenuItem(value: UserRole.family, child: Text(l10n.family, style: const TextStyle(color: Colors.white))),
                DropdownMenuItem(value: UserRole.ngo, child: Text(l10n.ngo, style: const TextStyle(color: Colors.white))),
              ],
              onChanged: (UserRole? val) {
                if (val != null) setState(() => _selectedBusinessType = val);
              },
            ),
          ],
          const SizedBox(height: 16),

          _buildTextField(
            controller: _passwordController,
            label: l10n.password,
            icon: Icons.lock_outline,
            isPassword: true,
            validator: (value) {
              if (value == null || value.isEmpty) return l10n.emptyFields;
              if (value.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 32),

          _buildSubmitButton(l10n.register, _handleRegister),
        ].animate(interval: 40.ms).fadeIn(duration: 300.ms).slideY(begin: 0.05, duration: 300.ms),
      ),
    );
  }

  Widget _buildSubmitButton(String text, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.1),
        ),
      ),
    );
  }
}
