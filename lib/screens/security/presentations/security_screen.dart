import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/providers/auth_provider.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/utils/responsive.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _isCurrentVisible = false;
  bool _isNewVisible = false;
  bool _isConfirmVisible = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final authProvider = context.read<AuthProvider>();
      
      // 1. Verify Current Password
      final isValid = await authProvider.verifyCurrentPassword(_currentPasswordController.text);
      if (!isValid) {
        throw Exception('The current password you entered is incorrect.');
      }

      // 2. Update to New Password
      await authProvider.updatePassword(_newPasswordController.text.trim());
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_outline, color: Colors.white),
                SizedBox(width: 12),
                Text('Password updated successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text(e.toString().replaceAll('Exception: ', ''))),
              ],
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'SECURITY CENTER',
          style: TextStyle(
            fontWeight: FontWeight.bold, 
            letterSpacing: 1.5,
            fontSize: 14,
            color: theme.textTheme.displayLarge?.color,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: theme.textTheme.displayLarge?.color),
      ),
      body: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isDesktop ? 600 : double.infinity),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                physics: const BouncingScrollPhysics(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderCard(context),
                      const SizedBox(height: 32),
                      Text(
                        'Password Management',
                        style: TextStyle(
                          fontSize: 18, 
                          fontWeight: FontWeight.w800,
                          color: theme.textTheme.displayLarge?.color,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your new password must be different from previous used passwords.',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppTheme.darkTextSecondary : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildCurrentPasswordField(context),
                      const SizedBox(height: 20),
                      _buildNewPasswordField(context),
                      const SizedBox(height: 20),
                      _buildConfirmPasswordField(context),
                      const SizedBox(height: 40),
                      _buildUpdateButton(context),
                      const SizedBox(height: 40),
                      _buildSecurityRequirements(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(color: AppTheme.accentColor),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: isDark ? [] : [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.verified_user_rounded, size: 32, color: AppTheme.accentColor),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy Shield',
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 17,
                    color: theme.textTheme.displayLarge?.color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Keep your account secure by updating your password regularly.',
                  style: TextStyle(
                    color: isDark ? AppTheme.darkTextSecondary : Colors.grey.shade600, 
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPasswordField(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: _currentPasswordController,
      obscureText: !_isCurrentVisible,
      style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontSize: 15),
      decoration: InputDecoration(
        labelText: 'Current Password',
        hintText: 'Enter your existing password',
        prefixIcon: const Icon(Icons.lock_open_rounded, color: AppTheme.accentColor),
        suffixIcon: IconButton(
          icon: Icon(
            _isCurrentVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
            color: Colors.grey,
            size: 20,
          ),
          onPressed: () => setState(() => _isCurrentVisible = !_isCurrentVisible),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please enter your current password';
        return null;
      },
    );
  }

  Widget _buildNewPasswordField(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: _newPasswordController,
      obscureText: !_isNewVisible,
      style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontSize: 15),
      decoration: InputDecoration(
        labelText: 'New Password',
        hintText: 'Create a strong password',
        prefixIcon: const Icon(Icons.vpn_key_rounded, color: AppTheme.accentColor),
        suffixIcon: IconButton(
          icon: Icon(
            _isNewVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
            color: Colors.grey,
            size: 20,
          ),
          onPressed: () => setState(() => _isNewVisible = !_isNewVisible),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please enter a new password';
        if (value.length < 8) return 'Password must be at least 8 characters';
        if (!RegExp(r'^(?=.*[A-Z])(?=.*[0-9])').hasMatch(value)) {
          return 'Must contain 1 uppercase and 1 number';
        }
        return null;
      },
    );
  }

  Widget _buildConfirmPasswordField(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: !_isConfirmVisible,
      style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontSize: 15),
      decoration: InputDecoration(
        labelText: 'Confirm Password',
        hintText: 'Repeat your new password',
        prefixIcon: const Icon(Icons.security_rounded, color: AppTheme.accentColor),
        suffixIcon: IconButton(
          icon: Icon(
            _isConfirmVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
            color: Colors.grey,
            size: 20,
          ),
          onPressed: () => setState(() => _isConfirmVisible = !_isConfirmVisible),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please confirm your password';
        if (value != _newPasswordController.text) return 'Passwords do not match';
        return null;
      },
    );
  }

  Widget _buildUpdateButton(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _updatePassword,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 60),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
            : const Text(
                'UPDATE PASSWORD', 
                style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, fontSize: 14)
              ),
      ),
    );
  }

  Widget _buildSecurityRequirements(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark ? Colors.white.withOpacity(0.03) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Security Requirements',
            style: TextStyle(
              color: AppTheme.accentColor, 
              fontWeight: FontWeight.w800, 
              fontSize: 12, 
              letterSpacing: 1.0
            ),
          ),
          const SizedBox(height: 16),
          _buildReqItem(context, 'Minimum 8 characters long'),
          _buildReqItem(context, 'At least one uppercase letter (A-Z)'),
          _buildReqItem(context, 'At least one numerical digit (0-9)'),
          _buildReqItem(context, 'Matches the confirmation field'),
        ],
      ),
    );
  }

  Widget _buildReqItem(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline_rounded, size: 16, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text, 
              style: TextStyle(
                fontSize: 13, 
                color: Theme.of(context).brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey.shade700,
              )
            )
          ),
        ],
      ),
    );
  }
}
