import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'firebase_options.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // ถ้ามีอยู่แล้วก็ไม่ต้องทำอะไร
  }

  runApp(const MyApp());
}

////////////////////////////////////////////////////////////
/// APP
////////////////////////////////////////////////////////////

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const AuthCheck(),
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
            body: Center(child: CircularProgressIndicator()),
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
    if (user == null) return const LoginPage();

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>?;
        final role = data?['role'] ?? 'guard';

        if (role == "admin") {
          return const AdminPage();
        } else {
          return const GuardPage();
        }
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

  Future<void> login() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login ไม่สำเร็จ")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            TextField(
              controller: email,
              decoration: const InputDecoration(labelText: "Email"),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: password,
              decoration: const InputDecoration(labelText: "Password"),
              obscureText: true,
            ),

            const SizedBox(height: 20),

            FilledButton(
              onPressed: login,
              child: const Text("Login"),
            ),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegisterPage(),
                  ),
                );
              },
              child: const Text("Register"),
            )
          ],
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// REGISTER
////////////////////////////////////////////////////////////

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final email = TextEditingController();
  final password = TextEditingController();

  Future<void> register() async {

    final credential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.text.trim(),
      password: password.text.trim(),
    );

    await FirebaseFirestore.instance
        .collection('users')
        .doc(credential.user!.uid)
        .set({
      'email': email.text.trim(),
      'role': 'guard',
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: email),
            TextField(controller: password, obscureText: true),
            const SizedBox(height: 20),
            FilledButton(onPressed: register, child: const Text("Register"))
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
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminMapPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('locations')
            .where('isActive', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("ไม่มี รปภ ออนไลน์"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final data = docs[index].data() as Map<String, dynamic>;

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.security),
                  title: Text(data['email'] ?? ""),
                  subtitle: Text(
                      "Lat: ${data['lat']}  Lng: ${data['lng']}"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// ADMIN MAP PAGE
////////////////////////////////////////////////////////////

class AdminMapPage extends StatelessWidget {
  const AdminMapPage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Live Map")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('locations')
            .where('isActive', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          Set<Marker> markers = {};

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;

            markers.add(
              Marker(
                markerId: MarkerId(doc.id),
                position: LatLng(data['lat'], data['lng']),
                infoWindow: InfoWindow(title: data['email']),
              ),
            );
          }

          return GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(13.736717, 100.523186),
              zoom: 6,
            ),
            markers: markers,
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

  StreamSubscription<Position>? _stream;
  bool isWorking = false;
  Position? position;
  User? user;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    await Geolocator.requestPermission();
  }

  void start() {

    setState(() => isWorking = true);

    _stream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((p) async {

      setState(() => position = p);

      await FirebaseFirestore.instance
          .collection('locations')
          .doc(user!.uid)
          .set({
        "lat": p.latitude,
        "lng": p.longitude,
        "email": user!.email,
        "isActive": true,
        "timestamp": FieldValue.serverTimestamp(),
      });
    });
  }

  void stop() async {

    await _stream?.cancel();

    await FirebaseFirestore.instance
        .collection('locations')
        .doc(user!.uid)
        .update({"isActive": false});

    setState(() => isWorking = false);
  }

  @override
  void dispose() {
    _stream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Guard Panel"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: Center(
        child: FilledButton.icon(
          onPressed: isWorking ? stop : start,
          icon: Icon(isWorking ? Icons.stop : Icons.play_arrow),
          label: Text(isWorking ? "เลิกงาน" : "เริ่มงาน"),
        ),
      ),
    );
  }
}