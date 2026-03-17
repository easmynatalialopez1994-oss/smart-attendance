
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class StudentScanQRScreen extends StatefulWidget {
  const StudentScanQRScreen({super.key});

  @override
  State<StudentScanQRScreen> createState() => _StudentScanQRScreenState();
}

class _StudentScanQRScreenState extends State<StudentScanQRScreen>
    with SingleTickerProviderStateMixin {

  final TextEditingController manualController = TextEditingController();
  final MobileScannerController scannerController = MobileScannerController();

  bool isMarking = false;
  bool isFlashOn = false;
  bool alreadyScanned = false;

  late AnimationController scanAnimation;

  @override
  void initState() {
    super.initState();

    scanAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  Future<void> markAttendance(String sessionId) async {

    sessionId = sessionId.trim();

    if (sessionId.isEmpty) {
      showMsg("Session ID cannot be empty ❌");
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showMsg("Student not logged in ❌");
      return;
    }

    setState(() => isMarking = true);

    try {

      final sessionDoc = await FirebaseFirestore.instance
          .collection("sessions")
          .doc(sessionId)
          .get();

      if (!sessionDoc.exists) {
        showMsg("Invalid Session ID ❌");
        setState(() => isMarking = false);
        return;
      }

      final attendanceRef = FirebaseFirestore.instance
          .collection("sessions")
          .doc(sessionId)
          .collection("attendance")
          .doc(user.uid);

      final already = await attendanceRef.get();

      if (already.exists) {
        showMsg("Attendance already marked ✅");
        setState(() => isMarking = false);
        return;
      }

      await attendanceRef.set({
        "studentId": user.uid,
        "studentEmail": user.email ?? "",
        "markedAt": FieldValue.serverTimestamp(),
      });

      showMsg("Attendance Marked Successfully ✅");

    } catch (e) {

      showMsg("Error: $e");

    }

    setState(() => isMarking = false);
  }

  void showMsg(String msg) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );

  }

  @override
  void dispose() {

    manualController.dispose();
    scannerController.dispose();
    scanAnimation.dispose();

    super.dispose();

  }

  @override
  Widget build(BuildContext context) {

    final userEmail =
        FirebaseAuth.instance.currentUser?.email ?? "Student";

    return Scaffold(

      backgroundColor: const Color(0xFFF6F8FF),

      appBar: AppBar(

        backgroundColor: Colors.indigo,
        title: const Text("Scan QR"),

        actions: [

          IconButton(

            icon: Icon(
              isFlashOn ? Icons.flash_on : Icons.flash_off,
            ),

            onPressed: () {

              scannerController.toggleTorch();

              setState(() {
                isFlashOn = !isFlashOn;
              });

            },

          )

        ],

      ),

      body: SingleChildScrollView(

        child: Column(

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

                    "Logged in as: $userEmail",

                    style: const TextStyle(color: Colors.white70),

                  ),

                  const SizedBox(height: 6),

                  const Text(

                    "Point your camera at the QR code to mark attendance.",

                    style: TextStyle(color: Colors.white70),

                  ),

                ],

              ),

            ),

            const SizedBox(height: 20),

            /// SCANNER CARD
            Padding(

              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: Card(

                elevation: 6,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),

                child: ClipRRect(

                  borderRadius: BorderRadius.circular(18),

                  child: SizedBox(

                    height: 320,

                    child: Stack(

                      children: [

                        /// CAMERA
                        MobileScanner(

                          controller: scannerController,

                          onDetect: (capture) async {

                            if (alreadyScanned) return;

                            try {

                             final barcode = capture.barcodes.first;

final code = barcode.rawValue;

print("Scanned QR value: $code");

if (code == null || code.isEmpty) return;

alreadyScanned = true;

// 🔹 Convert QR string into Map
final data = Uri.splitQueryString(code);

// 🔹 Extract sessionId
final sessionId = data['sessionId'];

if (sessionId == null || sessionId.isEmpty) {
  showMsg("Invalid QR format ❌");
  alreadyScanned = false;
  return;
}

// 🔹 Send only sessionId to Firestore
await markAttendance(sessionId);

                              await Future.delayed(
                                  const Duration(seconds: 3));

                              alreadyScanned = false;

                            } catch (e) {

                              debugPrint("Scanner error $e");

                            }

                          },

                        ),

                        /// SCAN BOX
                        Center(

                          child: Container(

                            width: 220,
                            height: 220,

                            decoration: BoxDecoration(

                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),

                              borderRadius:
                                  BorderRadius.circular(16),

                            ),

                          ),

                        ),

                        /// SCAN LINE
                        AnimatedBuilder(

                          animation: scanAnimation,

                          builder: (context, child) {

                            return Positioned(

                              top: 100 + (scanAnimation.value * 120),

                              left: 80,
                              right: 80,

                              child: Container(

                                height: 3,

                                color: Colors.redAccent,

                              ),

                            );

                          },

                        ),

                        /// INFO
                        Positioned(

                          bottom: 12,
                          left: 12,
                          right: 12,

                          child: Container(

                            padding: const EdgeInsets.all(10),

                            decoration: BoxDecoration(

                              color:
                                  Colors.black.withOpacity(0.6),

                              borderRadius:
                                  BorderRadius.circular(14),

                            ),

                            child: const Text(

                              "If camera is blank on emulator, use Manual Input below 👇",

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),

                            ),

                          ),

                        )

                      ],

                    ),

                  ),

                ),

              ),

            ),

            const SizedBox(height: 20),

            /// MANUAL ENTRY
            Padding(

              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: Card(

                elevation: 4,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),

                child: Padding(

                  padding: const EdgeInsets.all(18),

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      const Text(

                        "Manual Session ID ✍️",

                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),

                      ),

                      const SizedBox(height: 10),

                      TextField(

                        controller: manualController,

                        decoration: InputDecoration(

                          hintText:
                              "Paste Session ID here...",

                          prefixIcon:
                              const Icon(Icons.key),

                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(14),
                          ),

                        ),

                      ),

                      const SizedBox(height: 14),

                      SizedBox(

                        width: double.infinity,
                        height: 50,

                        child: ElevatedButton.icon(

                          style: ElevatedButton.styleFrom(

                            backgroundColor: Colors.indigo,

                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),

                          ),

                          onPressed: isMarking
                              ? null
                              : () {
                                  markAttendance(
                                      manualController.text);
                                },

                          icon: isMarking

                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )

                              : const Icon(
                                  Icons.check_circle),

                          label: Text(

                            isMarking
                                ? "Marking..."
                                : "MARK ATTENDANCE",

                            style: const TextStyle(
                                fontWeight: FontWeight.bold),

                          ),

                        ),

                      )

                    ],

                  ),

                ),

              ),

            ),

            const SizedBox(height: 30)

          ],

        ),

      ),

    );
  }
}

