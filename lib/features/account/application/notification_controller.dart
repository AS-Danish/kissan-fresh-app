import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:kissanfresh/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kissanfresh/core/observable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:kissanfresh/features/account/data/notification_service.dart';
import 'package:kissanfresh/core/utils/custom_snackbar.dart';

class NotificationController extends FeatureController
    with WidgetsBindingObserver {
  final _box = Hive.box('user_settings');
  final _key = 'isNotificationsEnabled';
  static const _offerReminderAfterKey = 'offerNotificationReminderAfter';
  static const _offerReminderInterval = Duration(days: 3);

  final Observable<bool> isNotificationsEnabled = Observable(false);
  final Observable<bool> isUpdating = Observable(false);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _syncWithSystemPermission();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !isUpdating.value) {
      _syncWithSystemPermission();
    }
  }

  Future<void> _syncWithSystemPermission() async {
    try {
      final hasPermission = await NotificationService()
          .hasNotificationPermission();
      if (isUpdating.value) return;
      final preferenceEnabled = _box.get(_key, defaultValue: true) as bool;
      isNotificationsEnabled.value = preferenceEnabled && hasPermission;
      if (isNotificationsEnabled.value &&
          _box.containsKey(_offerReminderAfterKey)) {
        await _box.delete(_offerReminderAfterKey);
      }
    } catch (_) {
      isNotificationsEnabled.value = false;
    }
  }

  Future<bool> isOfferReminderDue() async {
    final service = NotificationService();
    await service.requestPermissionOnLaunch();
    final hasPermission = await service.hasNotificationPermission();
    final preferenceEnabled = _box.get(_key, defaultValue: true) as bool;
    if (isUpdating.value || (preferenceEnabled && hasPermission)) return false;

    final reminderAfter = _box.get(_offerReminderAfterKey) as int?;
    if (reminderAfter == null) {
      await deferOfferReminder();
      return false;
    }
    return DateTime.now().millisecondsSinceEpoch >= reminderAfter;
  }

  Future<void> deferOfferReminder() => _box.put(
    _offerReminderAfterKey,
    DateTime.now().add(_offerReminderInterval).millisecondsSinceEpoch,
  );

  Future<void> enableFromOfferReminder() async {
    if (await NotificationService().hasNotificationPermission()) {
      await toggleNotifications(true);
      return;
    }

    await _box.put(_key, true);
    if (!await Geolocator.openAppSettings()) {
      CustomSnackBar.warning(
        'Notifications are off',
        'Open your device settings and allow notifications for Kissan Fresh.',
      );
    }
  }

  Future<void> toggleNotifications(bool value) async {
    if (isUpdating.value || value == isNotificationsEnabled.value) return;
    isUpdating.value = true;

    try {
      if (!value) {
        isNotificationsEnabled.value = false;
        await _box.put(_key, false);
        await deferOfferReminder();
        await NotificationService().deleteTokenFromFirestore();
        return;
      }

      // Keep the switch off while the OS permission dialog is open. Only the
      // permission result—not the tap itself—may enable notifications.
      final permissionGranted = await NotificationService()
          .requestNotificationPermission();
      if (!permissionGranted) {
        isNotificationsEnabled.value = false;
        CustomSnackBar.warning(
          'Notifications remain off',
          'Permission was not granted. You can enable it later from device settings.',
        );
        return;
      }

      await _box.put(_key, true);
      await _box.delete(_offerReminderAfterKey);
      isNotificationsEnabled.value = true;
      await NotificationService().enableNotifications();
      CustomSnackBar.success(
        'Notifications enabled',
        'Order updates and offers are now turned on.',
      );
    } catch (_) {
      CustomSnackBar.warning(
        'Could not finish setting up notifications',
        'Open the app again to retry registration.',
      );
    } finally {
      isUpdating.value = false;
    }
  }
}

final notificationControllerProvider = Provider(
  (ref) => startController(ref, NotificationController()),
);
