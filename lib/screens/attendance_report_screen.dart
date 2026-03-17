import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AttendanceReportScreen extends StatelessWidget {
  const AttendanceReportScreen({super.key});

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
    final teacherId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text("Attendance Report"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [

          /// HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo, Colors.blue],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "Your Sessions 📚",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "View students who marked attendance for each session.",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          /// SESSION LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("sessions")
                  .where("teacherId", isEqualTo: teacherId)
                  .snapshots(),
              builder: (context, sessionSnap) {

                if (sessionSnap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!sessionSnap.hasData || sessionSnap.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No sessions found ❌",
                      style: TextStyle(fontSize: 16),
                    ),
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

                    return Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x22000000),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          /// SUBJECT HEADER
                          Row(
                            children: [
                              Container(
                                height: 44,
                                width: 44,
                                decoration: BoxDecoration(
                                  color: Colors.indigo.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.menu_book_rounded,
                                  color: Colors.indigo,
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
                                    Text(
                                      "Class: $className",
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: const Text(
                                  "Session",
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          /// START TIME
                          Row(
                            children: [
                              const Icon(Icons.access_time,
                                  size: 18, color: Colors.indigo),
                              const SizedBox(width: 6),
                              Text(
                                "Start: ${formatDateTime(startTime)}",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          /// ATTENDANCE STREAM
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection("sessions")
                                .doc(sessionId)
                                .collection("attendance")
                                .snapshots(),
                            builder: (context, attSnap) {

                              if (attSnap.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              }

                              if (!attSnap.hasData ||
                                  attSnap.data!.docs.isEmpty) {
                                return Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF6F7FB),
                                    borderRadius:
                                        BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        height: 36,
                                        width: 36,
                                        decoration: BoxDecoration(
                                          color:
                                              Colors.red.withOpacity(0.12),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(Icons.close,
                                            color: Colors.red),
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
                                        "No attendance marked yet",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              final attendanceDocs = attSnap.data!.docs;

                              return Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [

                                  /// PRESENT COUNT
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.green.withOpacity(0.12),
                                      borderRadius:
                                          BorderRadius.circular(30),
                                    ),
                                    child: Text(
                                      "Present: ${attendanceDocs.length}",
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  /// STUDENT LIST
                                  ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: attendanceDocs.length,
                                    itemBuilder: (context, i) {

                                      final attData =
                                          attendanceDocs[i].data()
                                              as Map<String, dynamic>;

                                      final studentEmail =
                                          attData["studentEmail"] ??
                                              "Unknown";

                                      DateTime markedAt = DateTime.now();
                                      if (attData["markedAt"] != null) {
                                        markedAt =
                                            (attData["markedAt"]
                                                    as Timestamp)
                                                .toDate();
                                      }

                                      return Container(
                                        margin: const EdgeInsets.only(
                                            bottom: 10),
                                        padding:
                                            const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF6F7FB),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Row(
                                          children: [

                                            CircleAvatar(
                                              backgroundColor: Colors
                                                  .indigo
                                                  .withOpacity(0.15),
                                              child: const Icon(
                                                Icons.person,
                                                color: Colors.indigo,
                                              ),
                                            ),

                                            const SizedBox(width: 12),

                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .start,
                                                children: [
                                                  Text(
                                                    studentEmail,
                                                    style:
                                                        const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  Text(
                                                    "Marked: ${formatDateTime(markedAt)}",
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors
                                                          .grey.shade700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            const Icon(Icons.verified,
                                                color: Colors.green)
                                          ],
                                        ),
                                      );
                                    },
                                  )
                                ],
                              );
                            },
                          )
                        ],
                      ),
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