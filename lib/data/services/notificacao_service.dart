import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificacaoService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);

      await _notificationsPlugin.initialize(settings: initSettings);

      // Solicita permissão explícita no Android 13+ (API 33+)
      final androidImplementation = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        await androidImplementation.requestNotificationsPermission();
      }
    } catch (_) {}
  }

  static Future<void> dispararNotificacaoTeste() async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'canal_alertas',
        'Alertas de Emergência',
        channelDescription: 'Canal para recebimento de alertas e notificações de emergência',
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
    } catch (_) {}
  }
}
