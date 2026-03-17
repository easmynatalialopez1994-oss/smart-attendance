
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'login_screen.dart';
import 'create_session_screen.dart';
import 'sessions_list_screen.dart';
import 'attendance_report_screen.dart';
import 'teacher_analytics_screen.dart';

class TeacherHome extends StatelessWidget {
  const TeacherHome({super.key});

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 12,
              offset: Offset(0, 6),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 16, color: Colors.grey.shade500),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? "Teacher";

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      body: SafeArea(
        child: Column(
          children: [

            /// HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo, Colors.blue],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [

                      Container(
                        height: 46,
                        width: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.school,
                            color: Colors.white, size: 26),
                      ),

                      const SizedBox(width: 12),

                      const Expanded(
                        child: Text(
                          "Teacher Dashboard",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      IconButton(
                        onPressed: () => logout(context),
                        icon: const Icon(Icons.logout, color: Colors.white),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Logged in as: $userEmail",
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            /// MENU
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                children: [

                  const Text(
                    "Quick Actions",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// CREATE SESSION
                  _menuCard(
                    icon: Icons.add_circle_outline,
                    title: "Create Session",
                    subtitle: "Create a new attendance session",
                    color: Colors.indigo,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreateSessionScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  /// VIEW SESSIONS
                  _menuCard(
                    icon: Icons.list_alt,
                    title: "View My Sessions",
                    subtitle: "See all sessions created by you",
                    color: Colors.deepPurple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SessionsListScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  /// GENERATE QR
                  _menuCard(
                    icon: Icons.qr_code_2,
                    title: "Generate QR Code",
                    subtitle: "Generate QR for students",
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SessionsListScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  /// ATTENDANCE REPORT
                  _menuCard(
                    icon: Icons.bar_chart_rounded,
                    title: "Attendance Report",
                    subtitle: "Check attendance records",
                    color: Colors.green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const AttendanceReportScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  /// ATTENDANCE ANALYTICS (NEW)
                  _menuCard(
                    icon: Icons.analytics,
                    title: "Attendance Analytics",
                    subtitle: "View attendance charts and trends",
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const TeacherAnalyticsScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  /// LOGOUT
                  _menuCard(
                    icon: Icons.logout,
                    title: "Logout",
                    subtitle: "Sign out from teacher account",
                    color: Colors.red,
                    onTap: () => logout(context),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
