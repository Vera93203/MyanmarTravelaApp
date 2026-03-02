import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../providers/booking_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> checkoutParams;

  const CheckoutScreen({super.key, required this.checkoutParams});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = 'Phoonemyat';
    _phoneController.text = '9123456789';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final params = widget.checkoutParams;
    final state = ref.watch(createBookingProvider);

    final checkIn = params['checkIn'] as String? ?? '';
    final checkOut = params['checkOut'] as String? ?? '';
    final nights = params['nights'] as int? ?? 1;
    final totalPrice = params['totalPrice'] as int? ?? 0;

    ref.listen<CreateBookingState>(createBookingProvider, (prev, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: AppColors.error),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text('checkout'.tr())),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Booking summary
              _SectionCard(
                title: 'Your Booking',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      params['propertyName'] ?? '',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(params['roomTypeName'] ?? '',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    const SizedBox(height: 12),
                    _InfoRow(
                      icon: Icons.calendar_today,
                      label: 'check_in'.tr(),
                      value: checkIn.isNotEmpty
                          ? DateFormatter.toDisplay(DateFormatter.fromApi(checkIn))
                          : '',
                    ),
                    _InfoRow(
                      icon: Icons.calendar_today,
                      label: 'check_out'.tr(),
                      value: checkOut.isNotEmpty
                          ? DateFormatter.toDisplay(DateFormatter.fromApi(checkOut))
                          : '',
                    ),
                    _InfoRow(
                      icon: Icons.nights_stay,
                      label: 'Nights',
                      value: '$nights',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Guest info
              _SectionCard(
                title: 'guest_info'.tr(),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'full_name'.tr(),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => (v?.isEmpty ?? true) ? 'name_required'.tr() : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: 'phone_number'.tr(),
                        prefixIcon: const Icon(Icons.phone_outlined),
                        prefixText: '+95 ',
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (v) => (v?.isEmpty ?? true) ? 'invalid_phone'.tr() : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Payment
              _SectionCard(
                title: 'payment'.tr(),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.payments_outlined, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('pay_at_property'.tr(),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const Text('Pay when you check in',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.check_circle, color: AppColors.success),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Price summary
              _SectionCard(
                title: 'price_breakdown'.tr(),
                child: Column(
                  children: [
                    _PriceLine(
                      label: '${CurrencyFormatter.formatMMK((params['pricePerNight'] as int?) ?? 0)} × $nights nights',
                      value: CurrencyFormatter.formatMMK(((params['pricePerNight'] as int?) ?? 0) * nights),
                    ),
                    _PriceLine(
                      label: 'taxes_fees'.tr(),
                      value: CurrencyFormatter.formatMMK((totalPrice * 0.1 / 1.1).round()),
                    ),
                    const Divider(),
                    _PriceLine(
                      label: 'total'.tr(),
                      value: CurrencyFormatter.formatMMK(totalPrice),
                      isBold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Confirm button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: state.isLoading ? null : _confirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: state.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          'confirm_booking'.tr(),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    final params = {
      ...widget.checkoutParams,
      'customerName': _nameController.text,
      'phone': '09${_phoneController.text}',
    };
    final booking = await ref.read(createBookingProvider.notifier).createBooking(params);
    if (booking != null && mounted) {
      context.pushReplacement('/confirmation/${booking.id}');
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const Divider(height: 20),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _PriceLine({required this.label, required this.value, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: isBold ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: isBold ? AppColors.primary : AppColors.textPrimary,
                  fontSize: isBold ? 15 : 13)),
        ],
      ),
    );
  }
}