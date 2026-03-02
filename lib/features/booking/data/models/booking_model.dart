class BookingModel {
  final String id;
  final String propertyId;
  final String propertyName;
  final String roomTypeId;
  final String roomTypeName;
  final String checkIn;
  final String checkOut;
  final int guests;
  final String customerName;
  final String phone;
  final int totalPrice;
  final String status;
  final String? propertyImage;

  const BookingModel({
    required this.id,
    required this.propertyId,
    required this.propertyName,
    required this.roomTypeId,
    required this.roomTypeName,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.customerName,
    required this.phone,
    required this.totalPrice,
    required this.status,
    this.propertyImage,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel(
        id: json['id'] as String,
        propertyId: json['propertyId'] as String,
        propertyName: json['propertyName'] as String,
        roomTypeId: json['roomTypeId'] as String,
        roomTypeName: json['roomTypeName'] as String,
        checkIn: json['checkIn'] as String,
        checkOut: json['checkOut'] as String,
        guests: (json['guests'] as num).toInt(),
        customerName: json['customerName'] as String,
        phone: json['phone'] as String,
        totalPrice: (json['totalPrice'] as num).toInt(),
        status: json['status'] as String,
        propertyImage: json['propertyImage'] as String?,
      );
}
