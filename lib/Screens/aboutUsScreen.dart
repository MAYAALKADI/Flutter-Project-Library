import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    final theme = Theme.of(context);
    const lightPurple = Color(0xffa15abd);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: lightPurple,
        title: Text(
          'About Us'.tr(),
          style: GoogleFonts.dancingScript(
            fontSize: 25,
            color: Colors.black,
          ),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundImage: AssetImage('assets/logo.png'),
            ),
            const SizedBox(height: 20),
            Text(
              "Welcome to BIBLIO".tr(),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: lightPurple,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              "BIBLIO is your digital gateway to thousands of books across various genres. Whether you’re looking for science, history, fiction, or biographies – we’ve got you covered!".tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 10),
             ListTile(
              leading: Icon(Icons.people, color: lightPurple),
              title: Text("Our Team".tr()),
              subtitle: Text(
                  "We are a passionate team of developers, designers, and book lovers.".tr()
              ),
            ),
             ListTile(
              leading: Icon(Icons.location_city, color: lightPurple),
              title: Text("Our Mission".tr()),
              subtitle:
              Text("To make reading accessible to everyone, everywhere.".tr()),
            ),
             ListTile(
              leading: Icon(Icons.contact_mail, color: lightPurple),
              title: Text("Contact Us".tr()),
              subtitle: Text("Email: biblio@gmail.com".tr()),
            ),
             ListTile(
              leading: Icon(Icons.privacy_tip, color: lightPurple),
              title: Text("Privacy & Security".tr()),
              subtitle: Text(
                "We prioritize your data security. All your personal information is protected and never shared without consent.".tr(),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Version 1.0.0".tr(),
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}


