import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/booking_repository.dart';

class CreateBookingState {
  final bool isLoading;
  final String? error;
  final BookingModel? booking;

  const CreateBookingState({this.isLoading = false, this.error, this.booking});

  CreateBookingState copyWith({
    bool? isLoading,
    String? error,
    BookingModel? booking,
  }) =>
      CreateBookingState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
        booking: booking ?? this.booking,
      );
}

class CreateBookingNotifier extends StateNotifier<CreateBookingState> {
  final BookingRepository _repo;

  CreateBookingNotifier(this._repo) : super(const CreateBookingState());

  Future<BookingModel?> createBooking(Map<String, dynamic> params) async {
    state = state.copyWith(isLoading: true);
    try {
      final booking = await _repo.createBooking(
        propertyId: params['propertyId'],
        roomTypeId: params['roomTypeId'],
        checkIn: params['checkIn'],
        checkOut: params['checkOut'],
        guests: params['guests'] ?? 2,
        customerName: params['customerName'],
        phone: params['phone'],
        totalPrice: params['totalPrice'],
        propertyName: params['propertyName'],
        roomTypeName: params['roomTypeName'],
      );
      state = state.copyWith(isLoading: false, booking: booking);
      return booking;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }
}

final createBookingProvider =
    StateNotifierProvider<CreateBookingNotifier, CreateBookingState>((ref) {
  final repo = ref.watch(bookingRepositoryProvider);
  return CreateBookingNotifier(repo);
});

final myBookingsProvider = FutureProvider<List<BookingModel>>((ref) async {
  final repo = ref.watch(bookingRepositoryProvider);
  return repo.getMyBookings();
});

final bookingDetailProvider =
    FutureProvider.family<BookingModel, String>((ref, id) async {
  final repo = ref.watch(bookingRepositoryProvider);
  return repo.getBookingDetail(id);
});
