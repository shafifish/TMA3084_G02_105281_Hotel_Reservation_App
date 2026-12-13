/// One hotel, as stored in the Firestore `hotels` collection.
class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.pricePerNight,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String city;
  final int pricePerNight;
  final double latitude;
  final double longitude;

  factory Hotel.fromMap(String id, Map<String, dynamic> data) {
    return Hotel(
      id: id,
      name: (data['name'] ?? '') as String,
      city: (data['city'] ?? '') as String,
      pricePerNight: (data['pricePerNight'] as num?)?.toInt() ?? 0,
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'name': name,
        'city': city,
        'pricePerNight': pricePerNight,
        'latitude': latitude,
        'longitude': longitude,
      };
}

/// One booking, as stored in the Firestore `reservations` collection.
class Reservation {
  const Reservation({
    required this.id,
    required this.hotelId,
    required this.guestName,
    required this.phone,
    required this.checkIn,
    required this.guests,
    required this.roomType,
  });

  final String id;
  final String hotelId;
  final String guestName;
  final String phone;
  final DateTime checkIn;
  final int guests;
  final String roomType;

  factory Reservation.fromMap(String id, Map<String, dynamic> data) {
    final Object? raw = data['checkIn'];
    return Reservation(
      id: id,
      hotelId: (data['hotelId'] ?? '') as String,
      guestName: (data['guestName'] ?? '') as String,
      phone: (data['phone'] ?? '') as String,
      checkIn: raw is String
          ? DateTime.tryParse(raw) ?? DateTime(1970)
          : DateTime(1970),
      guests: (data['guests'] as num?)?.toInt() ?? 1,
      roomType: (data['roomType'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'hotelId': hotelId,
        'guestName': guestName,
        'phone': phone,
        'checkIn': checkIn.toIso8601String(),
        'guests': guests,
        'roomType': roomType,
      };
}
