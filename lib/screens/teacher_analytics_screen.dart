
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TeacherAnalyticsScreen extends StatefulWidget {
  const TeacherAnalyticsScreen({super.key});

  @override
  State<TeacherAnalyticsScreen> createState() => _TeacherAnalyticsScreenState();
}

class _TeacherAnalyticsScreenState extends State<TeacherAnalyticsScreen> {

  List<Map<String, dynamic>> analytics = [];

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {

    final sessions =
        await FirebaseFirestore.instance.collection("sessions").get();

    List<Map<String, dynamic>> temp = [];

    for (var session in sessions.docs) {

      final data = session.data();
      final subject = data["subject"] ?? "Session";

      final attendance = await FirebaseFirestore.instance
          .collection("sessions")
          .doc(session.id)
          .collection("attendance")
          .get();

      final count = attendance.docs.length;

      temp.add({
        "subject": subject,
        "count": count,
      });
    }

    setState(() {
      analytics = temp;
    });
  }

  Widget buildBar(int count) {

    double width = count * 40.0;

    return Container(
      height: 12,
      width: width,
      decoration: BoxDecoration(
        color: Colors.indigo,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      appBar: AppBar(
        title: const Text("Attendance Analytics"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: analytics.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: analytics.length,
              itemBuilder: (context, index) {

                final item = analytics[index];
                final subject = item["subject"];
                final count = item["count"];

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 8,
                        offset: Offset(0,4),
                      )
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [

                          const Icon(Icons.menu_book,
                              color: Colors.indigo),

                          const SizedBox(width: 8),

                          Text(
                            subject,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const Spacer(),

                          Text(
                            "$count students",
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [

                          buildBar(count),

                          const SizedBox(width: 10),

                          Text(
                            "$count",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                    ],
                  ),
                );
              },
            ),
    );
  }
}

