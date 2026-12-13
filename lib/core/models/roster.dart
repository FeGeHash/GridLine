import 'driver.dart';

// Formula 1's 2026 reserve roster and Abu Dhabi Young Driver Test entrants.
// The same driver can hold both roles.
const reserveRoster = {
  'aron': ('Paul', 'Aron', 'Alpine'),
  'browning': ('Luke', 'Browning', 'Williams'),
  'crawford': ('Jak', 'Crawford', 'Aston Martin'),
  'doohan': ('Jack', 'Doohan', 'Haas'),
  'fornaroli': ('Leonardo', 'Fornaroli', 'McLaren'),
  'giovinazzi': ('Antonio', 'Giovinazzi', 'Ferrari'),
  'hirakawa': ('Ryo', 'Hirakawa', 'Haas'),
  'iwasa': ('Ayumu', 'Iwasa', 'Racing Bulls'),
  'maini': ('Kush', 'Maini', 'Alpine'),
  'oward': ('Pato', "O'Ward", 'McLaren'),
  'tsunoda': ('Yuki', 'Tsunoda', 'Red Bull'),
  'vandoorne': ('Stoffel', 'Vandoorne', 'Aston Martin'),
  'vesti': ('Fred', 'Vesti', 'Mercedes'),
  'zhou': ('Guanyu', 'Zhou', 'Cadillac'),
};
const testRoster = {
  'beganovic': ('Dino', 'Beganovic', 'Ferrari'),
  'boya': ('Mari', 'Boya', 'Aston Martin'),
  'browning': ('Luke', 'Browning', 'Williams'),
  'drugovich': ('Felipe', 'Drugovich', 'Cadillac'),
  'fornaroli': ('Leonardo', 'Fornaroli', 'McLaren'),
  'hirakawa': ('Ryo', 'Hirakawa', 'Haas'),
  'iwasa': ('Ayumu', 'Iwasa', 'Red Bull'),
  'mini': ('Gabriele', 'Mini', 'Alpine'),
  'slater': ('Freddie', 'Slater', 'Audi'),
  'tsolov': ('Nikola', 'Tsolov', 'Racing Bulls'),
  'vesti': ('Fred', 'Vesti', 'Mercedes'),
};

Driver? rosterDriver(String id) {
  final entry = reserveRoster[id] ?? testRoster[id];
  if (entry == null) return null;
  return Driver(
      driverId: id,
      givenName: entry.$1,
      familyName: entry.$2,
      constructorName: entry.$3,
      constructorId: entry.$3.toLowerCase().replaceAll(' ', '_'));
}
