import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/info_row.dart';
import '../../../data/models/vehicle.dart';

/// Vehicle number, model and passenger capacity.
class TripVehicleCard extends StatelessWidget {
  const TripVehicleCard({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final seats = vehicle.passengerCapacity;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          InfoRow(
            icon: Icons.directions_car_rounded,
            label: 'Vehicle number',
            value: vehicle.number,
          ),
          const Divider(),
          InfoRow(
            icon: Icons.airport_shuttle_rounded,
            label: 'Model',
            value: vehicle.model,
          ),
          const Divider(),
          InfoRow(
            icon: Icons.event_seat_rounded,
            label: 'Passenger capacity',
            value: seats == null ? null : '$seats passengers',
          ),
        ],
      ),
    );
  }
}
