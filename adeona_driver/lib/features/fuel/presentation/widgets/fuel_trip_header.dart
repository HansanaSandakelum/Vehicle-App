import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../trips/data/models/trip.dart';
import '../../../trips/presentation/widgets/trip_info_strip.dart';

/// Top of Log Fuel: Trip no. | Vehicle | Tank capacity.
class FuelTripHeader extends StatelessWidget {
  const FuelTripHeader({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final tank = trip.vehicle.tankCapacityLitres;
    return TripInfoStrip(
      items: [
        TripInfoItem(
          Icons.confirmation_number_outlined,
          'Trip',
          trip.tripNumber,
        ),
        TripInfoItem(
          Icons.directions_car_outlined,
          'Vehicle',
          trip.vehicle.number,
        ),
        TripInfoItem(
          Icons.local_gas_station_outlined,
          'Tank',
          tank == null ? 'Unknown' : AppFormat.litres(tank),
        ),
      ],
    );
  }
}
