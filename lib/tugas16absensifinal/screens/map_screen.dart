import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../providers/attendance_provider.dart';
import '../services/location_service.dart';
import '../widgets/primary_button.dart';

class MapScreen extends StatefulWidget {
  final bool isCheckIn;
  const MapScreen({super.key, required this.isCheckIn});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Position? _currentPosition;
  bool _isLoading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    try {
      final pos = await LocationService().getCurrentLocation();
      setState(() {
        _currentPosition = pos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMsg = e.toString();
        _isLoading = false;
      });
    }
  }

  void _validateAttendance() async {
    if (_currentPosition == null) return;
    
    final provider = Provider.of<AttendanceProvider>(context, listen: false);
    bool success;
    if (widget.isCheckIn) {
      success = await provider.checkIn(_currentPosition!.latitude, _currentPosition!.longitude);
    } else {
      success = await provider.checkOut(_currentPosition!.latitude, _currentPosition!.longitude);
    }

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.isCheckIn ? 'Absen Masuk Berhasil' : 'Absen Pulang Berhasil')),
        );
        Navigator.pop(context); // Back to Dashboard
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error ?? 'Terjadi kesalahan')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(widget.isCheckIn ? 'Validasi Absen Masuk' : 'Validasi Absen Pulang'),
        ),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMsg != null
              ? Center(child: Text(_errorMsg!))
              : Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                        zoom: 16,
                      ),
                      markers: {
                        Marker(
                          markerId: const MarkerId('current_location'),
                          position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                          infoWindow: const InfoWindow(title: 'Lokasi Anda'),
                        )
                      },
                      myLocationEnabled: true,
                    ),
                    Positioned(
                      bottom: 30,
                      left: 20,
                      right: 20,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Lokasi Ditemukan',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text('Lat: ${_currentPosition!.latitude}\nLng: ${_currentPosition!.longitude}'),
                              const SizedBox(height: 16),
                              Consumer<AttendanceProvider>(
                                builder: (context, provider, _) {
                                  return PrimaryButton(
                                    text: 'Validasi',
                                    isLoading: provider.isLoading,
                                    onPressed: _validateAttendance,
                                  );
                                }
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
