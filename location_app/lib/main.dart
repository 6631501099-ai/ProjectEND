import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'firebase_options.dart';
import 'admin_dashboard.dart';
////////////////////////////////////////////////////////////
/// MAIN
////////////////////////////////////////////////////////////

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

////////////////////////////////////////////////////////////
/// APP
////////////////////////////////////////////////////////////

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Firebase.apps.isEmpty
          ? Firebase.initializeApp(
              options: DefaultFirebaseOptions.currentPlatform,
            )
          : Future.value(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: "Security Guard System",
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.red,
          ),
          home: const AuthCheck(),
        );
      },
    );
  }
}

////////////////////////////////////////////////////////////
/// AUTH CHECK
////////////////////////////////////////////////////////////

class AuthCheck extends StatelessWidget {
  const AuthCheck({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData) {
          return const RoleCheck();
        }

        return const LoginPage();
      },
    );
  }
}

////////////////////////////////////////////////////////////
/// ROLE CHECK
////////////////////////////////////////////////////////////

class RoleCheck extends StatelessWidget {
  const RoleCheck({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const LoginPage();
    }

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>?;

        final role = data?['role'] ?? 'guard';

        if (role == "admin") {
          return const AdminDashboard();
        }

        return const GuardPage();
      },
    );
  }
}

////////////////////////////////////////////////////////////
/// LOGIN PAGE
////////////////////////////////////////////////////////////

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;

  Future<void> login() async {
    try {
      setState(() => loading = true);

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login ไม่สำเร็จ"),
        ),
      );
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          ////////////////////////////////////////////////////////////
          /// BACKGROUND
          ////////////////////////////////////////////////////////////

          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(
                  "https://images.unsplash.com/photo-1519501025264-65ba15a82390",
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),

          Container(
            color: Colors.black.withOpacity(0.6),
          ),

          ////////////////////////////////////////////////////////////
          /// CONTENT
          ////////////////////////////////////////////////////////////

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.security,
                        size: 80,
                        color: Colors.red,
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Security Guard System",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 30),

                      TextField(
                        controller: email,
                        decoration: InputDecoration(
                          hintText: "Email",
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextField(
                        controller: password,
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: "Password",
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: loading ? null : login,
                          child: loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  "LOGIN",
                                  style: TextStyle(fontSize: 18),
                                ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterPage(),
                            ),
                          );
                        },
                        child: const Text("Create Account"),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// REGISTER PAGE
////////////////////////////////////////////////////////////

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  Future<void> register() async {
    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection("users")
          .doc(credential.user!.uid)
          .set({
        "name": name.text.trim(),
        "email": email.text.trim(),
        "role": "guard",
        "status": "offline",
      });

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("สมัครสมาชิกไม่สำเร็จ"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: "ชื่อ",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: email,
              decoration: const InputDecoration(
                labelText: "Email",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: register,
                child: const Text("REGISTER"),
              ),
            )
          ],
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// ADMIN PAGE
////////////////////////////////////////////////////////////

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: const Text("ADMIN DASHBOARD"),
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("locations")
            .where("isActive", isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data!.docs;

          Set<Marker> markers = {};

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;

            markers.add(
              Marker(
                markerId: MarkerId(doc.id),
                position: LatLng(
                  data['lat'],
                  data['lng'],
                ),
                infoWindow: InfoWindow(
                  title: data['name'] ?? "",
                  snippet: data['email'] ?? "",
                ),
              ),
            );
          }

          return Stack(
            children: [
              ////////////////////////////////////////////////////////////
              /// MAP
              ////////////////////////////////////////////////////////////

              GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: LatLng(13.736717, 100.523186),
                  zoom: 6,
                ),
                markers: markers,
              ),

              ////////////////////////////////////////////////////////////
              /// ONLINE GUARDS
              ////////////////////////////////////////////////////////////

              Positioned(
                top: 20,
                left: 20,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "ONLINE GUARDS : ${docs.length}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// GUARD PAGE
////////////////////////////////////////////////////////////

class GuardPage extends StatefulWidget {
  const GuardPage({super.key});

  @override
  State<GuardPage> createState() => _GuardPageState();
}

class _GuardPageState extends State<GuardPage> {
  StreamSubscription<Position>? stream;

  bool isWorking = false;

  Position? currentPosition;

  User? user;

  String name = "";
  
  final TextEditingController sosController = TextEditingController();

  @override
  void initState() {
    super.initState();

    user = FirebaseAuth.instance.currentUser;

    loadProfile();

    requestPermission();
  }

  ////////////////////////////////////////////////////////////
  /// LOAD PROFILE
  ////////////////////////////////////////////////////////////

  Future<void> loadProfile() async {
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .get();

    final data = doc.data();

    if (data != null) {
      setState(() {
        name = data['name'] ?? "";
      });
    }
  }

  ////////////////////////////////////////////////////////////
  /// PERMISSION
  ////////////////////////////////////////////////////////////

  Future<void> requestPermission() async {
    await Geolocator.requestPermission();
  }

  ////////////////////////////////////////////////////////////
  /// START WORK
  ////////////////////////////////////////////////////////////

  void startWork() async {
    setState(() {
      isWorking = true;
    });

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .update({
      "status": "working",
    });

    stream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((position) async {
      setState(() {
        currentPosition = position;
      });

await FirebaseFirestore.instance
    .collection("locations")
    .doc(user!.uid)
    .set({

  "name": name,
  "email": user!.email,

  "lat": position.latitude,
  "lng": position.longitude,

  //////////////////////////////////////////////////////
  /// ONLINE STATUS
  //////////////////////////////////////////////////////

  "isActive": true,

  //////////////////////////////////////////////////////
  /// LAST UPDATE
  //////////////////////////////////////////////////////

  "lastUpdate": FieldValue.serverTimestamp(),

}, SetOptions(merge: true));
    });
  }

  ////////////////////////////////////////////////////////////
  /// STOP WORK
  ////////////////////////////////////////////////////////////

  void stopWork() async {
    await stream?.cancel();

    await FirebaseFirestore.instance
        .collection("locations")
        .doc(user!.uid)
        .update({
      "isActive": false,
    });

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .update({
      "status": "offline",
    });

    setState(() {
      isWorking = false;
    });
  }

 ////////////////////////////////////////////////////////////
/// SOS
////////////////////////////////////////////////////////////

Future<void> sendSOS() async {

  try {

    ////////////////////////////////////////////////////////////
    /// CHECK LOCATION
    ////////////////////////////////////////////////////////////

    if (currentPosition == null) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orange,
          content: Text("ไม่พบตำแหน่ง GPS"),
        ),
      );

      return;
    }

    ////////////////////////////////////////////////////////////
    /// SEND SOS
    ////////////////////////////////////////////////////////////

    await FirebaseFirestore.instance
        .collection("sos")
        .add({

      "uid": user!.uid,

      "name": name,

      "email": user!.email ?? "",

      "lat": currentPosition!.latitude,

      "lng": currentPosition!.longitude,

      "status": "pending",

      "message": "เจ้าหน้าที่ต้องการความช่วยเหลือด่วน",

      "imageUrl": "",

      "timestamp": FieldValue.serverTimestamp(),
    });

    ////////////////////////////////////////////////////////////
    /// SUCCESS
    ////////////////////////////////////////////////////////////

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.red,
        content: Text("ส่ง SOS ไปยังแอดมินแล้ว"),
      ),
    );

  } catch (e) {

    ////////////////////////////////////////////////////////////
    /// ERROR
    ////////////////////////////////////////////////////////////

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.orange,
        content: Text("เกิดข้อผิดพลาด : $e"),
      ),
    );
  }
}
  ////////////////////////////////////////////////////////////
  /// DISPOSE
  ////////////////////////////////////////////////////////////

@override
void dispose() {
  stream?.cancel();
  sosController.dispose();
  super.dispose();
}

  ////////////////////////////////////////////////////////////
  /// UI
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: const Text("GUARD PANEL"),
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ////////////////////////////////////////////////////////////
            /// PROFILE CARD
            ////////////////////////////////////////////////////////////

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Colors.red,
                    Colors.black,
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.security,
                      size: 50,
                      color: Colors.red,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    user?.email ?? "",
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isWorking
                          ? Colors.green
                          : Colors.grey,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      isWorking
                          ? "กำลังปฏิบัติงาน"
                          : "ออฟไลน์",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 30),

            ////////////////////////////////////////////////////////////
            /// START STOP
            ////////////////////////////////////////////////////////////

            SizedBox(
              width: double.infinity,
              height: 65,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor:
                      isWorking ? Colors.grey : Colors.green,
                ),
                onPressed:
                    isWorking ? stopWork : startWork,
                icon: Icon(
                  isWorking
                      ? Icons.stop
                      : Icons.play_arrow,
                ),
                label: Text(
                  isWorking
                      ? "เลิกงาน"
                      : "เริ่มงาน",
                  style: const TextStyle(
                    fontSize: 22,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            

            TextField(
  controller: sosController,
  maxLines: 3,
  decoration: InputDecoration(
    hintText: "อธิบายเหตุการณ์ที่เกิดขึ้น...",
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
    ),
  ),
),

            ////////////////////////////////////////////////////////////
            /// SOS BUTTON
            ////////////////////////////////////////////////////////////

            SizedBox(
  width: double.infinity,
  height: 65,
  child: FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: Colors.red,
    ),
    onPressed: () async {

      final confirm = await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("ส่ง SOS ?"),
            content: const Text(
              "ต้องการแจ้งเหตุฉุกเฉินไปยังแอดมินหรือไม่",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text("ยกเลิก"),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: const Text("ส่ง SOS"),
              ),
            ],
          );
        },
      );

      if (confirm == true) {
final userData = await FirebaseFirestore.instance
    .collection("users")
    .doc(user!.uid)
    .get();

final data = userData.data();

await FirebaseFirestore.instance.collection("sos").add({
  "uid": user!.uid,
  "name": data?['name'] ?? user!.email,
  "email": user!.email ?? "",
  "lat": currentPosition?.latitude,
  "lng": currentPosition?.longitude,
  "message": sosController.text.trim(),
  "status": "pending",
  "timestamp": FieldValue.serverTimestamp(),
});

        sosController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("ส่ง SOS แล้ว"),
          ),
        );
      }
    },
    icon: const Icon(Icons.warning),
    label: const Text(
      "SOS EMERGENCY",
      style: TextStyle(fontSize: 22),
    ),
  ),
),

            ////////////////////////////////////////////////////////////
            /// LOCATION
            ////////////////////////////////////////////////////////////

            if (currentPosition != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on),
                  title: const Text("Current Location"),
                  subtitle: Text(
                    "${currentPosition!.latitude}, ${currentPosition!.longitude}",
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}