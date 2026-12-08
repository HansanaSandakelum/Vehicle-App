import '../models/journey_entry.dart';

/// SAMPLE journey entries, matching the mock trips' mileage.
/// Changeable lists, so add/delete work in mock mode.
class MockLogSheetStore {
  MockLogSheetStore._();

  static final Map<String, List<JourneyEntry>> journeys = _seed();

  static Map<String, List<JourneyEntry>> _seed() {
    final now = DateTime.now();
    DateTime day(int offset) => DateTime(now.year, now.month, now.day + offset);
    JourneyEntry j(
      String id,
      String trip,
      int dayOffset,
      String details,
      double start,
      double end,
    ) => JourneyEntry(
      id: id,
      tripId: trip,
      date: day(dayOffset),
      details: details,
      startMeter: start,
      endMeter: end,
    );

    return {
      '12': [
        j(
          'j1',
          '12',
          0,
          'BIA Katunayake → Kadawatha (guest pickup)',
          125430,
          125468,
        ),
      ],
      '11': [
        j('j2', '11', -1, 'Colombo 03 → Kandy', 125112, 125228),
        j('j3', '11', -1, 'Kandy → Nuwara Eliya Town', 125228, 125430),
      ],
      '9': [
        j('j4', '9', -4, 'Mount Lavinia → Ella Railway Station', 88210, 88485),
      ],
      '7': [
        j('j5', '7', -8, 'Kandy → Trincomalee Nilaveli Beach', 40250, 40468),
      ],
      '4': [j('j6', '4', -15, 'Colombo Airport Road → Bentota', 87990, 88102)],
    };
  }
}
