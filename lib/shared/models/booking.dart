enum BookingStatus { upcoming, completed, cancelled }

class Booking {
  final String id;
  final String propertyId;
  final String propertyName;
  final String propertyImage;
  final String roomTypeName;
  final DateTime checkin;
  final DateTime checkout;
  final int guests;
  final double totalPrice;
  final String customerName;
  final String phone;
  final BookingStatus status;
  final String? city;

  const Booking({
    required this.id,
    required this.propertyId,
    required this.propertyName,
    required this.propertyImage,
    required this.roomTypeName,
    required this.checkin,
    required this.checkout,
    required this.guests,
    required this.totalPrice,
    required this.customerName,
    required this.phone,
    required this.status,
    this.city,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String,
        propertyId: json['propertyId'] as String,
        propertyName: json['propertyName'] as String,
        propertyImage: json['propertyImage'] as String? ?? '',
        roomTypeName: json['roomTypeName'] as String,
        checkin: DateTime.parse(json['checkIn'] as String),
        checkout: DateTime.parse(json['checkOut'] as String),
        guests: (json['guests'] as num).toInt(),
        totalPrice: (json['totalPrice'] as num).toDouble(),
        customerName: json['customerName'] as String,
        phone: json['phone'] as String,
        status: BookingStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => BookingStatus.upcoming,
        ),
        city: json['city'] as String?,
      );
}

class CreateBookingRequest {
  final String propertyId;
  final String roomTypeId;
  final String checkin;
  final String checkout;
  final int guests;
  final String customerName;
  final String phone;

  const CreateBookingRequest({
    required this.propertyId,
    required this.roomTypeId,
    required this.checkin,
    required this.checkout,
    required this.guests,
    required this.customerName,
    required this.phone,
  });

  Map<String, dynamic> toJsonMap() => {
        'propertyId': propertyId,
        'roomTypeId': roomTypeId,
        'checkin': checkin,
        'checkout': checkout,
        'guests': guests,
        'customerName': customerName,
        'phone': phone,
      };
}
