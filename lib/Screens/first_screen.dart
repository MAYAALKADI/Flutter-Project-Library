import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:untitled1/Screens/welcomScreen.dart';
import 'package:untitled1/Screens/wisdomScreen.dart';
import '../main.dart';


class Onboarding extends StatefulWidget {
  @override
  _OnboardingState createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {


  @override
  void initState() {
    super.initState();
    _showDailyWisdom();
  }

  Future<void> _showDailyWisdom() async {
    final random = Random();
    final wisdom = wisdomList[random.nextInt(wisdomList.length)];

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
      'daily_wisdom_channel',
      'حكمة اليوم',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails platformChannelSpecifics =
    NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      0,
      'حكمة اليوم',
      wisdom,
      platformChannelSpecifics,
    );
  }


  final pages = 3;
  int _currentPage = 0;
  final PageController _pageController = PageController(initialPage: 0);

  List<Widget> _pageIndicator() {
    List<Widget> list = [];
    for (int i = 0; i < pages; i++) {
      list.add(i == _currentPage ? _indicate(true) : _indicate(false));
    }
    return list;
  }

  Widget _indicate(bool active) {
    return AnimatedContainer(
      duration:const Duration(milliseconds: 500),
      margin:const EdgeInsets.symmetric(horizontal: 5),
      height: 20,
      width: 20,
      decoration: BoxDecoration(
          color: active ?const Color(0xff7B68EE) :const Color(0xffffe8fe ),
          borderRadius: BorderRadius.circular(10)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    return Scaffold(
        body: Container(
        padding:const EdgeInsets.only(top: 80),
    color: Colors.white,
    child: Column(
    children: [
    Container(
    height: 550,
    child: PageView(
    controller: _pageController,
    onPageChanged: (int page) {
    setState(() {
    _currentPage = page;
    });
    },
    children: [
    Padding(
    padding:const EdgeInsets.only(top: 50),
    child: Container(
    child: Column(
    children: [
     SizedBox(
    height: 20,
    ),
     Text(
    'Welcome to the world of knowledge,'.tr(),
    style: TextStyle(
    fontSize: 16,
    color: Colors.black,
        fontWeight:FontWeight.bold,
    ),
    ),
      Text(
        'where your journey begins with every page.'.tr(),
        style: TextStyle(
          fontSize: 16,
          color: Colors.black,
          fontWeight:FontWeight.bold,
        ),
      ),
     SizedBox(
    height: 80,
    ),
     Image(image: AssetImage('assets/first1.jpg'),
    fit: BoxFit.cover,
    )
    ],
    ),
    ),
    ),
    Padding(
    padding:const EdgeInsets.only(top: 50),
    child: Container(
    child: Column(
    children: [
       SizedBox(
        height: 20,
      ),
       Text(
        'Every reader is a traveler'.tr(),
        style: TextStyle(
          fontSize: 18,
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),),
      Text(
        'throw time and imagination.'.tr(),
        style: TextStyle(
          fontSize: 18,
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),),
       SizedBox(
        height: 10,
      ),
       Image(image: AssetImage('assets/first2.jpg'),
        fit: BoxFit.cover,
      )
    ],
    ),
    ),
    ),
      Padding(
        padding:const EdgeInsets.only(top: 50),
        child: Container(
          child: Column(
            children: [
              SizedBox(
                height: 20,
              ),
              Text(
                'Turn the page ,Start the Change .'.tr(),
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(
                height: 80,
              ),
              Image(image: AssetImage('assets/first3.jpg'),
                fit: BoxFit.cover,)
            ],
          ),
        ),
      ),
    ],
    ),
    ),
      const SizedBox(
        height: 12,
      ),
      Row(
        children: _pageIndicator(),
        mainAxisAlignment: MainAxisAlignment.center,
      ),
      const SizedBox(
        height: 40,
      ),
      TextButton(
        onPressed: () {
          Navigator.push(
              context,
              // MaterialPageRoute(builder: (context) => Home()));
              MaterialPageRoute(builder: (context) => WelcomeScreen()));
        },
        style: TextButton.styleFrom(
          backgroundColor:const Color(0xff7B68EE),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Container(
          height: 40,
          width: double.infinity,
          alignment: Alignment.center,
          child: Text(
            'Skip It!'.tr(),
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      )
    ],
    )),
    );
  }
}
