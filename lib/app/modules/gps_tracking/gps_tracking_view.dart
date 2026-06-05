import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'gps_tracking_controller.dart';

class GpsTrackingView extends GetView<GpsTrackingController> {
  const GpsTrackingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Console'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              controller.stopRoute();
              Get.offAllNamed('/login');
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final veh = controller.allocatedVehicle.value;
        if (veh == null) {
          return const Center(child: Text("No vehicle allocated. Contact administrator."));
        }

        final isTracking = controller.isRouteActive.value;
        final pos = controller.currentPosition.value;

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // Vehicle profile card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        child: Icon(Icons.directions_bus, color: Theme.of(context).colorScheme.primary, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              veh.vehicleNumber,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                            ),
                            Text(
                              veh.routeId,
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                            Text(
                              'Capacity: ${veh.capacity} pupils',
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Status Indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: isTracking ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isTracking ? Colors.green : Colors.red,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isTracking ? Colors.green : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isTracking ? 'GPS TRACKING ONLINE' : 'ROUTE OFFLINE',
                      style: TextStyle(
                        color: isTracking ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Tracking Actions Buttons
              SizedBox(
                width: 200,
                height: 200,
                child: ElevatedButton(
                  onPressed: isTracking ? () => controller.stopRoute() : () => controller.startRoute(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isTracking ? Colors.red : Colors.green,
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 6,
                    shadowColor: isTracking ? Colors.redAccent : Colors.greenAccent,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(isTracking ? Icons.stop : Icons.play_arrow, size: 64),
                      const SizedBox(height: 8),
                      Text(
                        isTracking ? 'STOP ROUTE' : 'START ROUTE',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Live Coordinates readout card
              if (isTracking && pos != null)
                Card(
                  color: Theme.of(context).dividerColor.withOpacity(0.05),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text('Live Telemetry Coordinates', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text(pos.latitude.toStringAsFixed(5), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const Text('Latitude', style: TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                            Column(
                              children: [
                                Text(pos.longitude.toStringAsFixed(5), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const Text('Longitude', style: TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                            Column(
                              children: [
                                Text('${pos.speed.toStringAsFixed(1)} m/s', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const Text('Speed', style: TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(16.0),
                  child: const Text(
                    'Start your route to begin broadcasting coordinates to parents.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
              const SizedBox(height: 40),
            ],
          ),
        );
      }),
    );
  }
}
