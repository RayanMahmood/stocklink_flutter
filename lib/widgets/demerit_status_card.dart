import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../theme/app_theme.dart';

/// Demerit Points Status & Account Ban Warning Card
/// Displays live user demerit points, risk classification, and suspension warning banners
/// across Shopkeeper, Wholesaler, Company, and Transporter dashboards and profiles.
class DemeritStatusCard extends StatelessWidget {
  final AppUser user;
  final bool compact;

  const DemeritStatusCard({
    super.key,
    required this.user,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final points = user.demeritPoints;
    final isBanned = user.isBanned;
    final isCritical = points >= 5 || isBanned;
    final isWarning = points >= 1 && points < 5;

    final cardBg = isCritical
        ? const Color(0xFFFEF2F2)
        : isWarning
            ? const Color(0xFFFFFBEB)
            : const Color(0xFFF8FAFC);

    final borderColor = isCritical
        ? const Color(0xFFFCA5A5)
        : isWarning
            ? const Color(0xFFFDE68A)
            : const Color(0xFFE2E8F0);

    final iconColor = isCritical
        ? AppTheme.error
        : isWarning
            ? AppTheme.warning
            : AppTheme.success;

    final badgeColor = isCritical
        ? AppTheme.error
        : isWarning
            ? AppTheme.warning
            : AppTheme.success;

    final badgeBg = isCritical
        ? const Color(0xFFFEE2E2)
        : isWarning
            ? const Color(0xFFFEF3C7)
            : const Color(0xFFDCFCE7);

    final statusText = isBanned
        ? 'ACCOUNT SUSPENDED'
        : isCritical
            ? 'CRITICAL (BAN WARNING)'
            : isWarning
                ? 'ATTENTION NEEDED'
                : 'GOOD STANDING';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: compact ? 36 : 42,
                width: compact ? 36 : 42,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCritical
                      ? Icons.warning_rounded
                      : isWarning
                          ? Icons.warning_amber_rounded
                          : Icons.shield_rounded,
                  color: iconColor,
                  size: compact ? 20 : 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '$points / 5 Demerit Points',
                          style: TextStyle(
                            fontSize: compact ? 13.5 : 15,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.navy,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: badgeColor,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      '5 Points = Business Account Ban Threshold',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Ban Warning Alert Banner Box
          if (isCritical) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.gavel_rounded,
                      color: AppTheme.error, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isBanned
                          ? 'Your account is suspended due to policy violations. Contact StockLink Admin.'
                          : 'CRITICAL BAN WARNING: You have reached 5+ demerit points. Your account is eligible for immediate suspension by Admin.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.error,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (isWarning && !compact) ...[
            const SizedBox(height: 10),
            Text(
              '⚠️ You have received $points demerit point(s) from Admin due to order dispute or delivery SLA violations.',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFFB45309),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
