import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import 'location_picker_screen.dart';
import '../../models/location_result.dart';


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

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userName);

    if (widget.userRole == UserRole.wholesaler) {
      _emailController =
          TextEditingController(text: 'sales@apexelectronics.com');
      _phoneController = TextEditingController(text: '+92 321 9876543');
      _addressController =
          TextEditingController(text: 'Depot #12, Wholesale Market, Lahore');
    } else if (widget.userRole == UserRole.company) {
      _emailController =
          TextEditingController(text: 'support@nationalhardware.com');
      _phoneController = TextEditingController(text: '+92 300 1234567');
      _addressController = TextEditingController(
          text: 'Plot 45, Sector I-9 Industrial Area, Islamabad');
    } else if (widget.userRole == UserRole.transporter) {
      _emailController = TextEditingController(text: 'fleet@expresstech.com');
      _phoneController = TextEditingController(text: '+92 333 7778899');
      _addressController =
          TextEditingController(text: 'Commercial Logistics Depot, Lahore');
    } else {
      _emailController = TextEditingController(text: 'tariq@apexstore.com');
      _phoneController = TextEditingController(text: '+92 301 5554321');
      _addressController = TextEditingController(
          text: 'Apex Tech Plaza, Sector F-10, Islamabad');
    }

    _vehiclePlateController =
        TextEditingController(text: 'ABC-1234 (Isuzu 3-Ton Truck)');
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
          initialAddress: _addressController.text,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _addressController.text = result.address;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selected location from Google Map: ${result.address}'),
          backgroundColor: AppTheme.success,
        ),
      );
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
              // Avatar Photo Picker & Profile Health Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: AppTheme.cardDecoration(borderRadius: 22),
                child: Column(
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 44,
                            backgroundColor:
                                isTransporter ? AppTheme.purple : AppTheme.blue,
                            child: Icon(
                              isTransporter
                                  ? Icons.person_rounded
                                  : (widget.userRole == UserRole.wholesaler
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
              const SizedBox(height: 20),

              const Text(
                'Personal & Business Details',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy),
              ),
              const SizedBox(height: 12),

              _buildFieldLabel(_getBusinessNameLabel()),
              TextField(
                controller: _nameController,
                decoration: AppTheme.inputDecoration(
                  hintText: 'Enter name',
                  prefixIcon: const Icon(Icons.storefront_outlined,
                      color: AppTheme.textMuted),
                ),
              ),
              const SizedBox(height: 14),

              _buildFieldLabel('Email Address'),
              TextField(
                controller: _emailController,
                decoration: AppTheme.inputDecoration(
                  hintText: 'Enter email',
                  prefixIcon: const Icon(Icons.email_outlined,
                      color: AppTheme.textMuted),
                ),
              ),
              const SizedBox(height: 14),

              _buildFieldLabel('Contact Phone Number'),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: AppTheme.inputDecoration(
                  hintText: '+92 300 1234567',
                  prefixIcon: const Icon(Icons.phone_outlined,
                      color: AppTheme.textMuted),
                ),
              ),
              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildFieldLabel(_getLocationLabel()),
                  TextButton.icon(
                    onPressed: _pickLocationFromMap,
                    icon: const Icon(Icons.map_rounded, size: 16, color: AppTheme.blue),
                    label: const Text('Pick on Map 🗺️', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.blue)),
                  ),
                ],
              ),
              TextField(
                controller: _addressController,
                decoration: AppTheme.inputDecoration(
                  hintText: 'Enter location address',
                  prefixIcon: const Icon(Icons.location_on_outlined,
                      color: AppTheme.textMuted),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.my_location_rounded, color: AppTheme.blue),
                    tooltip: 'Select on Google Maps',
                    onPressed: _pickLocationFromMap,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              if (isTransporter) ...[
                _buildFieldLabel('Vehicle Model & Registration Plate'),
                TextField(
                  controller: _vehiclePlateController,
                  decoration: AppTheme.inputDecoration(
                    hintText: 'ABC-1234 (Isuzu 3-Ton Truck)',
                    prefixIcon: const Icon(Icons.local_shipping_outlined,
                        color: AppTheme.textMuted),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              _buildFieldLabel('Update Password (Optional)'),
              TextField(
                controller: _newPasswordController,
                obscureText: true,
                decoration: AppTheme.inputDecoration(
                  hintText: 'Leave blank to keep current password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded,
                      color: AppTheme.textMuted),
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.blue,
                  minimumSize: const Size.fromHeight(50),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Profile & Business Details Updated Successfully!'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                  if (widget.onBack != null) {
                    widget.onBack!();
                  }
                },
                icon: const Icon(Icons.save_rounded),
                label: const Text('Save Profile Updates',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
