import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/language_select/presentation/screens/language_select_screen.dart';
import '../../features/auth/presentation/screens/phone_login_screen.dart';
import '../../features/auth/presentation/screens/otp_verify_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/properties/presentation/screens/results_screen.dart';
import '../../features/properties/presentation/screens/property_detail_screen.dart';
import '../../features/booking/presentation/screens/room_select_screen.dart';
import '../../features/booking/presentation/screens/checkout_screen.dart';
import '../../features/booking/presentation/screens/booking_confirmation_screen.dart';
import '../../features/my_bookings/presentation/screens/my_bookings_screen.dart';
import '../../features/my_bookings/presentation/screens/booking_detail_screen.dart';
import '../storage/storage_service.dart';

class AppRoutes {
  static const String languageSelect = '/language-select';
  static const String phoneLogin = '/login';
  static const String otpVerify = '/otp-verify';
  static const String search = '/search';
  static const String results = '/results';
  static const String myBookings = '/my-bookings';
  static const String checkout = '/checkout';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.languageSelect,
    routes: [
      GoRoute(
        path: AppRoutes.languageSelect,
        builder: (context, state) => const LanguageSelectScreen(),
      ),
      GoRoute(
        path: AppRoutes.phoneLogin,
        builder: (context, state) => const PhoneLoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.otpVerify,
        builder: (context, state) {
          final phone = state.extra as String;
          return OtpVerifyScreen(phone: phone);
        },
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.results,
        builder: (context, state) {
          final params = state.extra as Map<String, dynamic>;
          return ResultsScreen(searchParams: params);
        },
      ),
      GoRoute(
        path: '/property/:id',
        builder: (context, state) {
          final propertyId = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>?;
          return PropertyDetailScreen(
              propertyId: propertyId, searchParams: extra ?? {});
        },
      ),
      GoRoute(
        path: '/property/:id/rooms',
        builder: (context, state) {
          final propertyId = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>?;
          return RoomSelectScreen(
              propertyId: propertyId, searchParams: extra ?? {});
        },
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) {
          final params = state.extra as Map<String, dynamic>;
          return CheckoutScreen(checkoutParams: params);
        },
      ),
      GoRoute(
        path: '/confirmation/:bookingId',
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId']!;
          return BookingConfirmationScreen(bookingId: bookingId);
        },
      ),
      GoRoute(
        path: AppRoutes.myBookings,
        builder: (context, state) => const MyBookingsScreen(),
      ),
      GoRoute(
        path: '/my-bookings/:id',
        builder: (context, state) {
          final bookingId = state.pathParameters['id']!;
          return BookingDetailScreen(bookingId: bookingId);
        },
      ),
    ],
    errorBuilder: (context, state) => const SearchScreen(),
  );
});
