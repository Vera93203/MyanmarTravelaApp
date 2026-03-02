import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/property_model.dart';
import '../../data/repositories/property_repository.dart';

class PropertiesState {
  final List<PropertyModel> properties;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final int currentPage;
  final int totalPages;
  final bool hasMore;

  const PropertiesState({
    this.properties = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.currentPage = 1,
    this.totalPages = 1,
    this.hasMore = false,
  });

  PropertiesState copyWith({
    List<PropertyModel>? properties,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    int? currentPage,
    int? totalPages,
    bool? hasMore,
    bool clearError = false,
  }) =>
      PropertiesState(
        properties: properties ?? this.properties,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        error: clearError ? null : (error ?? this.error),
        currentPage: currentPage ?? this.currentPage,
        totalPages: totalPages ?? this.totalPages,
        hasMore: hasMore ?? this.hasMore,
      );
}

class PropertiesNotifier extends StateNotifier<PropertiesState> {
  final PropertyRepository _repo;
  Map<String, dynamic> _searchParams = {};

  PropertiesNotifier(this._repo) : super(const PropertiesState());

  Future<void> search(Map<String, dynamic> params) async {
    _searchParams = params;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _repo.searchProperties(
        city: params['city'] ?? '',
        checkIn: params['checkIn'] ?? '',
        checkOut: params['checkOut'] ?? '',
        guests: params['guests'] ?? 2,
        minPrice: params['minPrice'],
        maxPrice: params['maxPrice'],
      );
      state = state.copyWith(
        isLoading: false,
        properties: result.data,
        currentPage: 1,
        totalPages: result.totalPages,
        hasMore: result.totalPages > 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void applySort(String sort) {
    final sorted = [...state.properties];
    switch (sort) {
      case 'price_asc':
        sorted.sort((a, b) => a.minPrice.compareTo(b.minPrice));
        break;
      case 'price_desc':
        sorted.sort((a, b) => b.minPrice.compareTo(a.minPrice));
        break;
      case 'rating':
        sorted.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }
    state = state.copyWith(properties: sorted);
  }
}

final propertiesProvider =
    StateNotifierProvider<PropertiesNotifier, PropertiesState>((ref) {
  final repo = ref.watch(propertyRepositoryProvider);
  return PropertiesNotifier(repo);
});

// Property detail provider
final propertyDetailProvider = FutureProvider.family<PropertyModel,
    ({String id, Map<String, dynamic> params})>((ref, args) async {
  final repo = ref.watch(propertyRepositoryProvider);
  return repo.getPropertyDetail(args.id, args.params);
});
