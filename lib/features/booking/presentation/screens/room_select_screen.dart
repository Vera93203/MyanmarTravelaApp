import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/network_image_widget.dart';
import '../../../properties/data/models/property_model.dart';
import '../../../properties/presentation/providers/properties_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class RoomSelectScreen extends ConsumerWidget {
  final String propertyId;
  final Map<String, dynamic> searchParams;

  const RoomSelectScreen({
    super.key,
    required this.propertyId,
    required this.searchParams,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(
      propertyDetailProvider((id: propertyId, params: searchParams)),
    );

    final checkIn = searchParams['checkIn'] as String? ?? '';
    final checkOut = searchParams['checkOut'] as String? ?? '';
    int nights = 1;
    if (checkIn.isNotEmpty && checkOut.isNotEmpty) {
      nights = DateFormatter.nightsBetween(
        DateFormatter.fromApi(checkIn),
        DateFormatter.fromApi(checkOut),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('select_room'.tr())),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorWidget(message: e.toString()),
        data: (property) {
          if (property.roomTypes == null || property.roomTypes!.isEmpty) {
            return const Center(child: Text('No rooms available'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: property.roomTypes!.length,
            itemBuilder: (ctx, i) => RoomCard(
              room: property.roomTypes![i],
              property: property,
              nights: nights,
              searchParams: searchParams,
            ),
          );
        },
      ),
    );
  }
}

class RoomCard extends ConsumerWidget {
  final RoomTypeModel room;
  final PropertyModel property;
  final int nights;
  final Map<String, dynamic> searchParams;

  const RoomCard({
    super.key,
    required this.room,
    required this.property,
    required this.nights,
    required this.searchParams,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = room.pricePerNight * nights;
    final taxes = (total * 0.1).round();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (room.images.isNotEmpty)
            NetworkImageWidget(
              url: room.images.first,
              height: 160,
              width: double.infinity,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        room.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: room.availableRooms > 0
                            ? AppColors.success.withOpacity(0.1)
                            : AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        room.availableRooms > 0
                            ? '${room.availableRooms} left'
                            : 'Sold out',
                        style: TextStyle(
                          color: room.availableRooms > 0
                              ? AppColors.success
                              : AppColors.error,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(room.description,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 12),

                // Room features
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _Feature(
                      icon: Icons.person,
                      label: 'Max ${room.maxGuests} guests',
                    ),
                    if (room.breakfastIncluded)
                      const _Feature(
                          icon: Icons.free_breakfast, label: 'Breakfast'),
                    ...room.amenities.take(3).map(
                          (a) => _Feature(icon: Icons.check, label: a),
                        ),
                  ],
                ),

                const Divider(height: 24),

                // Price breakdown
                Text(
                  'price_breakdown'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _PriceRow(
                  label:
                      '${CurrencyFormatter.formatMMK(room.pricePerNight)} × $nights nights',
                  value: CurrencyFormatter.formatMMK(total),
                ),
                _PriceRow(
                  label: 'taxes_fees'.tr(),
                  value: CurrencyFormatter.formatMMK(taxes),
                ),
                const Divider(),
                _PriceRow(
                  label: 'total'.tr(),
                  value: CurrencyFormatter.formatMMK(total + taxes),
                  isBold: true,
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: room.availableRooms > 0
                        ? () => _selectRoom(context, ref, total + taxes)
                        : null,
                    child: Text('checkout'.tr()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _selectRoom(BuildContext context, WidgetRef ref, int totalWithTaxes) {
    final authState = ref.read(authProvider);
    if (!authState.isLoggedIn) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('login_required'.tr()),
          content: Text('login_to_book'.tr()),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.push(AppRoutes.phoneLogin);
              },
              child: Text('login'.tr()),
            ),
          ],
        ),
      );
      return;
    }

    context.push(AppRoutes.checkout, extra: {
      'propertyId': property.id,
      'propertyName': property.name,
      'roomTypeId': room.id,
      'roomTypeName': room.name,
      'pricePerNight': room.pricePerNight,
      'nights': nights,
      'totalPrice': totalWithTaxes,
      ...searchParams,
    });
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Feature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _PriceRow(
      {required this.label, required this.value, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color:
                      isBold ? AppColors.textPrimary : AppColors.textSecondary,
                  fontSize: isBold ? 15 : 13)),
          Text(value,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: isBold ? AppColors.primary : AppColors.textPrimary,
                  fontSize: isBold ? 16 : 13)),
        ],
      ),
    );
  }
}
