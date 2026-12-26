import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import 'location_service.dart';

class LocationManagerPage extends StatefulWidget {
  const LocationManagerPage({required this.service, super.key});

  final LocationService service;

  @override
  State<LocationManagerPage> createState() => _LocationManagerPageState();
}

class _LocationManagerPageState extends State<LocationManagerPage> {
  bool _isLoading = false;
  LocationFix? _location;
  String? _errorMessage;

  Future<void> _getLocation() async {
    setState(() {
      _isLoading = true;
      _location = null;
      _errorMessage = null;
    });

    try {
      final location = await widget.service.getCurrentLocation();
      if (!mounted) return;
      setState(() => _location = location);
    } on TimeoutException {
      if (!mounted) return;
      setState(
        () => _errorMessage =
            'The location request timed out. Check the signal or try again.',
      );
    } on LocationServiceDisabledException {
      if (!mounted) return;
      setState(
        () => _errorMessage =
            'Location services are turned off. Enable them and try again.',
      );
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('week6-location-page'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.my_location_outlined,
                      color: Color(0xFF245B52),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Current device location',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: const Color(0xFF183D37),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Request a one-time location reading. Your browser or Android '
                  'device will ask for permission when needed.',
                  style: TextStyle(color: Color(0xFF65766F), height: 1.45),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  key: const Key('get-current-location'),
                  onPressed: _isLoading ? null : _getLocation,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.location_searching),
                  label: Text(_isLoading ? 'Finding location...' : 'Get my location'),
                ),
                if (_isLoading) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(
                    key: Key('location-progress'),
                    minHeight: 6,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Waiting for permission and a location fix...',
                    style: TextStyle(color: Color(0xFF65766F)),
                  ),
                ],
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    key: const Key('location-error'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1EF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Color(0xFF9B2C2C),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
                if (_location case final location?) ...[
                  const SizedBox(height: 16),
                  _LocationResult(location: location),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Chrome uses the browser Geolocation API and requires a secure '
              'context (HTTPS or localhost) plus site permission. Android uses '
              'the device location provider and the OS location permission. '
              'Reported accuracy depends on the available hardware and signal.',
              style: TextStyle(color: Color(0xFF65766F), height: 1.45),
            ),
          ),
        ),
      ],
    );
  }
}

class _LocationResult extends StatelessWidget {
  const _LocationResult({required this.location});

  final LocationFix location;

  @override
  Widget build(BuildContext context) {
    final localTimestamp = location.timestamp.toLocal().toString();
    return Container(
      key: const Key('location-result'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF5F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Location received',
            style: TextStyle(
              color: Color(0xFF245B52),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _CoordinateLine(
            label: 'Latitude',
            value: location.latitude.toStringAsFixed(6),
          ),
          _CoordinateLine(
            label: 'Longitude',
            value: location.longitude.toStringAsFixed(6),
          ),
          _CoordinateLine(
            label: 'Accuracy',
            value: '±${location.accuracyMeters.toStringAsFixed(1)} m',
          ),
          const SizedBox(height: 6),
          Text(
            'Captured: $localTimestamp',
            style: const TextStyle(color: Color(0xFF65766F), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _CoordinateLine extends StatelessWidget {
  const _CoordinateLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF65766F)),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(
                color: Color(0xFF183D37),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
