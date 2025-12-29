import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/splash/supplay_chain.dart';

class FetchAreaPage extends StatefulWidget {
  const FetchAreaPage({super.key});

  @override
  State<FetchAreaPage> createState() => FetchAreaPageState();
}

class FetchAreaPageState extends State<FetchAreaPage> {
  String? userArea;
  bool loading = true;
  String? radius;
  String? area;
  String? longitude;
  String? latitude;

  ProLoginPageState proLoginPage = ProLoginPageState();
  String? username_firbase;

  @override
  void initState() {
    super.initState();
    fetchAreaField();
  }

  Future<void> fetchAreaField() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        log("⚠ No user logged in");
        return;
      }

      username_firbase = proLoginPage.username;

      // Fetch the document for this user
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection("SalesmenSignin")
              .where("docid", isEqualTo: username_firbase) // 👈 changed here
              .limit(1)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        area = doc['areaName'];
        latitude = doc['latitude'];
        longitude = doc['longitude'];
        radius = doc['radius']; // 👈 fetch only the 'area' field
        log("✅ User Area: $area");

        setState(() {
          userArea = area;
          loading = false;
        });

        // Navigate to another page and pass area
      } else {
        log("⚠ No document found for this user");
      }
    } catch (e) {
      log("❌ Error fetching area field: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child:
            loading
                ? const CircularProgressIndicator()
                : Text("User Area: ${userArea ?? 'N/A'}"),
      ),
    );
  }
}
