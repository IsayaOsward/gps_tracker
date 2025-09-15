import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:location/location.dart';
import 'package:map_tracker/firebase_options.dart';

import 'location_permission.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Live Train Tracking',
      home: const ModeSelector(),
    );
  }
}

/// Select whether this device is the train or a viewer
class ModeSelector extends StatelessWidget {
  const ModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Mode")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: const Text("Train Mode"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TrainMap(trainId: "train_1")),
                );
              },
            ),
            ElevatedButton(
              child: const Text("Viewer Mode"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ViewerMap(trainId: "train_1")),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// ------------------- TRAIN SIDE -------------------
class TrainMap extends StatefulWidget {
  final String trainId;
  const TrainMap({super.key, required this.trainId});

  @override
  State<TrainMap> createState() => _TrainMapState();
}

class _TrainMapState extends State<TrainMap> {
  final Location location = Location();
  LatLng? currentPosition;
  final destination = const LatLng(-6.214615, 35.811261); // Dar es Salaam

  Map<PolylineId, Polyline> polylines = {};
  String etaText = "";
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  GoogleMapController? mapController;

  @override
  void initState() {
    super.initState();
    _startLocationUpdates();
  }

  Future<void> _startLocationUpdates() async {
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) return;
    }

    PermissionStatus permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return;
    }

    location.onLocationChanged.listen((loc) async {
      if (loc.latitude != null && loc.longitude != null) {
        final pos = LatLng(loc.latitude!, loc.longitude!);
        if (!mounted) return;
        setState(() => currentPosition = pos);

        // Send live location to Firestore
        firestore.collection('trains').doc(widget.trainId).set({
          'location': GeoPoint(pos.latitude, pos.longitude),
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        // Update polyline + ETA
        await _updatePolyline(pos, destination);
      }
    });
  }

  Future<void> _updatePolyline(LatLng origin, LatLng destination) async {
    final polylinePoints = PolylinePoints(apiKey: apiKey);
    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(origin.latitude, origin.longitude),
        destination: PointLatLng(destination.latitude, destination.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      final coords = result.points.map((e) => LatLng(e.latitude, e.longitude)).toList();

      const id = PolylineId('route');
      final polyline = Polyline(
        polylineId: id,
        points: coords,
        color: Colors.blueAccent,
        width: 6,
      );

      setState(() {
        polylines[id] = polyline;
        etaText = result.durationTexts?[0] ?? "";
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Train Mode"),
            if (etaText.isNotEmpty)
              Text("ETA: $etaText", style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
      body: currentPosition == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
        initialCameraPosition:
        CameraPosition(target: currentPosition!, zoom: 19),
        polylines: Set<Polyline>.of(polylines.values),
        markers: {
          Marker(
            markerId: const MarkerId('train'),
            position: currentPosition!,
              icon: AssetMapBitmap("assets/train.png", width: 50, height: 50)
          ),
          Marker(
            markerId: const MarkerId('destination'),
            position: destination,
          ),
        },
        onMapCreated: (controller) => mapController = controller,
      ),
    );
  }
}

/// ------------------- VIEWER SIDE -------------------
class ViewerMap extends StatefulWidget {
  final String trainId;
  const ViewerMap({super.key, required this.trainId});

  @override
  State<ViewerMap> createState() => _ViewerMapState();
}

class _ViewerMapState extends State<ViewerMap> {
  LatLng? trainPosition;
  Map<PolylineId, Polyline> polylines = {};
  String etaText = "";
  final destination = const LatLng(-6.214615, 35.811261);
  GoogleMapController? mapController;

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance
        .collection('trains')
        .doc(widget.trainId)
        .snapshots()
        .listen((snapshot) async {
      if (snapshot.exists) {
        final data = snapshot.data()!;
        GeoPoint geo = data['location'];
        final newPos = LatLng(geo.latitude, geo.longitude);
        if(!mounted) return;
        setState(() => trainPosition = newPos);

        // animate camera
        mapController?.animateCamera(CameraUpdate.newLatLng(newPos));

        // update polyline + ETA
        await _updatePolyline(newPos, destination);
      }
    });
  }

  Future<void> _updatePolyline(LatLng origin, LatLng destination) async {
    final polylinePoints = PolylinePoints(apiKey: apiKey);
    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(origin.latitude, origin.longitude),
        destination: PointLatLng(destination.latitude, destination.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      final coords = result.points.map((e) => LatLng(e.latitude, e.longitude)).toList();

      const id = PolylineId('route');
      final polyline = Polyline(
        polylineId: id,
        points: coords,
        color: Colors.blueAccent,
        width: 6,
      );

      setState(() {
        polylines[id] = polyline;
        etaText = result.durationTexts?[0] ?? "";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Viewer Mode"),
            if (etaText.isNotEmpty)
              Text("ETA: $etaText", style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
      body: trainPosition == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
        initialCameraPosition:
        CameraPosition(target: trainPosition!, zoom: 19),
        polylines: Set<Polyline>.of(polylines.values),
        markers: {
          Marker(
            markerId: const MarkerId('train'),
            position: trainPosition!,
            icon: AssetMapBitmap("assets/train.png", width: 50, height: 50)
          ),
          Marker(
            markerId: const MarkerId('destination'),
            position: destination,
          ),
        },
        onMapCreated: (controller) => mapController = controller,
      ),
    );
  }
}
