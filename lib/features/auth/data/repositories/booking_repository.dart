import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/booking_model.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  final dio = ref.watch(dioClientProvider);
  return BookingRepository(dio);
});

class BookingRepository {
  final DioClient _client;

  BookingRepository(this._client);

  Future<BookingModel> createBooking({
    required String propertyId,
    required String roomTypeId,
    required String checkIn,
    required String checkOut,
    required int guests,
    required String customerName,
    required String phone,
    required int totalPrice,
    required String propertyName,
    required String roomTypeName,
  }) async {
    try {
      final resp = await _client.dio.post('/bookings', data: {
        'propertyId': propertyId,
        'roomTypeId': roomTypeId,
        'checkIn': checkIn,
        'checkOut': checkOut,
        'guests': guests,
        'customerName': customerName,
        'phone': phone,
      });
      return _mapBooking(resp.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<BookingModel>> getMyBookings() async {
    try {
      final resp = await _client.dio.get('/bookings/my');
      return (resp.data as List<dynamic>)
          .map((e) => _mapBooking(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<BookingModel> getBookingDetail(String id) async {
    try {
      final resp = await _client.dio.get('/bookings/$id');
      return _mapBooking(resp.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  BookingModel _mapBooking(Map<String, dynamic> b) {
    return BookingModel(
      id: b['id'] as String,
      propertyId: b['propertyId'] as String,
      propertyName: b['propertyName'] as String? ?? '',
      roomTypeId: b['roomTypeId'] as String,
      roomTypeName: b['roomTypeName'] as String? ?? '',
      checkIn: b['checkIn'] as String,
      checkOut: b['checkOut'] as String,
      guests: (b['guests'] as num).toInt(),
      customerName: b['customerName'] as String,
      phone: b['customerPhone'] as String? ?? b['phone'] as String? ?? '',
      totalPrice: (b['grandTotal'] as num?)?.toInt() ??
          (b['totalPrice'] as num?)?.toInt() ?? 0,
      status: b['status'] as String? ?? 'confirmed',
      propertyImage: b['propertyImage'] as String?,
    );
  }
}
```

Save **(Cmd+S)**.

---

Now hot restart the app in your terminal:
```
R