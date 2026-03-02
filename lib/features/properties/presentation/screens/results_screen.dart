import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/network_image_widget.dart';
import '../../../../shared/widgets/rating_badge.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../data/models/property_model.dart';
import '../providers/properties_provider.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> searchParams;

  const ResultsScreen({super.key, required this.searchParams});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  String _sortBy = 'popular';
  double? _minPrice;
  double? _maxPrice;
  double? _minRating;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(propertiesProvider.notifier).search(widget.searchParams);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertiesProvider);
    final city = widget.searchParams['city'] as String? ?? '';
    final checkIn = widget.searchParams['checkIn'] as String? ?? '';
    final checkOut = widget.searchParams['checkOut'] as String? ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(city.isEmpty ? 'All Properties' : city,
                style:
                    const TextStyle(color: Colors.white, fontSize: 18)),
            if (checkIn.isNotEmpty && checkOut.isNotEmpty)
              Text(
                '${DateFormatter.toDisplay(DateFormatter.fromApi(checkIn))} - ${DateFormatter.toDisplay(DateFormatter.fromApi(checkOut))}',
                style:
                    const TextStyle(color: Colors.white70, fontSize: 12),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white),
            onPressed: _showFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          // Sort chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSortChip('popular', 'popular'.tr()),
                  const SizedBox(width: 8),
                  _buildSortChip('price_asc', 'price_low_high'.tr()),
                  const SizedBox(width: 8),
                  _buildSortChip('price_desc', 'price_high_low'.tr()),
                  const SizedBox(width: 8),
                  _buildSortChip('rating', 'top_rated'.tr()),
                ],
              ),
            ),
          ),

          // Results count
          if (!state.isLoading && state.error == null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              alignment: Alignment.centerLeft,
              child: Text(
                '${state.properties.length} properties found',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13),
              ),
            ),

          // Content
          Expanded(
            child: state.isLoading
                ? const PropertyListSkeleton()
                : state.error != null
                    ? AppErrorWidget(
                        message: state.error,
                        onRetry: () => ref
                            .read(propertiesProvider.notifier)
                            .search(widget.searchParams),
                      )
                    : state.properties.isEmpty
                        ? _buildEmpty()
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: state.properties.length,
                            itemBuilder: (ctx, i) => PropertyCard(
                              property: state.properties[i],
                              searchParams: widget.searchParams,
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip(String value, String label) {
    final selected = _sortBy == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        setState(() => _sortBy = value);
        if (value != 'popular') {
          ref.read(propertiesProvider.notifier).applySort(value);
        }
      },
      selectedColor: AppColors.primary.withOpacity(0.15),
      checkmarkColor: AppColors.primary,
      labelStyle: TextStyle(
        color: selected ? AppColors.primary : AppColors.textSecondary,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.hotel, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text('no_results'.tr(),
              style: const TextStyle(
                  fontSize: 18, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.pop(),
            child: Text('back_to_search'.tr()),
          ),
        ],
      ),
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _FiltersSheet(
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        minRating: _minRating,
        onApply: (min, max, rating) {
          setState(() {
            _minPrice = min;
            _maxPrice = max;
            _minRating = rating;
          });
          final params = {
            ...widget.searchParams,
            if (min != null) 'minPrice': min,
            if (max != null) 'maxPrice': max,
          };
          ref.read(propertiesProvider.notifier).search(params);
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

class PropertyCard extends StatelessWidget {
  final PropertyModel property;
  final Map<String, dynamic> searchParams;

  const PropertyCard(
      {super.key, required this.property, required this.searchParams});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(
          '/property/${property.id}',
          extra: searchParams,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Stack(
              children: [
                NetworkImageWidget(
                  url: property.images.isNotEmpty ? property.images.first : '',
                  height: 200,
                  width: double.infinity,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                // Stars
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        property.starCount,
                        (_) => const Icon(Icons.star,
                            color: AppColors.star, size: 12),
                      ),
                    ),
                  ),
                ),
                // Badges
                Positioned(
                  bottom: 8,
                  left: 10,
                  child: Row(
                    children: [
                      if (property.freeCancellation)
                        _Badge(
                            label: 'Free cancellation',
                            color: AppColors.success),
                      if (property.freeBreakfast) ...[
                        const SizedBox(width: 4),
                        _Badge(
                            label: 'Breakfast included',
                            color: AppColors.primary),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name & rating
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          property.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      RatingBadge(rating: property.rating, showLabel: false),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Address
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          property.address,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Review count
                  Text(
                    '${property.reviewCount} reviews',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),

                  // Price & CTA
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'From',
                            style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary),
                          ),
                          Text(
                            CurrencyFormatter.formatMMK(property.minPrice),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            'per_night'.tr(),
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () => context.push(
                          '/property/${property.id}',
                          extra: searchParams,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.textPrimary,
                          minimumSize: const Size(110, 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text('see_rooms'.tr(),
                            style: const TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style:
            const TextStyle(color: Colors.white, fontSize: 10),
      ),
    );
  }
}

class _FiltersSheet extends StatefulWidget {
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final Function(double?, double?, double?) onApply;

  const _FiltersSheet({
    this.minPrice,
    this.maxPrice,
    this.minRating,
    required this.onApply,
  });

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late RangeValues _priceRange;
  double _minRating = 0;

  @override
  void initState() {
    super.initState();
    _priceRange = RangeValues(
      widget.minPrice ?? 0,
      widget.maxPrice ?? 500000,
    );
    _minRating = widget.minRating ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('filters'.tr(),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {
                  setState(() {
                    _priceRange = const RangeValues(0, 500000);
                    _minRating = 0;
                  });
                },
                child: Text('reset'.tr()),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Price range
          Text('price_range'.tr(),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(CurrencyFormatter.formatShort(_priceRange.start),
                  style: const TextStyle(color: AppColors.primary)),
              Text(CurrencyFormatter.formatShort(_priceRange.end),
                  style: const TextStyle(color: AppColors.primary)),
            ],
          ),
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: 500000,
            divisions: 50,
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => _priceRange = v),
          ),
          const SizedBox(height: 16),

          // Rating filter
          Text('rating'.tr(),
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [0.0, 3.0, 4.0, 4.5].map((r) {
              final label = r == 0 ? 'Any' : '$r+';
              return FilterChip(
                label: Text(label),
                selected: _minRating == r,
                onSelected: (_) => setState(() => _minRating = r),
                selectedColor: AppColors.primary.withOpacity(0.15),
                checkmarkColor: AppColors.primary,
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => widget.onApply(
                _priceRange.start > 0 ? _priceRange.start : null,
                _priceRange.end < 500000 ? _priceRange.end : null,
                _minRating > 0 ? _minRating : null,
              ),
              child: Text('apply'.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
