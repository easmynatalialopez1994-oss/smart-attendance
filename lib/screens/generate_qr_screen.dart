
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';

class GenerateQRScreen extends StatefulWidget {
  final String sessionId;

  const GenerateQRScreen({super.key, required this.sessionId});

  @override
  State<GenerateQRScreen> createState() => _GenerateQRScreenState();
}

class _GenerateQRScreenState extends State<GenerateQRScreen> {

  Timer? timer;
  int secondsLeft = 40;

  @override
  void initState() {
    super.initState();
    refreshExpiry();
  }

  Future<void> refreshExpiry() async {

    final expiry = DateTime.now().add(const Duration(seconds: 40));

    await FirebaseFirestore.instance
        .collection("sessions")
        .doc(widget.sessionId)
        .update({
      "expiryTime": Timestamp.fromDate(expiry),
    });

    startCountdown(expiry);
  }

  void startCountdown(DateTime expiryTime) {

    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {

      final remaining = expiryTime.difference(DateTime.now()).inSeconds;

      if (remaining <= 0) {
        setState(() {
          secondsLeft = 0;
        });
        timer.cancel();
      } else {
        setState(() {
          secondsLeft = remaining;
        });
      }

    });
  }

  String formatDateTime(DateTime dt) {
    String day = dt.day.toString().padLeft(2, "0");
    String month = dt.month.toString().padLeft(2, "0");
    String year = dt.year.toString();
    String hour = dt.hour.toString().padLeft(2, "0");
    String minute = dt.minute.toString().padLeft(2, "0");
    return "$day/$month/$year  $hour:$minute";
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(

      backgroundColor: const Color(0xFFF6F7FB),

      appBar: AppBar(
        title: const Text("Generate QR Code"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<DocumentSnapshot>(

        stream: FirebaseFirestore.instance
            .collection("sessions")
            .doc(widget.sessionId)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.data!.exists) {
            return const Center(child: Text("Session not found ❌"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final subject = data["subject"] ?? "";
          final className = data["className"] ?? "";
          final duration = data["durationMinutes"] ?? 0;

          DateTime startTime = DateTime.now();
          if (data["startTime"] != null) {
            startTime = (data["startTime"] as Timestamp).toDate();
          }

          final qrData =
              "sessionId=${widget.sessionId}&teacherId=$uid&subject=$subject&class=$className";

          final expired = secondsLeft == 0;

          return SingleChildScrollView(

            padding: const EdgeInsets.all(18),

            child: Column(
              children: [

                /// HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.indigo, Colors.blue],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    "Attendance QR Ready ✅",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                /// SESSION DETAILS
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [
                          const Icon(Icons.book, color: Colors.indigo),
                          const SizedBox(width: 10),
                          Text("Subject: $subject"),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Icon(Icons.class_, color: Colors.indigo),
                          const SizedBox(width: 10),
                          Text("Class: $className"),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Icon(Icons.access_time,
                              color: Colors.indigo),
                          const SizedBox(width: 10),
                          Text("Start: ${formatDateTime(startTime)}"),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Icon(Icons.timer, color: Colors.indigo),
                          const SizedBox(width: 10),
                          Text("Duration: $duration min"),
                        ],
                      ),

                    ],
                  ),
                ),

                const SizedBox(height: 18),

                /// QR CARD
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [

                      const Text(
                        "Scan Me 📸",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 14),

                      expired
                          ? const Text(
                              "QR Expired ⏱️",
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : QrImageView(
                              data: qrData,
                              size: 240,
                              backgroundColor: Colors.white,
                            ),

                      const SizedBox(height: 14),

                      Text(
                        expired
                            ? "Session expired"
                            : "QR expires in $secondsLeft seconds",
                        style: TextStyle(
                          fontSize: 13,
                          color: expired ? Colors.red : Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Session ID: ${widget.sessionId}",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),

                      const SizedBox(height: 12),

                      /// GENERATE NEW QR
                      ElevatedButton(
                        onPressed: refreshExpiry,
                        child: const Text("Generate New QR"),
                      )

                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

