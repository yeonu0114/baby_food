import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'main.dart' show CubeItem, MealLog;

class NotificationStatusInfo {
  final bool notificationsAllowed;
  final bool exactAlarmsAllowed;
  final int pendingCount;
  final List<PendingNotificationRequest> pendingRequests;

  const NotificationStatusInfo({
    required this.notificationsAllowed,
    required this.exactAlarmsAllowed,
    required this.pendingCount,
    required this.pendingRequests,
  });
}

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  static const String _channelId = 'topping_baby_food_channel_v2';
  static const String _channelName = '또핑 이유식 스마트 알림';
  static const String _channelDesc = '재고 소진 임박(3개 이하) 및 소비기한 D-1 사전 알림';

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      tz_data.initializeTimeZones();
      // 한국 표준시(Asia/Seoul)로 명시 설정하여 UTC 9시간 오차 방지
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Seoul'));
      } catch (e) {
        debugPrint('Timezone setLocalLocation fallback: $e');
      }

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);

      await _notificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse details) {
          debugPrint('Notification clicked: ${details.payload}');
        },
      );

      final androidImpl = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        await androidImpl.requestNotificationsPermission();
        try {
          await androidImpl.requestExactAlarmsPermission();
        } catch (e) {
          debugPrint('requestExactAlarmsPermission skipped: $e');
        }

        const channel = AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        );
        await androidImpl.createNotificationChannel(channel);
      }

      _isInitialized = true;
    } catch (e) {
      debugPrint('NotificationService init error: $e');
    }
  }

  Future<void> requestPermissionsAgain() async {
    await init();
    final androidImpl = _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      try {
        await androidImpl.requestNotificationsPermission();
      } catch (_) {}
      try {
        await androidImpl.requestExactAlarmsPermission();
      } catch (_) {}
    }
  }

  Future<NotificationStatusInfo> getStatusInfo() async {
    await init();
    bool notifAllowed = true;
    bool exactAllowed = true;
    List<PendingNotificationRequest> pending = [];

    try {
      final androidImpl = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        notifAllowed = (await androidImpl.areNotificationsEnabled()) ?? true;
        exactAllowed = (await androidImpl.canScheduleExactNotifications()) ?? false;
      }
      pending = await _notificationsPlugin.pendingNotificationRequests();
    } catch (e) {
      debugPrint('getStatusInfo error: $e');
    }

    return NotificationStatusInfo(
      notificationsAllowed: notifAllowed,
      exactAlarmsAllowed: exactAllowed,
      pendingCount: pending.length,
      pendingRequests: pending,
    );
  }

  Future<AndroidScheduleMode> _resolveScheduleMode() async {
    try {
      final androidImpl = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        final canExact = (await androidImpl.canScheduleExactNotifications()) ?? false;
        if (canExact) {
          return AndroidScheduleMode.exactAllowWhileIdle;
        }
      }
    } catch (_) {}
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }

  NotificationDetails _buildNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        showWhen: true,
        playSound: true,
        enableVibration: true,
      ),
    );
  }

  Future<void> showInstantNotification({
    int id = 0,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await init();
      await _notificationsPlugin.show(
        id,
        title,
        body,
        _buildNotificationDetails(),
        payload: payload,
      );
    } catch (e) {
      debugPrint('showInstantNotification error: $e');
    }
  }

  Future<void> sendTestNotification() async {
    await showInstantNotification(
      id: 9999,
      title: '🔔 또핑 알림이 정상 작동 중입니다',
      body: '큐브 재고 소진(3개 이하) 및 소비기한 D-1 임박 시 스마트 푸시가 발송됩니다.',
    );
  }

  /// 실제 안드로이드 예약 알람 엔진이 백그라운드에서 정상 동작하는지 10초 뒤 발송으로 검증
  Future<bool> scheduleTestNotificationIn10Seconds() async {
    try {
      await init();
      final mode = await _resolveScheduleMode();
      final scheduledTime = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10));

      await _notificationsPlugin.zonedSchedule(
        9998,
        '⏱️ 또핑 10초 예약 푸시 테스트 성공!',
        '백그라운드 예약 알림이 한국시간 기준으로 정상 작동하고 있습니다.',
        scheduledTime,
        _buildNotificationDetails(),
        androidScheduleMode: mode,
      );
      return true;
    } catch (e) {
      debugPrint('scheduleTestNotificationIn10Seconds error: $e');
      return false;
    }
  }

  Future<void> syncScheduledNotifications({
    required List<CubeItem> cubes,
    required List<MealLog> mealLogs,
    required SharedPreferences prefs,
  }) async {
    try {
      await init();

      // 기존 정기/사전 예약 알림 ID 정리 (테스트 알림 9998, 9999 제외)
      await _notificationsPlugin.cancel(1001);
      await _notificationsPlugin.cancel(1002);
      for (int id = 2000; id < 2030; id++) {
        await _notificationsPlugin.cancel(id);
      }

      final pushEnabled = prefs.getBool('push_enabled') ?? true;
      if (!pushEnabled) {
        return;
      }

      final checkLowStock = prefs.getBool('push_low_stock') ?? true;
      final checkExpiry = prefs.getBool('push_expiry') ?? true;
      final hour = prefs.getInt('push_hour') ?? 9;
      final minute = prefs.getInt('push_minute') ?? 0;

      final scheduleMode = await _resolveScheduleMode();
      final now = tz.TZDateTime.now(tz.local);

      // 1. 소비기한 D-1 사전 개별 예약 (앱을 며칠 열지 않아도 D-1 날짜 설정 시각에 정확히 발송)
      if (checkExpiry) {
        final Map<String, List<String>> expiryByTriggerDate = {};
        final List<String> alreadyExpiringNames = [];

        for (final c in cubes) {
          if (c.isPlannedOnly || c.quantity <= 0) continue;

          // 여러 용량 묶음이 있을 경우 각 묶음의 기한을 모두 확인
          final batchTargets = c.batches.isNotEmpty
              ? c.batches.where((b) => b.quantity > 0).map((b) => (
                    label: c.hasMultipleWeights ? '${c.name}(${b.unitWeight}g)' : c.name,
                    expireDate: b.expireDate,
                  ))
              : [(label: c.name, expireDate: c.expireDate)];

          for (final target in batchTargets) {
            final expDay = DateTime(target.expireDate.year, target.expireDate.month, target.expireDate.day);
            final triggerDay = expDay.subtract(const Duration(days: 1));
            final triggerTime = tz.TZDateTime(
              tz.local,
              triggerDay.year,
              triggerDay.month,
              triggerDay.day,
              hour,
              minute,
            );

            if (triggerTime.isAfter(now)) {
              final key = '${triggerDay.year}-${triggerDay.month.toString().padLeft(2, '0')}-${triggerDay.day.toString().padLeft(2, '0')}';
              expiryByTriggerDate.putIfAbsent(key, () => []);
              if (!expiryByTriggerDate[key]!.contains(target.label)) {
                expiryByTriggerDate[key]!.add(target.label);
              }
            } else {
              final todayMidnight = DateTime(now.year, now.month, now.day);
              final daysLeft = expDay.difference(todayMidnight).inDays;
              if (daysLeft <= 1 && !alreadyExpiringNames.contains(target.label)) {
                alreadyExpiringNames.add(target.label);
              }
            }
          }
        }

        // 이미 D-1 / D-Day인 큐브가 있으면 다음 정기 시각에 1회 예약 (ID: 1001)
        if (alreadyExpiringNames.isNotEmpty) {
          final names = alreadyExpiringNames.take(3).join(', ');
          final extra = alreadyExpiringNames.length > 3 ? ' 외 ${alreadyExpiringNames.length - 3}건' : '';
          await _notificationsPlugin.zonedSchedule(
            1001,
            '⏳ [$names$extra] 소비기한 임박',
            '소비기한이 1일 이내로 다가온 큐브가 있어요! 오늘 급여하거나 기한 연장을 확인해주세요.',
            _nextInstanceOfTime(hour, minute),
            _buildNotificationDetails(),
            androidScheduleMode: scheduleMode,
          );
        }

        // 다가오는 D-1 날짜별로 개별 사전 예약 (최대 28일/건, ID: 2000~2027)
        final sortedKeys = expiryByTriggerDate.keys.toList()..sort();
        int idx = 0;
        for (final dateKey in sortedKeys) {
          if (idx >= 28) break;
          final parts = dateKey.split('-');
          final tDate = tz.TZDateTime(
            tz.local,
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
            hour,
            minute,
          );
          if (!tDate.isAfter(now)) continue;

          final namesList = expiryByTriggerDate[dateKey]!;
          final names = namesList.take(3).join(', ');
          final extra = namesList.length > 3 ? ' 외 ${namesList.length - 3}건' : '';

          await _notificationsPlugin.zonedSchedule(
            2000 + idx,
            '⏳ [$names$extra] 소비기한 D-1 알림',
            '내일 소비기한이 만료되는 큐브가 있어요! 오늘 급여하거나 +3일 연장을 확인해보세요.',
            tDate,
            _buildNotificationDetails(),
            androidScheduleMode: scheduleMode,
          );
          idx++;
        }
      }

      // 2. 재고 소진 임박 알림 (3개 이하) — 기한 알림과 별도 ID(1002)로 독립 예약!
      if (checkLowStock) {
        final lowStockCubes = cubes.where((c) {
          if (c.isPlannedOnly || c.quantity <= 0) return false;
          return c.quantity <= 3;
        }).toList();

        if (lowStockCubes.isNotEmpty) {
          final names = lowStockCubes.map((c) => c.name).take(3).join(', ');
          final extra = lowStockCubes.length > 3 ? ' 외 ${lowStockCubes.length - 3}건' : '';
          // 기한 알림과 겹치지 않도록 1분 뒤 시각으로 예약 (동시 발송 시 시스템 병합 방지)
          final lowStockTime = _nextInstanceOfTime(hour, minute).add(const Duration(minutes: 1));

          await _notificationsPlugin.zonedSchedule(
            1002,
            '🥩 [$names$extra] 큐브 재고 소진 임박',
            '잔여 수량이 3개 이하예요. 다음 식단을 위해 새 큐브를 미리 만들어두세요!',
            lowStockTime,
            _buildNotificationDetails(),
            androidScheduleMode: scheduleMode,
            matchDateTimeComponents: DateTimeComponents.time,
          );
        }
      }
    } catch (e) {
      debugPrint('syncScheduledNotifications error: $e');
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
