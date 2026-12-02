import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'admin@buildtrack.in');
  final _passwordController = TextEditingController(text: 'admin123');
  bool _obscurePassword = true;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
    }
  }

  void _fillCredentials(String email, String password) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = password;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 850;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is Unauthenticated && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.dangerRed,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 900 : 460,
                  ),
                  child: Card(
                    elevation: 4,
                    shadowColor: Colors.black.withValues(alpha: 0.05),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: isDesktop
                        ? Row(
                            children: [
                              // Left Branding Banner (for Desktop)
                              Expanded(
                                flex: 5,
                                child: Container(
                                  color: AppColors.primaryNavy,
                                  padding: const EdgeInsets.all(40),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Image.asset(
                                        'assets/images/Logo (2).png',
                                        width: 64,
                                        height: 64,
                                        errorBuilder: (_, _, _) => Container(
                                          width: 64,
                                          height: 64,
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryBlue,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(Icons.business, color: Colors.white, size: 36),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      const Text(
                                        'BuildTrack',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Manage Projects. Track Every Rupee.',
                                        style: TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 32),
                                      _featureItem(Icons.verified, 'Integrated Construction Cost & Profit Tracking (15%)'),
                                      const SizedBox(height: 12),
                                      _featureItem(Icons.account_balance_wallet, 'Audited Supervisor Ledger & Advance Management'),
                                      const SizedBox(height: 12),
                                      _featureItem(Icons.architecture, 'Separate Planning & Design Cost Isolation'),
                                      const SizedBox(height: 12),
                                      _featureItem(Icons.security, 'PostgreSQL Database & Row Level Security (RLS)'),
                                    ],
                                  ),
                                ),
                              ),
                              // Right Form
                              Expanded(
                                flex: 6,
                                child: Padding(
                                  padding: const EdgeInsets.all(40),
                                  child: _buildForm(isLoading),
                                ),
                              ),
                            ],
                          )
                        : Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Center(
                                  child: Image.asset(
                                    'assets/images/Logo (2).png',
                                    width: 56,
                                    height: 56,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryNavy,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.business, color: Colors.white, size: 32),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'BuildTrack',
                                  style: TextStyle(
                                    color: AppColors.primaryNavy,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  'Manage Projects. Track Every Rupee.',
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                _buildForm(isLoading),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _featureItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.growthGreen, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 13, height: 1.3),
          ),
        ),
      ],
    );
  }

  Widget _buildForm(bool isLoading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Sign In',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.mainText,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Enter your credentials to access the workspace',
            style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 24),

          // Email
          const Text(
            'Email Address',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.mainText),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'name@buildtrack.in',
              prefixIcon: Icon(Icons.email_outlined, size: 20),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Please enter your email';
              if (!v.contains('@')) return 'Enter a valid email address';
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Password
          const Text(
            'Password',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.mainText),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              hintText: '••••••••',
              prefixIcon: const Icon(Icons.lock_outline, size: 20),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.secondaryText,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter your password';
              if (v.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 24),

          // Submit Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : _submit,
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : const Text(
                      'Sign In to BuildTrack',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
            ),
          ),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),

          // Quick Demo Credentials Selector
          const Text(
            'Quick Demo Accounts (1-Click Switch):',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.admin_panel_settings, size: 16, color: AppColors.primaryNavy),
                label: const Text('Admin (Ramesh Sharma)', style: TextStyle(fontSize: 12)),
                onPressed: () => _fillCredentials('admin@buildtrack.in', 'admin123'),
              ),
              ActionChip(
                avatar: const Icon(Icons.engineering, size: 16, color: AppColors.primaryBlue),
                label: const Text('Supervisor 1 (Vikas Patel)', style: TextStyle(fontSize: 12)),
                onPressed: () => _fillCredentials('supervisor1@buildtrack.in', 'supervisor123'),
              ),
              ActionChip(
                avatar: const Icon(Icons.construction, size: 16, color: AppColors.warningOrange),
                label: const Text('Supervisor 2 (Arjun Verma)', style: TextStyle(fontSize: 12)),
                onPressed: () => _fillCredentials('supervisor2@buildtrack.in', 'supervisor123'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
