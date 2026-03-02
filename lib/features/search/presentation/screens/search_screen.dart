import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../features/properties/data/repositories/property_repository.dart';

// Emoji map for cities
const _cityEmojis = {
  'Yangon': ('🌃', 'Commercial Capital'),
  'Mandalay': ('🏯', 'Cultural Heart'),
  'Bagan': ('⛩️', 'Ancient Temples'),
  'Inle Lake': ('🚣', 'Serene Waters'),
  'Naypyitaw': ('🏛️', 'Capital City'),
  'Ngapali': ('🏖️', 'Beach Paradise'),
  'Mawlamyine': ('🌉', 'Mon State Capital'),
  'Kyaiktiyo': ('🙏', 'Golden Rock'),
  'Taunggyi': ('🏔️', 'Shan Hills'),
  'Pyay': ('🌿', 'Ancient City'),
};

// Provider to load cities from backend
final citiesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(propertyRepositoryProvider);
  return repo.getCities();
});

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _cityController = TextEditingController();
  DateTime _checkIn = DateTime.now().add(const Duration(days: 1));
  DateTime _checkOut = DateTime.now().add(const Duration(days: 3));
  int _adults = 2;
  int _children = 0;
  int _rooms = 1;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final citiesAsync = ref.watch(citiesProvider);

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            backgroundColor: AppColors.primary,
            automaticallyImplyLeading: false,
            actions: [
              if (authState.isLoggedIn)
                IconButton(
                  icon: const Icon(Icons.person, color: Colors.white),
                  onPressed: () => _showProfileMenu(context),
                )
              else
                TextButton(
                  onPressed: () => context.push(AppRoutes.phoneLogin),
                  child: const Text('Login',
                      style: TextStyle(color: Colors.white)),
                ),
              IconButton(
                icon: const Icon(Icons.book_online, color: Colors.white),
                onPressed: () => context.push(AppRoutes.myBookings),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('app_name'.tr(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  const Text('Find your perfect stay',
                      style: TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search card
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Destination
                        TextField(
                          controller: _cityController,
                          decoration: InputDecoration(
                            hintText: 'search_destination'.tr(),
                            prefixIcon: const Icon(Icons.search,
                                color: AppColors.primary),
                            filled: true,
                            fillColor: AppColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Date row
                        Row(
                          children: [
                            Expanded(
                              child: _DateField(
                                label: 'check_in'.tr(),
                                date: _checkIn,
                                onTap: () => _pickDate(true),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _DateField(
                                label: 'check_out'.tr(),
                                date: _checkOut,
                                onTap: () => _pickDate(false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Guests
                        _GuestsField(
                          adults: _adults,
                          children: _children,
                          rooms: _rooms,
                          onTap: _showGuestsPicker,
                        ),
                        const SizedBox(height: 16),

                        // Search button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _search,
                            icon: const Icon(Icons.search),
                            label: Text('search'.tr()),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Popular destinations
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    child: Text(
                      'Popular Destinations',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),

                  // Dynamic cities from backend
                  citiesAsync.when(
                    loading: () => GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.7,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: 6,
                      itemBuilder: (ctx, i) => Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    error: (_, __) => _buildFallbackCities(),
                    data: (cities) => GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.7,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: cities.length,
                      itemBuilder: (ctx, i) {
                        final city = cities[i];
                        final info = _cityEmojis[city] ?? ('🏙️', 'Myanmar');
                        return _CityCard(
                          city: city,
                          emoji: info.$1,
                          description: info.$2,
                          onTap: () {
                            _cityController.text = city;
                            _search();
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackCities() {
    final fallback = [
      ('Yangon', '🌃', 'Commercial Capital'),
      ('Mandalay', '🏯', 'Cultural Heart'),
      ('Bagan', '⛩️', 'Ancient Temples'),
      ('Inle Lake', '🚣', 'Serene Waters'),
      ('Naypyitaw', '🏛️', 'Capital City'),
      ('Ngapali', '🏖️', 'Beach Paradise'),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.7,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: fallback.length,
      itemBuilder: (ctx, i) {
        final (city, emoji, desc) = fallback[i];
        return _CityCard(
          city: city,
          emoji: emoji,
          description: desc,
          onTap: () {
            _cityController.text = city;
            _search();
          },
        );
      },
    );
  }

  void _search() {
    context.push(AppRoutes.results, extra: {
      'city': _cityController.text,
      'checkIn': DateFormatter.toApi(_checkIn),
      'checkOut': DateFormatter.toApi(_checkOut),
      'guests': _adults + _children,
      'rooms': _rooms,
    });
  }

  Future<void> _pickDate(bool isCheckIn) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isCheckIn ? _checkIn : _checkOut,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkIn = picked;
          if (_checkOut.isBefore(_checkIn.add(const Duration(days: 1)))) {
            _checkOut = _checkIn.add(const Duration(days: 1));
          }
        } else {
          if (picked.isAfter(_checkIn)) {
            _checkOut = picked;
          }
        }
      });
    }
  }

  void _showGuestsPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text('guests'.tr(),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _CounterRow(
                label: 'adults'.tr(),
                sublabel: 'Age 18+',
                value: _adults,
                onDecrement: _adults > 1
                    ? () => setModalState(() { setState(() => _adults--); })
                    : null,
                onIncrement: () => setModalState(() { setState(() => _adults++); }),
              ),
              _CounterRow(
                label: 'children'.tr(),
                sublabel: 'Age 0-17',
                value: _children,
                onDecrement: _children > 0
                    ? () => setModalState(() { setState(() => _children--); })
                    : null,
                onIncrement: () => setModalState(() { setState(() => _children++); }),
              ),
              _CounterRow(
                label: 'rooms'.tr(),
                sublabel: '',
                value: _rooms,
                onDecrement: _rooms > 1
                    ? () => setModalState(() { setState(() => _rooms--); })
                    : null,
                onIncrement: () => setModalState(() { setState(() => _rooms++); }),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text('done'.tr()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.book_online, color: AppColors.primary),
              title: Text('my_bookings'.tr()),
              onTap: () {
                Navigator.pop(ctx);
                context.push(AppRoutes.myBookings);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: Text('logout'.tr()),
              onTap: () {
                Navigator.pop(ctx);
                ref.read(authProvider.notifier).logout();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  const _DateField({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text(DateFormatter.toDisplay(date),
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _GuestsField extends StatelessWidget {
  final int adults;
  final int children;
  final int rooms;
  final VoidCallback onTap;
  const _GuestsField({required this.adults, required this.children, required this.rooms, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.person, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$adults Adult${adults > 1 ? 's' : ''}'
                '${children > 0 ? ', $children Child${children > 1 ? 'ren' : ''}' : ''}'
                ' · $rooms Room${rooms > 1 ? 's' : ''}',
                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  final String label;
  final String sublabel;
  final int value;
  final VoidCallback? onDecrement;
  final VoidCallback onIncrement;
  const _CounterRow({required this.label, required this.sublabel, required this.value, required this.onDecrement, required this.onIncrement});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 16, color: AppColors.textPrimary)),
                if (sublabel.isNotEmpty)
                  Text(sublabel, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Row(
            children: [
              _CounterBtn(icon: Icons.remove, onTap: onDecrement, enabled: onDecrement != null),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('$value', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              _CounterBtn(icon: Icons.add, onTap: onIncrement, enabled: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _CounterBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool enabled;
  const _CounterBtn({required this.icon, required this.onTap, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: enabled ? AppColors.primary : AppColors.divider),
        ),
        child: Icon(icon, color: enabled ? AppColors.primary : AppColors.divider, size: 18),
      ),
    );
  }
}

class _CityCard extends StatelessWidget {
  final String city;
  final String emoji;
  final String description;
  final VoidCallback onTap;
  const _CityCard({required this.city, required this.emoji, required this.description, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(city,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                      overflow: TextOverflow.ellipsis),
                  Text(description,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}