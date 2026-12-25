/// MOCK DATA ONLY. Replaced by the API in Stages 4-7.
library;

/// A planned location. It has no latency or load because no server exists.
class MockServer {
  const MockServer(this.city, this.country);
  final String city, country;
  String get label => '$city, $country';
}

const mockServers = [
  MockServer('London', 'UK'),
  MockServer('New York', 'US'),
  MockServer('Lagos', 'NG'),
  MockServer('Accra', 'GH'),
];

/// Invented sample usage in MB, Monday to Sunday.
const mockDailyUsageMb = [120, 260, 90, 310, 180, 420, 150];

/// Proposed free cap; not yet approved.
const mockCapMb = 3072;
