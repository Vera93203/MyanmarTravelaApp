import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/network_image_widget.dart';
import '../../../../features/booking/data/models/booking_model.dart';
import '../../../../features/booking/presentation/providers/booking_provider.dart';

class BookingDetailScreen extends ConsumerWidget {
  final String bookingId;
  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(bookingDetailProvider(bookingId));
    return Scaffold(
      appBar: AppBar(title: Text('booking_detail'.tr())),
      body: bookingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorWidget(message: e.toString()),
        data: (booking) => _BookingDetailContent(booking: booking),
      ),
    );
  }
}

class _BookingDetailContent extends StatelessWidget {
  final BookingModel booking;
  const _BookingDetailContent({required this.booking});

  @override
  Widget build(BuildContext context) {
    final nights = DateFormatter.nightsBetween(
      DateFormatter.fromApi(booking.checkIn),
      DateFormatter.fromApi(booking.checkOut),
    );
    final statusColor = switch (booking.status) {
      'confirmed' => AppColors.success,
      'pending' => AppColors.accent,
      'cancelled' => AppColors.error,
      _ => AppColors.textSecondary,
    };
    final subtotal = (booking.totalPrice / 1.05).round();
    final taxes = booking.totalPrice - subtotal;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  booking.status == 'confirmed'
                      ? Icons.check_circle
                      : booking.status == 'pending'
                          ? Icons.hourglass_empty
                          : Icons.cancel,
                  color: statusColor,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.status.toUpperCase(),
                        style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    Text('Booking ID: ${booking.id}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (booking.propertyImage != null)
            NetworkImageWidget(
              url: booking.propertyImage!,
              height: 180,
              width: double.infinity,
              borderRadius: BorderRadius.circular(12),
            ),
          const SizedBox(height: 16),

          _DetailCard(
            title: 'Property',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.propertyName,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(booking.roomTypeName,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          _DetailCard(
            title: 'Stay Details',
            child: Column(children: [
              _Row('check_in'.tr(),
                  DateFormatter.toDisplay(DateFormatter.fromApi(booking.checkIn))),
              _Row('check_out'.tr(),
                  DateFormatter.toDisplay(DateFormatter.fromApi(booking.checkOut))),
              _Row('Nights', '$nights'),
              _Row('guests'.tr(), '${booking.guests} guests'),
            ]),
          ),
          const SizedBox(height: 12),

          _DetailCard(
            title: 'guest_info'.tr(),
            child: Column(children: [
              _Row('full_name'.tr(), booking.customerName),
              _Row('phone_number'.tr(), booking.phone),
            ]),
          ),
          const SizedBox(height: 12),

          _DetailCard(
            title: 'price_breakdown'.tr(),
            child: Column(children: [
              _Row('Subtotal', CurrencyFormatter.formatMMK(subtotal)),
              _Row('taxes_fees'.tr() + ' (5%)',
                  CurrencyFormatter.formatMMK(taxes)),
              const Divider(),
              _Row('total'.tr(),
                  CurrencyFormatter.formatMMK(booking.totalPrice),
                  isHighlight: true),
              _Row('payment'.tr(), 'pay_at_property'.tr()),
            ]),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _DetailCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;
  const _Row(this.label, this.value, {this.isHighlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontWeight:
                        isHighlight ? FontWeight.bold : FontWeight.w600,
                    color: isHighlight
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontSize: isHighlight ? 16 : 13)),
          ),
        ],
      ),
    );
  }
}
