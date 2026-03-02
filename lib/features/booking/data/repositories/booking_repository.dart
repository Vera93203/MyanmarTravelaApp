import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/mock_data.dart';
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
    // Mock:
    await Future.delayed(const Duration(seconds: 1));
    final id = 'BK${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    return BookingModel(
      id: id,
      propertyId: propertyId,
      propertyName: propertyName,
      roomTypeId: roomTypeId,
      roomTypeName: roomTypeName,
      checkIn: checkIn,
      checkOut: checkOut,
      guests: guests,
      customerName: customerName,
      phone: phone,
      totalPrice: totalPrice,
      status: 'confirmed',
    );

    // Real API:
    // try {
    //   final resp = await _client.dio.post('/bookings', data: { ... });
    //   return BookingModel.fromJson(resp.data);
    // } catch (e) { throw ApiException.fromDioError(e); }
  }

  Future<List<BookingModel>> getMyBookings() async {
    // Mock:
    await Future.delayed(const Duration(milliseconds: 700));
    return MockData.myBookings;

    // Real API:
    // try {
    //   final resp = await _client.dio.get('/bookings/my');
    //   return (resp.data as List).map((e) => BookingModel.fromJson(e)).toList();
    // } catch (e) { throw ApiException.fromDioError(e); }
  }

  Future<BookingModel> getBookingDetail(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return MockData.myBookings.firstWhere(
      (b) => b.id == id,
      orElse: () => MockData.myBookings.first,
    );
  }
}
