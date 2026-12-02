import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kissanfresh/features/account/application/notification_controller.dart';

class OfferNotificationReminder extends ConsumerStatefulWidget {
  const OfferNotificationReminder({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OfferNotificationReminder> createState() =>
      _OfferNotificationReminderState();
}

class _OfferNotificationReminderState
    extends ConsumerState<OfferNotificationReminder>
    with WidgetsBindingObserver {
  bool _checkingOfferReminder = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_showOfferReminderIfDue());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_showOfferReminderIfDue());
    }
  }

  Future<void> _showOfferReminderIfDue() async {
    if (!mounted || _checkingOfferReminder) return;
    _checkingOfferReminder = true;
    try {
      final notifications = ref.read(notificationControllerProvider);
      if (!await notifications.isOfferReminderDue() ||
          !mounted ||
          ModalRoute.of(context)?.isCurrent != true ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }

      final response = showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Don’t miss out on offers'),
          content: const Text(
            'Enable notifications to hear about new Kissan Fresh offers.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Enable notifications'),
            ),
          ],
        ),
      );
      await notifications.deferOfferReminder();
      final enable = await response;
      if (enable == true && mounted) {
        await notifications.enableFromOfferReminder();
      }
    } catch (error) {
      debugPrint('Could not show offer notification reminder: $error');
    } finally {
      _checkingOfferReminder = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
