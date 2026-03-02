import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/network_image_widget.dart';
import '../../../../shared/widgets/rating_badge.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../data/models/property_model.dart';
import '../providers/properties_provider.dart';

const _amenityIcons = {
  'wifi': (Icons.wifi, 'Free WiFi'),
  'pool': (Icons.pool, 'Pool'),
  'gym': (Icons.fitness_center, 'Gym'),
  'restaurant': (Icons.restaurant, 'Restaurant'),
  'parking': (Icons.local_parking, 'Parking'),
  'ac': (Icons.ac_unit, 'AC'),
};

class PropertyDetailScreen extends ConsumerWidget {
  final String propertyId;
  final Map<String, dynamic> searchParams;

  const PropertyDetailScreen({
    super.key,
    required this.propertyId,
    required this.searchParams,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(
      propertyDetailProvider((id: propertyId, params: searchParams)),
    );

    return Scaffold(
      body: detail.when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Scaffold(
          appBar: AppBar(),
          body: AppErrorWidget(
            message: e.toString(),
            onRetry: () => ref.invalidate(
              propertyDetailProvider((id: propertyId, params: searchParams)),
            ),
          ),
        ),
        data: (property) => _PropertyDetailContent(
          property: property,
          searchParams: searchParams,
        ),
      ),
    );
  }
}

class _PropertyDetailContent extends StatefulWidget {
  final PropertyModel property;
  final Map<String, dynamic> searchParams;

  const _PropertyDetailContent({
    required this.property,
    required this.searchParams,
  });

  @override
  State<_PropertyDetailContent> createState() => _PropertyDetailContentState();
}

class _PropertyDetailContentState extends State<_PropertyDetailContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final property = widget.property;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Photo gallery app bar
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: property.images.length,
                    itemBuilder: (ctx, i) => NetworkImageWidget(
                      url: property.images[i],
                      height: 280,
                      width: double.infinity,
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SmoothPageIndicator(
                        controller: _pageController,
                        count: property.images.length,
                        effect: const WormEffect(
                          dotWidth: 8,
                          dotHeight: 8,
                          dotColor: Colors.white54,
                          activeDotColor: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  // Photo count
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${property.images.length} photos',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Property header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: List.generate(
                          property.starCount,
                          (_) => const Icon(Icons.star,
                              color: AppColors.star, size: 16),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        property.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              property.address,
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          RatingBadge(rating: property.rating),
                          const SizedBox(width: 8),
                          Text(
                            '${property.reviewCount} reviews',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Tags
                      Wrap(
                        spacing: 8,
                        children: [
                          if (property.freeCancellation)
                            _Tag(
                                label: 'free_cancellation'.tr(),
                                color: AppColors.success),
                          if (property.freeBreakfast)
                            _Tag(
                                label: 'breakfast_included'.tr(),
                                color: AppColors.primary),
                        ],
                      ),
                    ],
                  ),
                ),

                // Tabs
                Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textSecondary,
                    indicatorColor: AppColors.primary,
                    tabs: [
                      Tab(text: 'about'.tr()),
                      Tab(text: 'amenities'.tr()),
                      Tab(text: 'room_types'.tr()),
                    ],
                  ),
                ),

                SizedBox(
                  height: 400,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // About tab
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          property.description,
                          style: const TextStyle(
                              fontSize: 15,
                              height: 1.6,
                              color: AppColors.textPrimary),
                        ),
                      ),

                      // Amenities tab
                      GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 1.4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: property.amenities.length,
                        itemBuilder: (ctx, i) {
                          final amenity = property.amenities[i];
                          final info = _amenityIcons[amenity];
                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  info?.$1 ?? Icons.check,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  info?.$2 ?? amenity,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      // Room types tab (preview)
                      if (property.roomTypes == null ||
                          property.roomTypes!.isEmpty)
                        const Center(child: Text('No rooms available'))
                      else
                        ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: property.roomTypes!.length,
                          itemBuilder: (ctx, i) {
                            final room = property.roomTypes![i];
                            return _RoomPreviewCard(room: room);
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('From', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Text(
                  CurrencyFormatter.formatMMK(property.minPrice),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text('per_night'.tr(),
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => context.push(
                  '/property/${property.id}/rooms',
                  extra: widget.searchParams,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text('select_room'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _RoomPreviewCard extends StatelessWidget {
  final RoomTypeModel room;

  const _RoomPreviewCard({required this.room});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            if (room.images.isNotEmpty)
              NetworkImageWidget(
                url: room.images.first,
                width: 80,
                height: 70,
                borderRadius: BorderRadius.circular(8),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(room.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Max ${room.maxGuests} guests',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                  Text(
                    CurrencyFormatter.formatMMK(room.pricePerNight),
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.bold),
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
