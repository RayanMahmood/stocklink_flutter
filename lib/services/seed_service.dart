import 'package:flutter/foundation.dart';

class SeedService {
  static final SeedService _instance = SeedService._internal();
  factory SeedService() => _instance;
  SeedService._internal();

  /// No-op: Do not auto-seed or clear real Firestore products or user collections.
  Future<void> seedTechMarketplaceIfEmpty() async {
    debugPrint('SeedService: No automatic demo product seeding.');
  }
}
