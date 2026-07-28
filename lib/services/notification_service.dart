import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const String _regularChannelId = 'agua_regular';
  static const String _regularChannelName = 'Lembretes de Água';
  static const String _nagChannelId = 'agua_nag';
  static const String _nagChannelName = 'Lembrete Urgente';

  Future<void> init() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);

    await _createNotificationChannels();
    _initialized = true;
  }

  Future<void> _createNotificationChannels() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (android != null) {
      await android.createNotificationChannel(
        const AndroidNotificationChannel(
          _regularChannelId,
          _regularChannelName,
          description: 'Lembretes periódicos para beber água',
          importance: Importance.defaultImportance,
        ),
      );
      await android.createNotificationChannel(
        const AndroidNotificationChannel(
          _nagChannelId,
          _nagChannelName,
          description: 'Lembrete insistente para beber água',
          importance: Importance.high,
        ),
      );
    }
  }

  Future<bool> pedirPermissao() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  Future<void> agendarLembreteRegular(int intervaloMinutos) async {
    await cancelarLembreteRegular();

    final androidDetails = AndroidNotificationDetails(
      _regularChannelId,
      _regularChannelName,
      channelDescription: 'Lembretes periódicos para beber água',
      icon: '@mipmap/ic_launcher',
    );
    final details = NotificationDetails(android: androidDetails);

    await _plugin.periodicallyShow(
      0,
      '💧 Hora de beber água!',
      'Mantenha-se hidratado. Toque para abrir o app.',
      RepeatInterval.everyMinute,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelarLembreteRegular() async {
    await _plugin.cancel(0);
  }

  Future<void> cancelarTodos() async {
    await _plugin.cancelAll();
  }
}
