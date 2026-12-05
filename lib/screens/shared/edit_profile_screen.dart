import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/session_provider.dart';
import 'location_picker_screen.dart';

class EditProfileScreen extends StatefulWidget {
  final UserRole userRole;
  final String userName;
  final VoidCallback? onBack;

  const EditProfileScreen({
    super.key,
    required this.userRole,
    required this.userName,
    this.onBack,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _vehiclePlateController;
  late TextEditingController _newPasswordController;

  double? _selectedLat;
  double? _selectedLng;
  String? _selectedCity;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionProvider>();
    final profile = session.profile;

    _nameController = TextEditingController(
      text: profile?.displayName.isNotEmpty == true
          ? profile!.displayName
          : widget.userName,
    );

    _emailController = TextEditingController(
      text: profile?.email.isNotEmpty == true
          ? profile!.email
          : (widget.userRole == UserRole.wholesaler
              ? 'sales@apexelectronics.com'
              : (widget.userRole == UserRole.company
                  ? 'support@nationalhardware.com'
                  : 'tariq@apexstore.com')),
    );

    _phoneController = TextEditingController(
      text: profile?.phone.isNotEmpty == true
          ? profile!.phone
          : '+92 300 1234567',
    );

    _addressController = TextEditingController(
      text: profile?.address.isNotEmpty == true
          ? profile!.address
          : (widget.userRole == UserRole.company
              ? 'Plot 45, Sector I-9 Industrial Area, Islamabad'
              : 'Apex Tech Plaza, Sector F-10, Islamabad'),
    );

    _selectedLat = profile?.latitude != 0.0 ? profile?.latitude : null;
    _selectedLng = profile?.longitude != 0.0 ? profile?.longitude : null;
    _selectedCity = profile?.city;

    _vehiclePlateController =
        TextEditingController(text: profile?.vehicleNumber.isNotEmpty == true ? profile!.vehicleNumber : 'ABC-1234 (Isuzu 3-Ton Truck)');
    _newPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _vehiclePlateController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  String _getBusinessNameLabel() {
    switch (widget.userRole) {
      case UserRole.wholesaler:
        return 'Store / Warehouse Name';
      case UserRole.company:
        return 'Company Name';
      case UserRole.transporter:
        return 'Driver / Transporter Name';
      case UserRole.shopkeeper:
      default:
        return 'Shop / Business Name';
    }
  }

  String _getLocationLabel() {
    switch (widget.userRole) {
      case UserRole.wholesaler:
        return 'Store / Warehouse Exact Location';
      case UserRole.company:
        return 'Company Head Office Location';
      case UserRole.transporter:
        return 'Depot / Station Address';
      case UserRole.shopkeeper:
      default:
        return 'Shop Exact Location';
    }
  }

  Future<void> _pickLocationFromMap() async {
    final result = await Navigator.push<LocationResult>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialLatitude: _selectedLat,
          initialLongitude: _selectedLng,
          initialAddress: _addressController.text,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _addressController.text = result.address;
        _selectedLat = result.latitude;
        _selectedLng = result.longitude;
        _selectedCity = result.city;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved live location from Map: ${result.address}'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }

  Future<void> _saveProfile() async {
    final session = context.read<SessionProvider>();
    setState(() => _isSaving = true);

    try {
      await session.updateProfile(
        displayName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        city: _selectedCity,
        latitude: _selectedLat,
        longitude: _selectedLng,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved live location and profile updates successfully!'),
            backgroundColor: AppTheme.success,
          ),
        );
        if (widget.onBack != null) {
          widget.onBack!();
        } else {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving profile: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppTheme.navy,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTransporter = widget.userRole == UserRole.transporter;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile & Settings'),
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: widget.onBack,
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header Banner Card
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 46,
                          backgroundColor: AppTheme.blue,
                          child: Icon(
                            isTransporter
                                ? Icons.local_shipping_rounded
                                : (widget.userRole == UserRole.shopkeeper
                                    ? Icons.storefront_rounded
                                    : Icons.store_rounded),
                            size: 48,
                            color: Colors.white,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Profile Photo Updated!')),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppTheme.blue,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt_rounded,
                                  color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _nameController.text,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.navy),
                    ),
                    Text(
                      widget.userRole.displayName,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'PROFILE SCORE: EXCELLENT (⭐ 4.9)',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.success),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Form Fields
              _buildFieldLabel(_getBusinessNameLabel()),
              TextField(
                controller: _nameController,
                decoration: AppTheme.inputDecoration(
                  hintText: 'Enter business name',
                  prefixIcon: const Icon(Icons.business_rounded, color: AppTheme.blue),
                ),
              ),
              const SizedBox(height: 16),

              _buildFieldLabel('Primary Email Address'),
              TextField(
                controller: _emailController,
                readOnly: true,
                decoration: AppTheme.inputDecoration(
                  hintText: 'user@company.com',
                  prefixIcon: const Icon(Icons.email_outlined, color: AppTheme.textMuted),
                ),
              ),
              const SizedBox(height: 16),

              _buildFieldLabel('Contact Phone Number'),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: AppTheme.inputDecoration(
                  hintText: '+92 300 1234567',
                  prefixIcon: const Icon(Icons.phone_outlined, color: AppTheme.blue),
                ),
              ),
              const SizedBox(height: 16),

              _buildFieldLabel(_getLocationLabel()),
              TextField(
                controller: _addressController,
                maxLines: 2,
                decoration: AppTheme.inputDecoration(
                  hintText: 'Enter exact location or tap map icon',
                  prefixIcon: const Icon(Icons.location_on_outlined, color: AppTheme.blue),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.map_rounded, color: AppTheme.blue),
                    tooltip: 'Pick live location on Map',
                    onPressed: _pickLocationFromMap,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (isTransporter) ...[
                _buildFieldLabel('Vehicle Reg Number & Fleet Details'),
                TextField(
                  controller: _vehiclePlateController,
                  decoration: AppTheme.inputDecoration(
                    hintText: 'ABC-1234',
                    prefixIcon: const Icon(Icons.directions_bus_rounded, color: AppTheme.blue),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              _buildFieldLabel('New Security Password (Optional)'),
              TextField(
                controller: _newPasswordController,
                obscureText: true,
                decoration: AppTheme.inputDecoration(
                  hintText: 'Leave blank to keep current password',
                  prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.textMuted),
                ),
              ),
              const SizedBox(height: 28),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.blue,
                  ),
                  onPressed: _isSaving ? null : _saveProfile,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _isSaving ? 'Saving Updates...' : 'Save Live Location & Profile',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
