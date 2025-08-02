import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Screens/darkModeLightMode.dart';
import 'Screens/logoAnimationScreen.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await loadThemeMode();

  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  final InitializationSettings initializationSettings =
  InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // التحقق من الغياب لمدة أسبوع
  final prefs = await SharedPreferences.getInstance();
  final lastOpenedString = prefs.getString('last_opened');

  if (lastOpenedString != null) {
    final lastOpened = DateTime.parse(lastOpenedString);
    final now = DateTime.now();
    final daysAbsent = now.difference(lastOpened).inDays;

    if (daysAbsent >= 7) {
      await sendInactivityNotification(); // إرسال إشعار الغياب
    }
  }

  // تحديث وقت آخر فتح للتطبيق
  await prefs.setString('last_opened', DateTime.now().toIso8601String());

  runApp(
    EasyLocalization(
      supportedLocales: [Locale('en'), Locale('ar')],
      path: 'assets/translation',
      fallbackLocale: Locale('en'),
      child: MyApp(),
    ),
  );
}

Future<void> sendInactivityNotification() async {
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'inactivity_channel',
    'تذكير الغياب',
    importance: Importance.max,
    priority: Priority.high,
    playSound: true,
  );

  const NotificationDetails notificationDetails =
  NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    0,
    'BIBLIO MISS YOU 📚',
    'لم تستخدم التطبيق منذ أسبوع. عد لاكتشاف الجديد!',
    notificationDetails,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.blue,
          ),
          darkTheme: ThemeData.dark(),
          themeMode: currentMode,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: LogoAnimationScreen(),
        );
      },
    );
  }
}
