import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';

class TrainJourney extends StatefulWidget {
  const TrainJourney({super.key});

  @override
  State<TrainJourney> createState() => _TrainJourneyState();
}

class _TrainJourneyState extends State<TrainJourney> {
  final locationController = Location();
  LatLng? currentPosition;

  // Set destination (mfano Dar)
  final destinationLocation = const LatLng(-6.314615, 36.811261);

  Map<PolylineId, Polyline> polylines = {};
  String estimatedArrival = ""; // ETA text

  @override
  void initState() {
    super.initState();
    _fetchLocationUpdates();
  }

  Future<void> _fetchLocationUpdates() async {
    bool serviceEnabled;
    PermissionStatus permissionGranted;

    serviceEnabled = await locationController.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await locationController.requestService();
      if (!serviceEnabled) return;
    }

    permissionGranted = await locationController.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await locationController.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return;
    }

    locationController.onLocationChanged.listen((locationData) async {
      if (locationData.latitude != null && locationData.longitude != null) {
        final newPosition =
        LatLng(locationData.latitude!, locationData.longitude!);

        setState(() {
          currentPosition = newPosition;
        });

        // update polyline + ETA kila location ikibadilika
        await _updatePolyline(newPosition, destinationLocation);
      }
    });
  }

  Future<void> _updatePolyline(
      LatLng origin, LatLng destination) async {
    final polylinePoints = PolylinePoints(
        apiKey:
        'AIzaSyDQz72mL0bI2Li-VJ2AAyFl78sB4UbQIMk'); // replace na api key sahihi

    PolylineResult result =
    await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(origin.latitude, origin.longitude),
        destination: PointLatLng(destination.latitude, destination.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      final polylineCoordinates = result.points
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();

      const id = PolylineId('polyline');
      final polyline = Polyline(
        polylineId: id,
        color: Colors.blueAccent,
        points: polylineCoordinates,
        width: 6,
      );

      // Update polyline na ETA
      setState(() {
        polylines[id] = polyline;
        estimatedArrival = result.durationTexts != null
            ? "ETA: ${result.durationTexts![0]}"
            : "";
      });
    } else {
      debugPrint("Polyline result empty: ${result.errorMessage}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: [
            const Text("Train Journey Tracker"),
            if (estimatedArrival.isNotEmpty)
              Text(
                estimatedArrival,
                style: const TextStyle(fontSize: 14),
              ),
          ],
        ),
      ),
      body: currentPosition == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
        initialCameraPosition:
        CameraPosition(zoom: 19, target: currentPosition!),
        myLocationEnabled: true,
        polylines: Set<Polyline>.of(polylines.values),
        markers: {
          Marker(
            markerId: const MarkerId("current"),
            position: currentPosition!,
            icon: BitmapDescriptor.defaultMarker,
          ),
          Marker(
            markerId: const MarkerId("destination"),
            position: destinationLocation,
          ),
        },
      ),
    );
  }
}
