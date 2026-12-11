import 'package:fe_sekty/data/models/location_model.dart';

/// Source of the user's current location.
///
/// The UI only depends on this interface. To connect a real backend or GPS
/// provider, implement it (e.g. `ApiLocationService`) and pass the instance to
/// `HomeScreen(locationService: ...)`; no UI code needs to change.
abstract interface class LocationService {
  /// Returns the user's current location. Throw on failure; the UI shows an
  /// error message and keeps the last known location.
  Future<LocationModel> getCurrentLocation();
}

/// Placeholder used until the real service is ready.
class MockLocationService implements LocationService {
  const MockLocationService();

  @override
  Future<LocationModel> getCurrentLocation() async {
    // Simulates network latency so the loading state is visible.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return const LocationModel(
      address: 'Abbas El Akkad, Nasr City',
      latitude: 30.0596,
      longitude: 31.3389,
    );
  }
}
