import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificacaoService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(settings: initSettings);

    final androidImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  static AndroidFlutterLocalNotificationsPlugin? get _androidImplementation =>
      _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  static Future<bool> garantirPermissaoNotificacoes() async {
    final androidImplementation = _androidImplementation;
    if (androidImplementation == null) return false;

    if (await androidImplementation.areNotificationsEnabled() == true) {
      return true;
    }

    await androidImplementation.requestNotificationsPermission();
    return await androidImplementation.areNotificationsEnabled() ?? false;
  }

  static Future<bool> abrirConfiguracoesNotificacoes() async {
    final androidImplementation = _androidImplementation;
    if (androidImplementation == null) return false;
    return await androidImplementation.openAppNotificationSettings() ?? false;
  }

  static Future<void> dispararNotificacaoTeste() async {
    if (await _androidImplementation?.areNotificationsEnabled() != true) {
      throw StateError('As notificações deste aplicativo estão desativadas.');
    }

    const androidDetails = AndroidNotificationDetails(
      'canal_alertas',
      'Alertas de Emergência',
      channelDescription:
          'Canal para recebimento de alertas e notificações de emergência',
      importance: Importance.max,
      priority: Priority.high,
      color: Color(0xFF2ca87a),
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      id: 101,
      title: '🚨 ALERTA DE TESTE - Defesa Civil RS',
      body: 'Demonstração de recebimento de notificação de emergência: Elevação do Nível do Rio com Risco de Alagamento.',
      notificationDetails: notificationDetails,
    );
  }
}
