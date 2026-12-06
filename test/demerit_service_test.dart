import 'package:flutter_test/flutter_test.dart';
import 'package:stocklink/models/app_user.dart';
import 'package:stocklink/models/b2b_models.dart';
import 'package:stocklink/models/demerit_log.dart';
import 'package:stocklink/services/demerit_service.dart';

void main() {
  group('StockLink Demerit Point System Unit Tests', () {
    test('DemeritRules & Threshold Constants', () {
      expect(DemeritService.banThreshold, equals(5));
      expect(DemeritService.consecutiveRefusalsThreshold, equals(3));
    });

    test('DemeritLog model serialization and deserialization', () {
      final now = DateTime.now();
      final log = DemeritLog(
        id: 'log_001',
        userId: 'user_sup_99',
        userName: 'Al-Madina Hardware Depot',
        userRole: 'company',
        pointsDelta: 1,
        previousPoints: 4,
        newPoints: 5,
        reason: 'Approved Return RET-1092 (+1 Demerit Point)',
        violationType: DemeritViolationType.disputeApproved,
        orderId: 'ORD-89A12',
        issuedBy: 'ADMIN',
        createdAt: now,
      );

      final map = log.toMap();
      expect(map['userId'], equals('user_sup_99'));
      expect(map['userName'], equals('Al-Madina Hardware Depot'));
      expect(map['pointsDelta'], equals(1));
      expect(map['previousPoints'], equals(4));
      expect(map['newPoints'], equals(5));
      expect(map['violationType'], equals('DISPUTE_APPROVED'));
      expect(map['orderId'], equals('ORD-89A12'));

      final reconstructed = DemeritLog.fromMap('log_001', map);
      expect(reconstructed.id, equals('log_001'));
      expect(reconstructed.userId, equals('user_sup_99'));
      expect(reconstructed.newPoints, equals(5));
      expect(reconstructed.violationType, equals(DemeritViolationType.disputeApproved));
    });

    test('AppUser demerit risk calculations & status getters', () {
      const goodUser = AppUser(
        uid: 'u1',
        email: 'good@stocklink.com',
        displayName: 'Good Trader',
        role: 'company',
        approvalStatus: 'approved',
        demeritPoints: 0,
      );

      const moderateRiskUser = AppUser(
        uid: 'u2',
        email: 'moderate@stocklink.com',
        displayName: 'Moderate Trader',
        role: 'wholesaler',
        approvalStatus: 'approved',
        demeritPoints: 3,
      );

      const warningUser = AppUser(
        uid: 'u3',
        email: 'warning@stocklink.com',
        displayName: 'High Risk Trader',
        role: 'wholesaler',
        approvalStatus: 'approved',
        demeritPoints: 5,
      );

      const bannedUser = AppUser(
        uid: 'u4',
        email: 'banned@stocklink.com',
        displayName: 'Banned Trader',
        role: 'transporter',
        approvalStatus: 'banned',
        demeritPoints: 6,
      );

      expect(goodUser.isBanEligible, isFalse);
      expect(goodUser.demeritRiskLevel, equals('GOOD STANDING'));

      expect(moderateRiskUser.isBanEligible, isFalse);
      expect(moderateRiskUser.demeritRiskLevel, equals('MODERATE RISK'));

      expect(warningUser.isBanEligible, isTrue);
      expect(warningUser.demeritRiskLevel, equals('CRITICAL (BAN WARNING)'));

      expect(bannedUser.isBanned, isTrue);
      expect(bannedUser.demeritRiskLevel, equals('BANNED'));
    });

    test('BusinessEntity ban eligibility threshold logic', () {
      final activeEntity = BusinessEntity(
        id: 'e1',
        name: 'Apex Wholesalers',
        role: UserRole.wholesaler,
        email: 'apex@test.com',
        monthlyDemeritPoints: 2,
        consecutiveRefusals: 1,
      );

      final demeritBannable = BusinessEntity(
        id: 'e2',
        name: 'Global Electronics',
        role: UserRole.wholesaler,
        email: 'global@test.com',
        monthlyDemeritPoints: 5,
        consecutiveRefusals: 0,
      );

      final refusalBannable = BusinessEntity(
        id: 'e3',
        name: 'Problem Store',
        role: UserRole.shopkeeper,
        email: 'problem@test.com',
        monthlyDemeritPoints: 1,
        consecutiveRefusals: 3,
      );

      expect(activeEntity.isBanEligible, isFalse);
      expect(demeritBannable.isBanEligible, isTrue);
      expect(refusalBannable.isBanEligible, isTrue);
    });

    test('DemeritViolationType enum conversion', () {
      expect(DemeritViolationType.disputeApproved.code, equals('DISPUTE_APPROVED'));
      expect(DemeritViolationType.lateDelivery.code, equals('LATE_DELIVERY'));
      expect(DemeritViolationType.counterfeitProduct.code, equals('COUNTERFEIT_PRODUCT'));
      expect(DemeritViolationType.orderCancellation.code, equals('ORDER_CANCELLATION'));
      expect(DemeritViolationType.manualAdjustment.code, equals('MANUAL_ADJUSTMENT'));

      expect(DemeritViolationTypeExtension.fromCode('LATE_DELIVERY'), equals(DemeritViolationType.lateDelivery));
      expect(DemeritViolationTypeExtension.fromCode('DISPUTE_APPROVED'), equals(DemeritViolationType.disputeApproved));
      expect(DemeritViolationTypeExtension.fromCode('UNKNOWN'), equals(DemeritViolationType.manualAdjustment));
    });
  });
}
