import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:kissanfresh/features/account/application/notification_controller.dart';
import 'package:kissanfresh/features/account/data/notification_service.dart';
import 'package:kissanfresh/features/account/presentation/widgets/offer_notification_reminder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'launch requests permission once and a denial starts the cooldown',
    () async {
      setupFirebaseCoreMocks();
      await Firebase.initializeApp();
      final temp = await Directory.systemTemp.createTemp(
        'notification-prompts-',
      );
      Hive.init(temp.path);
      final settings = await Hive.openBox('user_settings');
      addTearDown(() async {
        await Hive.close();
        await temp.delete(recursive: true);
      });

      const messaging = MethodChannel('plugins.flutter.io/firebase_messaging');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      var requestCount = 0;
      var permission = 0;
      messenger.setMockMethodCallHandler(messaging, (call) async {
        if (call.method == 'Messaging#requestPermission') {
          requestCount++;
        }
        return {'authorizationStatus': permission};
      });
      addTearDown(() => messenger.setMockMethodCallHandler(messaging, null));

      final service = NotificationService();
      await Future.wait([
        service.requestPermissionOnLaunch(),
        service.requestPermissionOnLaunch(),
      ]);
      expect(requestCount, 1);
      expect(settings.get('notificationPermissionRequested'), true);

      final controller = NotificationController();
      const reminderKey = 'offerNotificationReminderAfter';
      final before = DateTime.now();
      expect(await controller.isOfferReminderDue(), false);
      final due = DateTime.fromMillisecondsSinceEpoch(
        settings.get(reminderKey) as int,
      );
      expect(
        due.difference(before).inSeconds,
        inInclusiveRange(259199, 259201),
      );
      expect(await controller.isOfferReminderDue(), false);
      await settings.put(
        reminderKey,
        DateTime.now().millisecondsSinceEpoch - 60_000,
      );
      expect(await controller.isOfferReminderDue(), true);

      permission = 1;
      expect(await controller.isOfferReminderDue(), false);
      await settings.put('isNotificationsEnabled', false);
      expect(await controller.isOfferReminderDue(), true);
      await controller.deferOfferReminder();
      expect(await controller.isOfferReminderDue(), false);
      expect(requestCount, 1);
    },
  );

  testWidgets('shows a due reminder and handles both actions', (tester) async {
    final controller = _ReminderController();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationControllerProvider.overrideWithValue(controller),
        ],
        child: const MaterialApp(
          home: Scaffold(body: OfferNotificationReminder(child: Text('Store'))),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Don’t miss out on offers'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Don’t miss out on offers'), findsNothing);
    expect(controller.enableCount, 0);

    Future<void> resume() async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    }

    await resume();
    expect(find.text('Don’t miss out on offers'), findsNothing);
    controller.due = true;
    await resume();
    await tester.tap(find.text('Enable notifications'));
    await tester.pumpAndSettle();
    expect(controller.enableCount, 1);
  });
}

class _ReminderController extends Fake implements NotificationController {
  bool due = true;
  int enableCount = 0;

  @override
  Future<bool> isOfferReminderDue() async => due;

  @override
  Future<void> deferOfferReminder() async => due = false;

  @override
  Future<void> enableFromOfferReminder() async => enableCount++;
}
