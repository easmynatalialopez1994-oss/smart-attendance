import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class StudentScanScreen extends StatefulWidget {
  const StudentScanScreen({super.key});

  @override
  State<StudentScanScreen> createState() => _StudentScanScreenState();
}

class _StudentScanScreenState extends State<StudentScanScreen> {
  bool isProcessing = false;
  String lastScanned = "";

  // ✅ Extract values from QR string
  Map<String, String> parseQR(String qrData) {
    // Example:
    // sessionId=xxx&teacherId=yyy&subject=Maths&class=Science

    Map<String, String> map = {};

    try {
      final parts = qrData.split("&");
      for (var p in parts) {
        final kv = p.split("=");
        if (kv.length == 2) {
          map[kv[0]] = kv[1];
        }
      }
    } catch (_) {}

    return map;
  }

  Future<void> markAttendance(String qrData) async {
    if (isProcessing) return;

    // prevent scanning same code repeatedly
    if (qrData == lastScanned) return;

    setState(() {
      isProcessing = true;
      lastScanned = qrData;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        showMsg("User not logged in ❌");
        setState(() => isProcessing = false);
        return;
      }

      final studentId = user.uid;
      final studentEmail = user.email ?? "unknown";

      final parsed = parseQR(qrData);

      final sessionId = parsed["sessionId"];
      final teacherId = parsed["teacherId"];
      final subject = parsed["subject"];
      final className = parsed["class"];

      if (sessionId == null ||
          teacherId == null ||
          subject == null ||
          className == null) {
        showMsg("Invalid QR Code ❌");
        setState(() => isProcessing = false);
        return;
      }

      // ✅ Check duplicate attendance
      final existing = await FirebaseFirestore.instance
          .collection("attendance")
          .where("sessionId", isEqualTo: sessionId)
          .where("studentId", isEqualTo: studentId)
          .get();

      if (existing.docs.isNotEmpty) {
        showMsg("Attendance already marked ✅");
        setState(() => isProcessing = false);
        return;
      }

      // ✅ Save attendance
      await FirebaseFirestore.instance.collection("attendance").add({
        "sessionId": sessionId,
        "teacherId": teacherId,
        "studentId": studentId,
        "studentEmail": studentEmail,
        "subject": subject,
        "className": className,
        "markedAt": FieldValue.serverTimestamp(),
      });

      showMsg("Attendance marked successfully ✅");
    } catch (e) {
      showMsg("Error: $e");
    }

    await Future.delayed(const Duration(seconds: 2));

    setState(() => isProcessing = false);
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text("Scan QR"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // ✅ Cute Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo, Colors.blue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Scan Teacher QR 📸",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Point your camera at the QR code to mark attendance.",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // ✅ Scanner Box
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    MobileScanner(
                      onDetect: (capture) {
                        final barcodes = capture.barcodes;
                        if (barcodes.isEmpty) return;

                        final code = barcodes.first.rawValue;
                        if (code == null) return;

                        markAttendance(code);
                      },
                    ),

                    // Overlay
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.white.withOpacity(0.9),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),

                    // Processing loader
                    if (isProcessing)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(0.55),
                          child: const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(color: Colors.white),
                                SizedBox(height: 12),
                                Text(
                                  "Processing...",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Footer Note
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Text(
              "Make sure QR is clear and visible 👀",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
