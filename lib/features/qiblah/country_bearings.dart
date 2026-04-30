import 'qiblah_bearing.dart';

/// A single reference point (country capital or major city) used by the
/// Qiblah info sheet to show the qiblah bearing and distance from there.
class CountryBearing {
  const CountryBearing({
    required this.country,
    required this.city,
    required this.latitude,
    required this.longitude,
  });

  final String country;
  final String city;
  final double latitude;
  final double longitude;

  double get bearingDeg =>
      QiblahBearing.forLocation(latitude: latitude, longitude: longitude);

  int get distanceKm => QiblahBearing
      .distanceKmToMecca(latitude: latitude, longitude: longitude)
      .round();
}

/// Alphabetical reference list of countries with qiblah bearings computed
/// on demand. Kept to 80 well-known capitals / major cities — enough to
/// sanity-check your own bearing against a known value.
const List<CountryBearing> countryBearings = <CountryBearing>[
  CountryBearing(country: 'Afghanistan', city: 'Kabul', latitude: 34.5553, longitude: 69.2075),
  CountryBearing(country: 'Albania', city: 'Tirana', latitude: 41.3275, longitude: 19.8187),
  CountryBearing(country: 'Algeria', city: 'Algiers', latitude: 36.7538, longitude: 3.0588),
  CountryBearing(country: 'Argentina', city: 'Buenos Aires', latitude: -34.6037, longitude: -58.3816),
  CountryBearing(country: 'Australia', city: 'Sydney', latitude: -33.8688, longitude: 151.2093),
  CountryBearing(country: 'Austria', city: 'Vienna', latitude: 48.2082, longitude: 16.3738),
  CountryBearing(country: 'Azerbaijan', city: 'Baku', latitude: 40.4093, longitude: 49.8671),
  CountryBearing(country: 'Bahrain', city: 'Manama', latitude: 26.2285, longitude: 50.5860),
  CountryBearing(country: 'Bangladesh', city: 'Dhaka', latitude: 23.8103, longitude: 90.4125),
  CountryBearing(country: 'Belgium', city: 'Brussels', latitude: 50.8503, longitude: 4.3517),
  CountryBearing(country: 'Bosnia', city: 'Sarajevo', latitude: 43.8563, longitude: 18.4131),
  CountryBearing(country: 'Brazil', city: 'São Paulo', latitude: -23.5505, longitude: -46.6333),
  CountryBearing(country: 'Brunei', city: 'Bandar Seri Begawan', latitude: 4.9031, longitude: 114.9398),
  CountryBearing(country: 'Canada', city: 'Toronto', latitude: 43.6532, longitude: -79.3832),
  CountryBearing(country: 'Chad', city: "N'Djamena", latitude: 12.1348, longitude: 15.0557),
  CountryBearing(country: 'China', city: 'Beijing', latitude: 39.9042, longitude: 116.4074),
  CountryBearing(country: 'Denmark', city: 'Copenhagen', latitude: 55.6761, longitude: 12.5683),
  CountryBearing(country: 'Djibouti', city: 'Djibouti', latitude: 11.5886, longitude: 43.1456),
  CountryBearing(country: 'Egypt', city: 'Cairo', latitude: 30.0444, longitude: 31.2357),
  CountryBearing(country: 'Ethiopia', city: 'Addis Ababa', latitude: 9.0320, longitude: 38.7469),
  CountryBearing(country: 'Finland', city: 'Helsinki', latitude: 60.1699, longitude: 24.9384),
  CountryBearing(country: 'France', city: 'Paris', latitude: 48.8566, longitude: 2.3522),
  CountryBearing(country: 'Gambia', city: 'Banjul', latitude: 13.4549, longitude: -16.5790),
  CountryBearing(country: 'Germany', city: 'Berlin', latitude: 52.5200, longitude: 13.4050),
  CountryBearing(country: 'Ghana', city: 'Accra', latitude: 5.6037, longitude: -0.1870),
  CountryBearing(country: 'Greece', city: 'Athens', latitude: 37.9838, longitude: 23.7275),
  CountryBearing(country: 'Guinea', city: 'Conakry', latitude: 9.6412, longitude: -13.5784),
  CountryBearing(country: 'India', city: 'Delhi', latitude: 28.6139, longitude: 77.2090),
  CountryBearing(country: 'Indonesia', city: 'Jakarta', latitude: -6.2088, longitude: 106.8456),
  CountryBearing(country: 'Iran', city: 'Tehran', latitude: 35.6892, longitude: 51.3890),
  CountryBearing(country: 'Iraq', city: 'Baghdad', latitude: 33.3152, longitude: 44.3661),
  CountryBearing(country: 'Ireland', city: 'Dublin', latitude: 53.3498, longitude: -6.2603),
  CountryBearing(country: 'Italy', city: 'Rome', latitude: 41.9028, longitude: 12.4964),
  CountryBearing(country: 'Japan', city: 'Tokyo', latitude: 35.6762, longitude: 139.6503),
  CountryBearing(country: 'Jordan', city: 'Amman', latitude: 31.9454, longitude: 35.9284),
  CountryBearing(country: 'Kazakhstan', city: 'Astana', latitude: 51.1694, longitude: 71.4491),
  CountryBearing(country: 'Kenya', city: 'Nairobi', latitude: -1.2921, longitude: 36.8219),
  CountryBearing(country: 'Kuwait', city: 'Kuwait City', latitude: 29.3759, longitude: 47.9774),
  CountryBearing(country: 'Kyrgyzstan', city: 'Bishkek', latitude: 42.8746, longitude: 74.5698),
  CountryBearing(country: 'Lebanon', city: 'Beirut', latitude: 33.8938, longitude: 35.5018),
  CountryBearing(country: 'Libya', city: 'Tripoli', latitude: 32.8872, longitude: 13.1913),
  CountryBearing(country: 'Malaysia', city: 'Kuala Lumpur', latitude: 3.1390, longitude: 101.6869),
  CountryBearing(country: 'Maldives', city: 'Malé', latitude: 4.1755, longitude: 73.5093),
  CountryBearing(country: 'Mali', city: 'Bamako', latitude: 12.6392, longitude: -8.0029),
  CountryBearing(country: 'Mauritania', city: 'Nouakchott', latitude: 18.0735, longitude: -15.9582),
  CountryBearing(country: 'Mexico', city: 'Mexico City', latitude: 19.4326, longitude: -99.1332),
  CountryBearing(country: 'Morocco', city: 'Rabat', latitude: 34.0209, longitude: -6.8416),
  CountryBearing(country: 'Netherlands', city: 'Amsterdam', latitude: 52.3676, longitude: 4.9041),
  CountryBearing(country: 'New Zealand', city: 'Auckland', latitude: -36.8485, longitude: 174.7633),
  CountryBearing(country: 'Niger', city: 'Niamey', latitude: 13.5117, longitude: 2.1251),
  CountryBearing(country: 'Nigeria', city: 'Abuja', latitude: 9.0765, longitude: 7.3986),
  CountryBearing(country: 'Norway', city: 'Oslo', latitude: 59.9139, longitude: 10.7522),
  CountryBearing(country: 'Oman', city: 'Muscat', latitude: 23.5880, longitude: 58.3829),
  CountryBearing(country: 'Pakistan', city: 'Islamabad', latitude: 33.6844, longitude: 73.0479),
  CountryBearing(country: 'Palestine', city: 'Al-Quds / Jerusalem', latitude: 31.7683, longitude: 35.2137),
  CountryBearing(country: 'Philippines', city: 'Manila', latitude: 14.5995, longitude: 120.9842),
  CountryBearing(country: 'Poland', city: 'Warsaw', latitude: 52.2297, longitude: 21.0122),
  CountryBearing(country: 'Portugal', city: 'Lisbon', latitude: 38.7223, longitude: -9.1393),
  CountryBearing(country: 'Qatar', city: 'Doha', latitude: 25.2854, longitude: 51.5310),
  CountryBearing(country: 'Russia', city: 'Moscow', latitude: 55.7558, longitude: 37.6173),
  CountryBearing(country: 'Saudi Arabia', city: 'Riyadh', latitude: 24.7136, longitude: 46.6753),
  CountryBearing(country: 'Senegal', city: 'Dakar', latitude: 14.7167, longitude: -17.4677),
  CountryBearing(country: 'Singapore', city: 'Singapore', latitude: 1.3521, longitude: 103.8198),
  CountryBearing(country: 'Somalia', city: 'Mogadishu', latitude: 2.0469, longitude: 45.3182),
  CountryBearing(country: 'South Africa', city: 'Johannesburg', latitude: -26.2041, longitude: 28.0473),
  CountryBearing(country: 'South Korea', city: 'Seoul', latitude: 37.5665, longitude: 126.9780),
  CountryBearing(country: 'Spain', city: 'Madrid', latitude: 40.4168, longitude: -3.7038),
  CountryBearing(country: 'Sri Lanka', city: 'Colombo', latitude: 6.9271, longitude: 79.8612),
  CountryBearing(country: 'Sudan', city: 'Khartoum', latitude: 15.5007, longitude: 32.5599),
  CountryBearing(country: 'Sweden', city: 'Stockholm', latitude: 59.3293, longitude: 18.0686),
  CountryBearing(country: 'Switzerland', city: 'Zürich', latitude: 47.3769, longitude: 8.5417),
  CountryBearing(country: 'Syria', city: 'Damascus', latitude: 33.5138, longitude: 36.2765),
  CountryBearing(country: 'Tajikistan', city: 'Dushanbe', latitude: 38.5598, longitude: 68.7870),
  CountryBearing(country: 'Tanzania', city: 'Dar es Salaam', latitude: -6.7924, longitude: 39.2083),
  CountryBearing(country: 'Thailand', city: 'Bangkok', latitude: 13.7563, longitude: 100.5018),
  CountryBearing(country: 'Tunisia', city: 'Tunis', latitude: 36.8065, longitude: 10.1815),
  CountryBearing(country: 'Türkiye', city: 'Istanbul', latitude: 41.0082, longitude: 28.9784),
  CountryBearing(country: 'Turkmenistan', city: 'Ashgabat', latitude: 37.9601, longitude: 58.3261),
  CountryBearing(country: 'UAE', city: 'Dubai', latitude: 25.2048, longitude: 55.2708),
  CountryBearing(country: 'Uganda', city: 'Kampala', latitude: 0.3476, longitude: 32.5825),
  CountryBearing(country: 'United Kingdom', city: 'London', latitude: 51.5074, longitude: -0.1278),
  CountryBearing(country: 'United States', city: 'New York', latitude: 40.7128, longitude: -74.0060),
  CountryBearing(country: 'Uzbekistan', city: 'Tashkent', latitude: 41.2995, longitude: 69.2401),
  CountryBearing(country: 'Yemen', city: "Sanaʿā", latitude: 15.3694, longitude: 44.1910),
];
