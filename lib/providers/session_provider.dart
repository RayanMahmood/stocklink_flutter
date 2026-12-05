import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

class SessionProvider extends ChangeNotifier {
  final AuthService _auth = AuthService();

  StreamSubscription<AppUser?>? _authSubscription;
  StreamSubscription<AppUser?>? _profileSubscription;

  AppUser? profile;
  AppUser? firebaseUser;

  bool loading = true;
  String? error;

  SessionProvider() {
    _authSubscription = _auth.authChanges().listen(
      (user) async {
        try {
          error = null;
          firebaseUser = user;

          _profileSubscription?.cancel();

          if (user == null) {
            profile = null;
            loading = false;
            notifyListeners();
          } else {
            // Subscribe to real-time profile updates (e.g. approval status changes by Admin)
            _profileSubscription = _auth.watchUserProfile(user.uid).listen(
              (updatedProfile) {
                profile = updatedProfile;
                loading = false;
                notifyListeners();
              },
              onError: (e) {
                error = e.toString();
                loading = false;
                notifyListeners();
              },
            );
          }
        } catch (e) {
          error = e.toString();
          profile = null;
          loading = false;
          notifyListeners();
        }
      },
      onError: (Object e) {
        error = e.toString();
        loading = false;
        notifyListeners();
      },
    );
  }

  // Sign in an existing user.
  Future<void> signIn(
    String email,
    String password,
  ) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      await _auth.signIn(email, password);
      final user = _auth.currentUser;
      firebaseUser = user;
      if (user != null) {
        profile = await _auth.loadProfile(user.uid);
      } else {
        profile = null;
      }
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // Register a new user with company logo & document photo uploads.
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
    required String role,
    required String businessName,
    required String phone,
    String companyDocumentUrl = '',
    String vehicleNumber = '',
    String vehicleModel = '',
    String vehicleDocumentUrl = '',
    XFile? companyLogoImage,
    XFile? shopImage,
    XFile? cnicFrontImage,
    XFile? cnicBackImage,
    XFile? drivingLicenseImage,
    XFile? vehicleImage,
    XFile? tradeLicenseImage,
    XFile? taxDocImage,
    XFile? secpDocImage,
    XFile? bankIbanImage,
    XFile? form29Image,
    XFile? pswWebocImage,
    XFile? fbrCertImage,
    XFile? vehicleRegImage,
  }) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      await _auth.register(
        email: email,
        password: password,
        displayName: displayName,
        role: role,
        businessName: businessName,
        phone: phone,
        companyDocumentUrl: companyDocumentUrl,
        vehicleNumber: vehicleNumber,
        vehicleModel: vehicleModel,
        vehicleDocumentUrl: vehicleDocumentUrl,
        companyLogoImage: companyLogoImage,
        shopImage: shopImage,
        cnicFrontImage: cnicFrontImage,
        cnicBackImage: cnicBackImage,
        drivingLicenseImage: drivingLicenseImage,
        vehicleImage: vehicleImage,
        tradeLicenseImage: tradeLicenseImage,
        taxDocImage: taxDocImage,
        secpDocImage: secpDocImage,
        bankIbanImage: bankIbanImage,
        form29Image: form29Image,
        pswWebocImage: pswWebocImage,
        fbrCertImage: fbrCertImage,
        vehicleRegImage: vehicleRegImage,
      );

      final user = _auth.currentUser;
      firebaseUser = user;

      if (user != null) {
        profile = await _auth.loadProfile(user.uid);
      } else {
        profile = null;
      }
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // Request a password reset.
  Future<void> resetPassword(String email) async {
    error = null;

    try {
      await _auth.sendPasswordReset(email);
    } catch (e) {
      error = e.toString();
      rethrow;
    }
  }

  // Reload the signed-in user's profile.
  Future<void> refreshProfile() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      firebaseUser = user;

      if (user == null) {
        profile = null;
      } else {
        profile = await _auth.loadProfile(user.uid);
      }
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // Update live user profile details including saved map location.
  Future<void> updateProfile({
    String? displayName,
    String? businessName,
    String? phone,
    String? city,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    if (firebaseUser == null) return;
    loading = true;
    notifyListeners();

    try {
      await _auth.updateUserProfile(
        uid: firebaseUser!.uid,
        displayName: displayName,
        businessName: businessName,
        phone: phone,
        city: city,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );
      profile = await _auth.loadProfile(firebaseUser!.uid);
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // Sign out the current user.
  Future<void> signOut() async {
    try {
      _profileSubscription?.cancel();
      await _auth.signOut();

      firebaseUser = null;
      profile = null;
      error = null;
    } finally {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    _auth.dispose();
    super.dispose();
  }
}
