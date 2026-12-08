/// The 16 vehicle-out security checkpoints, in the web portal's order.
///
/// [key] is the server's key inside "items" of
/// GET/PUT /trips/{id}/security-check, e.g. {"items": {"oilLevel": true}}.
/// [fromKey] also accepts the label and small spelling differences.
enum InspectionCheckpoint {
  oilLevel('oilLevel', 'Oil Level'),
  fuelLevel('fuelLevel', 'Fuel Level'),
  waterLevel('waterLevel', 'Water Level'),
  batteryCondition('battery', 'Battery Condition'),
  bodyExterior('bodyExterior', 'Body Exterior'),
  lightsIndicators('lights', 'Lights & Indicators'),
  tyreCondition('tyreCondition', 'Tyre Condition'),
  spareWheel('spareWheel', 'Spare Wheel'),
  radioAudio('radioCassette', 'Radio / Audio'),
  interiorGlass('interiorGlass', 'Interior & Glass'),
  paSystem('paSystem', 'P.A. System'),
  wheelBrush('wheelBrush', 'Wheel Brush'),
  wheelNuts('wheelNuts', 'Wheel Nuts'),
  jackHandle('jack', 'Jack & Handle'),
  fireExtinguisher('fireExtinguisher', 'Fire Extinguisher'),
  passengerUmbrellas('umbrellas', 'Passenger Umbrellas');

  const InspectionCheckpoint(this.key, this.label);
  final String key;
  final String label;

  static InspectionCheckpoint? fromKey(String raw) {
    final wanted = _normalize(raw);
    for (final c in values) {
      if (_normalize(c.key) == wanted || _normalize(c.label) == wanted) {
        return c;
      }
    }
    return null;
  }

  /// "Lights & Indicators" → "lightsindicators"
  static String _normalize(String s) =>
      s.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
}
