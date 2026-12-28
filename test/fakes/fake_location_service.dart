import 'package:geolocator/geolocator.dart';
import 'package:aether_weather/services/location_service.dart';

class FakeLocationService extends LocationService {
  final Position? position;
  final Exception? error;

  FakeLocationService({this.position, this.error});

  @override
  Future<Position> getCurrentPosition() async {
    if (error != null) {
      throw error!;
    }

    if (position != null) {
      return position!;
    }

    throw Exception('Position simulée indisponible.');
  }
}
