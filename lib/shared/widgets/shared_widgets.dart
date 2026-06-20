import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

// ── EcoRide Logo ─────────────────────────────────────────────────────────────
class EcoLogo extends StatelessWidget {
  final double size;
  final Color color;
  const EcoLogo({super.key, this.size = 32, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.25),
        child: Image.asset(
          'assets/images/logo.jpeg',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Padding(
              padding: EdgeInsets.all(size * 0.15),
              child: const FlutterLogo(),
            );
          },
        ),
      ),
    );
  }
}

// ── Primary button ────────────────────────────────────────────────────────────
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final IconData? icon;
  final Color? bg;
  final Color? fg;

  const PrimaryButton({
    super.key, required this.label, this.onTap,
    this.loading = false, this.icon, this.bg, this.fg,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = bg ?? AppTheme.primary;
    final effectiveFg = fg ?? (effectiveBg == Colors.white ? AppTheme.primary : Colors.white);

    return SizedBox(
      width: double.infinity, height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: effectiveBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: loading
            ? SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(color: effectiveFg, strokeWidth: 2))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, size: 18, color: effectiveFg), const SizedBox(width: 8)],
                Text(label, style: TextStyle(
                  fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 15,
                  color: effectiveFg,
                )),
              ]),
      ),
    );
  }
}

// ── Outline button ────────────────────────────────────────────────────────────
class OutlineButton2 extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;

  const OutlineButton2({super.key, required this.label, this.onTap, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, height: 52,
      child: OutlinedButton(
        onPressed: onTap,
        style: color != null ? OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color!, width: 1.5),
        ) : null,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) ...[Icon(icon, size: 18, color: color), const SizedBox(width: 8)],
          Text(label, style: color != null ? TextStyle(color: color) : null),
        ]),
      ),
    );
  }
}

// ── Eco stat card ─────────────────────────────────────────────────────────────
class EcoStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color? bg;

  const EcoStatCard({
    super.key, required this.label,
    required this.value, required this.unit, this.bg,
  });

  @override
  Widget build(BuildContext context) {
    final c = bg ?? AppTheme.primary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(
          fontFamily: 'Inter', fontSize: 10, fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.75), letterSpacing: 0.5,
        )),
        const SizedBox(height: 4),
        RichText(text: TextSpan(children: [
          TextSpan(text: value, style: const TextStyle(
            fontFamily: 'Inter', fontSize: 22, fontWeight: FontWeight.w700,
            color: Colors.white,
          )),
          TextSpan(text: ' $unit', style: TextStyle(
            fontFamily: 'Inter', fontSize: 12,
            color: Colors.white.withOpacity(0.8),
          )),
        ])),
      ]),
    );
  }
}

// ── Status badge ─────────────────────────────────────────────────────────────
class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      'AVAILABLE'   => ('Available',    const Color(0xFFDCFCE7), const Color(0xFF166534)),
      'LOW_BATTERY' => ('Low Battery',  const Color(0xFFFEF9C3), const Color(0xFF854D0E)),
      'MAINTENANCE' => ('Maintenance',  const Color(0xFFF3F4F6), const Color(0xFF374151)),
      'IN_USE'      => ('In Use',       const Color(0xFFDBEAFE), const Color(0xFF1E40AF)),
      'IN_PROGRESS' => ('In Progress',  const Color(0xFFFEF9C3), const Color(0xFF854D0E)),
      'COMPLETED'   => ('Completed',    const Color(0xFFDCFCE7), const Color(0xFF166534)),
      'CANCELLED'   => ('Cancelled',    const Color(0xFFFEE2E2), const Color(0xFF991B1B)),
      _             => (status,         const Color(0xFFF3F4F6), const Color(0xFF374151)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(
        fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w600, color: fg,
      )),
    );
  }
}

// ── Battery bar ───────────────────────────────────────────────────────────────
class BatteryBar extends StatelessWidget {
  final int level;
  const BatteryBar({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final color = level > 50 ? AppTheme.primary
        : level > 20 ? AppTheme.amber : AppTheme.danger;
    return Row(children: [
      Icon(Icons.battery_std, size: 14, color: color),
      const SizedBox(width: 4),
      SizedBox(
        width: 40, height: 6,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: level / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ),
      const SizedBox(width: 4),
      Text('$level%', style: const TextStyle(
        fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w500,
      )),
    ]);
  }
}

// ── Section header ────────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(title, style: const TextStyle(
        fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w700,
        color: AppTheme.textDark,
      )),
      const Spacer(),
      if (action != null)
        GestureDetector(
          onTap: onAction,
          child: Text(action!, style: const TextStyle(
            fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600,
            color: AppTheme.primary,
          )),
        ),
    ]);
  }
}
