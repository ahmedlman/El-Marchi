import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

class FreeDeliveryBadge extends StatefulWidget {
  const FreeDeliveryBadge({super.key});

  @override
  State<FreeDeliveryBadge> createState() => _FreeDeliveryBadgeState();
}

class _FreeDeliveryBadgeState extends State<FreeDeliveryBadge> {
  late final Timer _colorTimer;
  bool _highlighted = false;

  @override
  void initState() {
    super.initState();
    _colorTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) {
        setState(() => _highlighted = !_highlighted);
      }
    });
  }

  @override
  void dispose() {
    _colorTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.freeDelivery;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        label: label,
        child: AnimatedContainer(
          key: const ValueKey('free-delivery-badge'),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: _highlighted
                ? const Color(0xFFFFE9B5)
                : const Color(0xFFDDF3E4),
            border: Border.all(
              color: AppColors.leaf.withValues(
                alpha: _highlighted ? 0.25 : 0.5,
              ),
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_shipping_outlined,
                size: 19,
                color: AppColors.leaf,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
