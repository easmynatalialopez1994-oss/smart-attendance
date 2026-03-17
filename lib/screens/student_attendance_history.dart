
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentAttendanceHistory extends StatelessWidget {
  const StudentAttendanceHistory({super.key});

  String formatDateTime(DateTime dt) {
    String day = dt.day.toString().padLeft(2, "0");
    String month = dt.month.toString().padLeft(2, "0");
    String year = dt.year.toString();
    String hour = dt.hour.toString().padLeft(2, "0");
    String minute = dt.minute.toString().padLeft(2, "0");
    return "$day/$month/$year  $hour:$minute";
  }

  Future<Map<String, dynamic>> calculateAttendance(String studentId) async {

    final sessionsSnapshot =
        await FirebaseFirestore.instance.collection("sessions").get();

    int totalSessions = sessionsSnapshot.docs.length;
    int present = 0;

    for (var session in sessionsSnapshot.docs) {

      final attendanceDoc = await FirebaseFirestore.instance
          .collection("sessions")
          .doc(session.id)
          .collection("attendance")
          .doc(studentId)
          .get();

      if (attendanceDoc.exists) {
        present++;
      }
    }

    double percent = 0;

    if (totalSessions > 0) {
      percent = (present / totalSessions) * 100;
    }

    return {
      "percent": percent,
      "present": present,
      "total": totalSessions,
    };
  }

  @override
  Widget build(BuildContext context) {

    final studentId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      appBar: AppBar(
        title: const Text("My Attendance"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [

          /// ATTENDANCE PERCENTAGE CARD
          FutureBuilder<Map<String, dynamic>>(
            future: calculateAttendance(studentId),
            builder: (context, snapshot) {

              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                );
              }

              final percent = snapshot.data!["percent"];
              final present = snapshot.data!["present"];
              final total = snapshot.data!["total"];

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.indigo, Colors.blue],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [

                    const Text(
                      "Attendance Percentage",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "${percent.toStringAsFixed(1)} %",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    LinearProgressIndicator(
                      value: percent / 100,
                      backgroundColor: Colors.white24,
                      color: Colors.greenAccent,
                      minHeight: 8,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "$present / $total Classes Attended",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              );
            },
          ),

          /// ATTENDANCE HISTORY LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("sessions")
                  .snapshots(),
              builder: (context, sessionSnap) {

                if (!sessionSnap.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final sessions = sessionSnap.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {

                    final sessionDoc = sessions[index];
                    final session =
                        sessionDoc.data() as Map<String, dynamic>;

                    final sessionId = sessionDoc.id;
                    final subject = session["subject"] ?? "";
                    final className = session["className"] ?? "";

                    DateTime startTime = DateTime.now();
                    if (session["startTime"] != null) {
                      startTime =
                          (session["startTime"] as Timestamp).toDate();
                    }

                    return FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance
                          .collection("sessions")
                          .doc(sessionId)
                          .collection("attendance")
                          .doc(studentId)
                          .get(),
                      builder: (context, attSnap) {

                        bool present = attSnap.data?.exists ?? false;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x22000000),
                                blurRadius: 10,
                                offset: Offset(0,4),
                              )
                            ],
                          ),
                          child: Row(
                            children: [

                              CircleAvatar(
                                backgroundColor: present
                                    ? Colors.green.withOpacity(0.2)
                                    : Colors.red.withOpacity(0.2),
                                child: Icon(
                                  present
                                      ? Icons.check
                                      : Icons.close,
                                  color: present
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [

                                    Text(
                                      subject,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 2),

                                    Text(
                                      "Class: $className",
                                      style:
                                          const TextStyle(fontSize: 13),
                                    ),

                                    const SizedBox(height: 2),

                                    Text(
                                      "Start: ${formatDateTime(startTime)}",
                                      style:
                                          const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),

                              Text(
                                present ? "Present" : "Absent",
                                style: TextStyle(
                                  color: present
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

