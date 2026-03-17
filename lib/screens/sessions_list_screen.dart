import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'generate_qr_screen.dart';

class SessionsListScreen extends StatelessWidget {
  const SessionsListScreen({super.key});

  String formatDateTime(DateTime dt) {
    String day = dt.day.toString().padLeft(2, "0");
    String month = dt.month.toString().padLeft(2, "0");
    String year = dt.year.toString();
    String hour = dt.hour.toString().padLeft(2, "0");
    String minute = dt.minute.toString().padLeft(2, "0");
    return "$day/$month/$year  $hour:$minute";
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text("My Sessions"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("sessions")
            .where("teacherId", isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          // No sessions
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No sessions created yet ❌",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final sessions = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final doc = sessions[index];
              final data = doc.data() as Map<String, dynamic>;

              final subject = data["subject"] ?? "";
              final className = data["className"] ?? "";
              final duration = data["durationMinutes"] ?? 0;

              DateTime startTime = DateTime.now();
              if (data["startTime"] != null) {
                startTime = (data["startTime"] as Timestamp).toDate();
              }

              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  // ✅ Open QR screen for selected session
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GenerateQRScreen(sessionId: doc.id),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 10,
                        offset: Offset(0, 6),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 55,
                        width: 55,
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.event_note,
                          color: Colors.deepPurple,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Class: $className",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Start: ${formatDateTime(startTime)}",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Duration: $duration min",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(Icons.qr_code_2,
                          size: 22, color: Colors.indigo),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
