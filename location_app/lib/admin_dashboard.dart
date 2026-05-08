// 🔥 IMPORT
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

////////////////////////////////////////////////////////////
/// ADMIN DASHBOARD
////////////////////////////////////////////////////////////

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() =>
      _AdminDashboardState();
}

class _AdminDashboardState
    extends State<AdminDashboard> {

  ////////////////////////////////////////////////////////////
  /// VARIABLES
  ////////////////////////////////////////////////////////////

  String search = "";

  GoogleMapController? mapController;

  ////////////////////////////////////////////////////////////
  /// LOGOUT
  ////////////////////////////////////////////////////////////

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }

  ////////////////////////////////////////////////////////////
  /// BUILD
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF5F7FB),

      body: Row(
        children: [

          //////////////////////////////////////////////////////
          /// SIDEBAR
          //////////////////////////////////////////////////////

          Container(
            width: 240,

            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF8E0E00),
                  Color(0xFF1F1C18),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),

            child: Column(
              children: [

                const SizedBox(height: 60),

                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.security,
                    color: Colors.red,
                    size: 45,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "MFU SECURITY",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 50),

                menu(Icons.dashboard, "Dashboard"),
                menu(Icons.map, "Live Tracking"),
                menu(Icons.warning, "SOS Alerts"),
                menu(Icons.people, "Guards"),
                menu(Icons.history, "Logs"),

                const Spacer(),

                Padding(
                  padding: const EdgeInsets.all(20),

                  child: SizedBox(
                    width: double.infinity,
                    height: 50,

                    child: FilledButton.icon(

                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),

                      onPressed: logout,

                      icon: const Icon(Icons.logout),

                      label: const Text("Logout"),
                    ),
                  ),
                ),
              ],
            ),
          ),

          //////////////////////////////////////////////////////
          /// MAIN CONTENT
          //////////////////////////////////////////////////////

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  //////////////////////////////////////////////////
                  /// TITLE
                  //////////////////////////////////////////////////

                  const Text(
                    "Admin Dashboard",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),
                  StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance
      .collection("sos")
      .orderBy("timestamp", descending: true)
      .snapshots(),
  builder: (context, snapshot) {

    if (!snapshot.hasData) {
      return const SizedBox();
    }

    final docs = snapshot.data!.docs;

    if (docs.isEmpty) {
      return const SizedBox();
    }

    final data = docs.first.data() as Map<String, dynamic>;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            "🚨 SOS ALERT",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            "Name: ${data['name']}",
            style: const TextStyle(color: Colors.white),
          ),

          Text(
            "Message: ${data['message']}",
            style: const TextStyle(color: Colors.white),
          ),

          const SizedBox(height: 10),

          Row(
            children: [

              Expanded(
                child: FilledButton(
                  onPressed: () {},
                  child: const Text("OPEN MAP"),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () {
                    FirebaseFirestore.instance
                        .collection("sos")
                        .doc(docs.first.id)
                        .update({
                      "status": "accepted",
                    });
                  },
                  child: const Text("ACCEPT"),
                ),
              ),
            ],
          )
        ],
      ),
    );
  },
),

                  //////////////////////////////////////////////////
                  /// SEARCH
                  //////////////////////////////////////////////////

                  TextField(
                    onChanged: (value) {
                      setState(() {
                        search = value;
                      });
                    },

                    decoration: InputDecoration(
                      hintText:
                          "Search guard email...",

                      prefixIcon:
                          const Icon(Icons.search),

                      filled: true,
                      fillColor: Colors.white,

                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(18),

                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  //////////////////////////////////////////////////
                  /// ONLINE COUNT
                  //////////////////////////////////////////////////

                  StreamBuilder<QuerySnapshot>(

                    stream: FirebaseFirestore
                        .instance
                        .collection("locations")
                        .snapshots(),

                    builder: (context, snapshot) {

                      if (!snapshot.hasData) {
                        return const SizedBox();
                      }

                      int onlineCount = 0;

                      for (var doc
                          in snapshot.data!.docs) {

                        final data =
                            doc.data()
                                as Map<String, dynamic>;

                        final lastUpdate =
                            data['lastUpdate'];

                        if (lastUpdate == null) {
                          continue;
                        }

                        final time =
                            (lastUpdate as Timestamp)
                                .toDate();

                        final diff =
                            DateTime.now()
                                .difference(time)
                                .inSeconds;

                        if (diff <= 60) {
                          onlineCount++;
                        }
                      }

                      return Container(
                        width: double.infinity,

                        padding:
                            const EdgeInsets.all(20),

                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius:
                              BorderRadius.circular(
                                  20),
                        ),

                        child: Row(
                          children: [

                            const Icon(
                              Icons.people,
                              color: Colors.white,
                              size: 32,
                            ),

                            const SizedBox(width: 12),

                            Text(
                              "$onlineCount Guards Online",

                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

//////////////////////////////////////////////////
/// SOS ALERT REALTIME
//////////////////////////////////////////////////

StreamBuilder<QuerySnapshot>(

stream: FirebaseFirestore.instance
    .collection("sos")
    .where("status", isEqualTo: "pending")
    .orderBy("timestamp", descending: true)
    .snapshots(),
  builder: (context, snapshot) {

    if (!snapshot.hasData) {
      return const SizedBox();
    }

    final sosDocs = snapshot.data!.docs;

    if (sosDocs.isEmpty) {
      return const SizedBox();
    }

    final latest =
        sosDocs.first.data()
            as Map<String, dynamic>;

    return Container(

      width: double.infinity,

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius:
            BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          //////////////////////////////////////////////////////
          /// TITLE
          //////////////////////////////////////////////////////

          Row(
            children: [

              const Icon(
                Icons.warning,
                color: Colors.white,
                size: 40,
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Text(
                  "🚨 SOS ALERT FROM ${latest['name']}",

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////////
          /// DETAILS
          //////////////////////////////////////////////////////

          Text(
            "Email : ${latest['email']}",

            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            "Latitude : ${latest['lat']}",

            style: const TextStyle(
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            "Longitude : ${latest['lng']}",

            style: const TextStyle(
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            "Status : ${latest['status']}",
            

            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
  "Message : ${latest['message'] ?? ''}",
  style: const TextStyle(
    color: Colors.white,
    fontSize: 16,
  ),
),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////////
          /// BUTTON
          //////////////////////////////////////////////////////

          Row(
            children: [

              Expanded(
                child: FilledButton.icon(

                  style: FilledButton.styleFrom(
                    backgroundColor:
                        Colors.black,
                  ),

                  onPressed: () {

                    //////////////////////////////////////////////////
                    /// MOVE MAP
                    //////////////////////////////////////////////////

                    mapController?.animateCamera(
                      CameraUpdate.newLatLngZoom(
                        LatLng(
                          latest['lat'],
                          latest['lng'],
                        ),
                        18,
                      ),
                    );
                  },

                  icon: const Icon(Icons.map),

                  label: const Text(
                    "OPEN LOCATION",
                  ),
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: FilledButton.icon(

                  style: FilledButton.styleFrom(
                    backgroundColor:
                        Colors.green,
                  ),

                  onPressed: () async {
  await FirebaseFirestore.instance
      .collection("sos")
      .doc(sosDocs.first.id)
      .update({
    "status": "accepted",
  });
},

                  icon: const Icon(
                    Icons.check,
                  ),

                  label: const Text(
                    "ACCEPT",
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  },
),

const SizedBox(height: 20),

                  //////////////////////////////////////////////////
                  /// MAP + TABLE
                  //////////////////////////////////////////////////

                  Expanded(
                    child: Row(
                      children: [

                        //////////////////////////////////////////////////////
                        /// MAP
                        //////////////////////////////////////////////////////

                        Expanded(
                          flex: 2,

                          child: Container(

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius:
                                  BorderRadius.circular(
                                      24),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withOpacity(0.05),

                                  blurRadius: 10,
                                ),
                              ],
                            ),

                            child: Stack(
                              children: [

                                //////////////////////////////////////////////////////
                                /// MAP STREAM
                                //////////////////////////////////////////////////////

                                StreamBuilder<
                                    QuerySnapshot>(

                                  stream: FirebaseFirestore
                                      .instance
                                      .collection(
                                          "locations")
                                      .snapshots(),

                                  builder:
                                      (context, snapshot) {

                                    if (!snapshot
                                        .hasData) {

                                      return const Center(
                                        child:
                                            CircularProgressIndicator(),
                                      );
                                    }

                                    final docs =
                                        snapshot.data!.docs;

                                    Set<Marker> markers =
                                        {};

                                    for (var doc
                                        in docs) {

                                      final data =
                                          doc.data()
                                              as Map<
                                                  String,
                                                  dynamic>;

                                      final lastUpdate =
                                          data[
                                              'lastUpdate'];

                                      if (lastUpdate ==
                                          null) {
                                        continue;
                                      }

                                      final time =
                                          (lastUpdate
                                                  as Timestamp)
                                              .toDate();

                                      final diff =
                                          DateTime.now()
                                              .difference(
                                                  time)
                                              .inSeconds;

                                      //////////////////////////////////////////////////
                                      /// OFFLINE
                                      //////////////////////////////////////////////////

                                      if (diff > 60) {
                                        continue;
                                      }

                                      //////////////////////////////////////////////////
                                      /// SEARCH
                                      //////////////////////////////////////////////////

                                      final email =
                                          (data['email'] ??
                                                  "")
                                              .toString()
                                              .toLowerCase();

                                      if (!email.contains(
                                          search
                                              .toLowerCase())) {
                                        continue;
                                      }

                                      //////////////////////////////////////////////////
                                      /// AUTO FOCUS
                                      //////////////////////////////////////////////////

                                      if (markers
                                          .isEmpty) {

                                        Future.delayed(
                                          const Duration(
                                              milliseconds:
                                                  500),
                                          () {

                                            mapController
                                                ?.animateCamera(
                                              CameraUpdate
                                                  .newLatLng(
                                                LatLng(
                                                  data[
                                                      'lat'],
                                                  data[
                                                      'lng'],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      }

                                      //////////////////////////////////////////////////
                                      /// MARKER
                                      //////////////////////////////////////////////////

                                      markers.add(

                                        Marker(
                                          markerId:
                                              MarkerId(
                                                  doc.id),

                                          position:
                                              LatLng(
                                            data['lat'],
                                            data['lng'],
                                          ),

                                          infoWindow:
                                              InfoWindow(
                                            title:
                                                data['name'] ??
                                                    "",

                                            snippet:
                                                "ONLINE",
                                          ),
                                        ),
                                      );
                                    }

                                    return ClipRRect(
                                      borderRadius:
                                          BorderRadius
                                              .circular(
                                                  24),

                                      child: GoogleMap(

                                        onMapCreated:
                                            (controller) {

                                          mapController =
                                              controller;
                                        },

                                        initialCameraPosition:
                                            const CameraPosition(
                                          target: LatLng(
                                              20.044,
                                              99.894),
                                          zoom: 14,
                                        ),

                                        markers: markers,

                                        //////////////////////////////////////////////////////
                                        /// MAP FEATURES
                                        //////////////////////////////////////////////////////

                                        myLocationEnabled:
                                            true,

                                        myLocationButtonEnabled:
                                            true,

                                        zoomControlsEnabled:
                                            true,

                                        zoomGesturesEnabled:
                                            true,

                                        scrollGesturesEnabled:
                                            true,

                                        rotateGesturesEnabled:
                                            true,

                                        tiltGesturesEnabled:
                                            true,

                                        compassEnabled:
                                            true,

                                        mapToolbarEnabled:
                                            true,
                                      ),
                                    );
                                  },
                                ),

                                //////////////////////////////////////////////////////
                                /// FULLSCREEN BUTTON
                                //////////////////////////////////////////////////////

                                Positioned(
                                  top: 20,
                                  right: 20,

                                  child:
                                      FloatingActionButton(

                                    mini: true,

                                    backgroundColor:
                                        Colors.white,

                                    onPressed: () async {

                                      final snapshot =
                                          await FirebaseFirestore
                                              .instance
                                              .collection(
                                                  "locations")
                                              .get();

                                      Set<Marker>
                                          markers = {};

                                      for (var doc
                                          in snapshot
                                              .docs) {

                                        final data =
                                            doc.data();

                                        markers.add(
                                          Marker(
                                            markerId:
                                                MarkerId(
                                                    doc.id),

                                            position:
                                                LatLng(
                                              data['lat'],
                                              data['lng'],
                                            ),

                                            infoWindow:
                                                InfoWindow(
                                              title:
                                                  data[
                                                      'name'],
                                            ),
                                          ),
                                        );
                                      }

                                      Navigator.push(
                                        context,

                                        MaterialPageRoute(
                                          builder: (_) =>
                                              FullMapPage(
                                            markers:
                                                markers,
                                          ),
                                        ),
                                      );
                                    },

                                    child: const Icon(
                                      Icons.fullscreen,
                                      color:
                                          Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 20),

                        //////////////////////////////////////////////////////
                        /// ONLINE TABLE
                        //////////////////////////////////////////////////////

                        Expanded(
                          child: Container(

                            padding:
                                const EdgeInsets.all(
                                    20),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius:
                                  BorderRadius.circular(
                                      24),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withOpacity(0.05),

                                  blurRadius: 10,
                                ),
                              ],
                            ),

                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                const Text(
                                  "Online Guards",

                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(
                                    height: 20),

                                Expanded(
                                  child: StreamBuilder<
                                      QuerySnapshot>(

                                    stream:
                                        FirebaseFirestore
                                            .instance
                                            .collection(
                                                "locations")
                                            .snapshots(),

                                    builder: (context,
                                        snapshot) {

                                      if (!snapshot
                                          .hasData) {

                                        return const Center(
                                          child:
                                              CircularProgressIndicator(),
                                        );
                                      }

                                      final docs =
                                          snapshot
                                              .data!
                                              .docs;

                                      List<
                                              Map<String,
                                                  dynamic>>
                                          onlineGuards =
                                          [];

                                      for (var doc
                                          in docs) {

                                        final data =
                                            doc.data()
                                                as Map<
                                                    String,
                                                    dynamic>;

                                        final lastUpdate =
                                            data[
                                                'lastUpdate'];

                                        if (lastUpdate ==
                                            null) {
                                          continue;
                                        }

                                        final time =
                                            (lastUpdate
                                                    as Timestamp)
                                                .toDate();

                                        final diff =
                                            DateTime.now()
                                                .difference(
                                                    time)
                                                .inSeconds;

                                        if (diff > 60) {
                                          continue;
                                        }

                                        final email =
                                            (data['email'] ??
                                                    "")
                                                .toString()
                                                .toLowerCase();

                                        if (!email.contains(
                                            search
                                                .toLowerCase())) {
                                          continue;
                                        }

                                        onlineGuards
                                            .add({

                                          ...data,

                                          "diff": diff,
                                        });
                                      }

                                      if (onlineGuards
                                          .isEmpty) {

                                        return const Center(
                                          child: Text(
                                            "No guards online",
                                          ),
                                        );
                                      }

                                      return ListView
                                          .builder(

                                        itemCount:
                                            onlineGuards
                                                .length,

                                        itemBuilder:
                                            (context,
                                                index) {

                                          final data =
                                              onlineGuards[
                                                  index];

                                          return Card(

                                            child:
                                                ListTile(

                                              leading:
                                                  CircleAvatar(

                                                backgroundColor:
                                                    data['diff'] <= 15
                                                        ? Colors.green
                                                        : Colors.orange,

                                                child:
                                                    const Icon(
                                                  Icons.security,
                                                  color:
                                                      Colors.white,
                                                ),
                                              ),

                                              title:
                                                  Text(
                                                data['name'] ??
                                                    "",
                                              ),

                                              subtitle:
                                                  Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,

                                                children: [

                                                  Text(
                                                    data['email'] ??
                                                        "",
                                                  ),

                                                  Text(
                                                    "Lat: ${data['lat']}",
                                                  ),

                                                  Text(
                                                    "Lng: ${data['lng']}",
                                                  ),

                                                  Text(
                                                    "Updated ${data['diff']}s ago",

                                                    style:
                                                        const TextStyle(
                                                      color:
                                                          Colors.green,

                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              trailing:
                                                  Container(

                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal:
                                                      14,
                                                  vertical:
                                                      8,
                                                ),

                                                decoration:
                                                    BoxDecoration(

                                                  color:
                                                      data['diff'] <= 15
                                                          ? Colors.green
                                                          : Colors.orange,

                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          30),
                                                ),

                                                child:
                                                    const Text(
                                                  "ONLINE",

                                                  style:
                                                      TextStyle(
                                                    color:
                                                        Colors.white,

                                                    fontWeight:
                                                        FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// MENU
  ////////////////////////////////////////////////////////////

  Widget menu(IconData icon, String title) {

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 10,
      ),

      child: Row(
        children: [

          Icon(
            icon,
            color: Colors.white70,
          ),

          const SizedBox(width: 12),

          Text(
            title,

            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// FULL MAP PAGE
////////////////////////////////////////////////////////////

class FullMapPage extends StatelessWidget {

  final Set<Marker> markers;

  const FullMapPage({
    super.key,
    required this.markers,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text(
          "Live Fullscreen Map",
        ),
      ),

      body: GoogleMap(

        initialCameraPosition:
            const CameraPosition(
          target: LatLng(20.044, 99.894),
          zoom: 15,
        ),

        markers: markers,

        myLocationEnabled: true,
        myLocationButtonEnabled: true,

        zoomControlsEnabled: true,
        zoomGesturesEnabled: true,

        scrollGesturesEnabled: true,
        rotateGesturesEnabled: true,
        tiltGesturesEnabled: true,

        compassEnabled: true,
        mapToolbarEnabled: true,
      ),
    );
  }
}