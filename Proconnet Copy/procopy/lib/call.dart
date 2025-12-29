// Demo file
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(CallDemoApp());
}

class CallDemoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Call Demo', home: CallPage());
  }
}

class CallPage extends StatelessWidget {
  final String phoneNumber = '+919322762831'; // Replace with your number

  Future<void> makePhoneCall(String phoneNumber) async {
    final Uri callUri = Uri(scheme: 'tel', path: phoneNumber);

    if (await canLaunchUrl(callUri)) {
      await launchUrl(callUri);
    } else {
      throw 'Could not launch $callUri';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phone Call Demo'),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.call, color: Colors.white),
          label: const Text(
            'Call Now',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          onPressed: () {
            makePhoneCall(phoneNumber);
          },
        ),
      ),
    );
  }
}

/*
- In android/app/src/main/AndroidManifest.xml :
        Add 
<uses-permission android:name="android.permission.CALL_PHONE" />

(Below metadata)
*/
