import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/providers/auth_provider.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotel_booking/utils/responsive.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  bool _isSaving = false;
  File? _imageFile;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final user = auth.appUser;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _emailController = TextEditingController(text: auth.user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    final user = context.read<AuthProvider>().appUser;
    final initialName = user?.fullName ?? '';
    return _nameController.text.trim() != initialName || _imageFile != null;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1000,
      );
      if (pickedFile != null) {
        setState(() => _imageFile = File(pickedFile.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to pick image. Please try again.')),
        );
      }
    }
  }

  void _showImageSourceActionSheet(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Profile Photo', 
                style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold,
                  color: theme.textTheme.displayLarge?.color,
                )
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Icon(Icons.photo_library_rounded, color: theme.brightness == Brightness.dark ? AppTheme.accentColor : Colors.black87),
                title: Text('Choose from Gallery', style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt_rounded, color: theme.brightness == Brightness.dark ? AppTheme.accentColor : Colors.black87),
                title: Text('Take a Photo', style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.user!;
      String? profileUrl = authProvider.appUser?.profileUrl;

      // 1. Upload avatar if changed
      if (_imageFile != null) {
        final fileName = 'avatars/${user.id}_${DateTime.now().millisecondsSinceEpoch}.png';
        
        await Supabase.instance.client.storage
            .from('avatars')
            .upload(fileName, _imageFile!, fileOptions: const FileOptions(upsert: true));

        profileUrl = Supabase.instance.client.storage.from('avatars').getPublicUrl(fileName);
      }

      // 2. Update users table (using 'name' column as per model)
      final updateData = {
        'name': _nameController.text.trim(),
        'profile_url': profileUrl,
      };

      await Supabase.instance.client
          .from('users')
          .update(updateData)
          .eq('auth_id', user.id);

      // 3. Reload user profile
      await authProvider.loadUserProfile(user.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your profile has been updated successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Update profile error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Update failed: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.appUser;
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: theme.colorScheme.background,
          appBar: AppBar(
            title: Text(
              'EDIT PROFILE',
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold, 
                letterSpacing: 1.2,
                color: theme.textTheme.displayLarge?.color,
              )
            ),
            centerTitle: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            iconTheme: IconThemeData(color: theme.textTheme.displayLarge?.color),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isDesktop ? 600 : double.infinity),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                physics: const BouncingScrollPhysics(),
                child: Form(
                  key: _formKey,
                  onChanged: () => setState(() {}),
                  child: Column(
                    children: [
                      _buildAvatarPicker(user?.profileUrl),
                      const SizedBox(height: 48),
                      _buildTextField(
                        context: context,
                        controller: _nameController,
                        label: 'Full Name',
                        icon: Icons.person_outline_rounded,
                        validator: (val) => (val == null || val.trim().isEmpty) ? 'Please enter your name' : null,
                      ),
                      const SizedBox(height: 24),
                      _buildTextField(
                        context: context,
                        controller: _emailController,
                        label: 'Email Address',
                        icon: Icons.email_outlined,
                        readOnly: true,
                      ),
                      const SizedBox(height: 48),
                      _buildSaveButton(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_isSaving)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
      ],
    );
  }

  Widget _buildAvatarPicker(String? profileUrl) {
    final theme = Theme.of(context);
    ImageProvider? imageProvider;
    if (_imageFile != null) {
      imageProvider = FileImage(_imageFile!);
    } else if (profileUrl != null && profileUrl.isNotEmpty) {
      imageProvider = CachedNetworkImageProvider(profileUrl);
    }

    return Center(
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: theme.cardColor, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: CircleAvatar(
                key: ValueKey(imageProvider),
                radius: 60,
                backgroundColor: theme.dividerColor.withOpacity(0.1),
                backgroundImage: imageProvider,
                child: imageProvider == null
                    ? Icon(Icons.person, size: 60, color: theme.brightness == Brightness.dark ? Colors.white24 : Colors.grey)
                    : null,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () => _showImageSourceActionSheet(context),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: AppTheme.accentColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool readOnly = false,
    String? Function(String?)? validator,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: theme.brightness == Brightness.dark 
                ? AppTheme.accentColor 
                : Colors.grey.shade500,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: controller,
          validator: validator,
          readOnly: readOnly,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: readOnly 
                ? (theme.brightness == Brightness.dark ? Colors.white38 : Colors.grey) 
                : theme.textTheme.bodyLarge?.color,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppTheme.accentColor),
            filled: true,
            fillColor: readOnly 
                ? (theme.brightness == Brightness.dark ? Colors.white.withOpacity(0.05) : Colors.grey[100]) 
                : theme.cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppTheme.accentColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    final theme = Theme.of(context);
    final bool canSave = _hasChanges && !_isSaving;

    return ElevatedButton(
      onPressed: canSave ? _saveProfile : null,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor,
        foregroundColor: Colors.white,
        disabledBackgroundColor: theme.brightness == Brightness.dark ? Colors.white.withOpacity(0.05) : Colors.grey[300],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
      child: const Text(
        'SAVE CHANGES',
        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    );
  }
}
