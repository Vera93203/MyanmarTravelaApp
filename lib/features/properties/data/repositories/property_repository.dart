import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/property_model.dart';

final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  final dio = ref.watch(dioClientProvider);
  return PropertyRepository(dio);
});

class PropertyRepository {
  final DioClient _client;

  PropertyRepository(this._client);

  Future<PaginatedProperties> searchProperties({
    required String city,
    required String checkIn,
    required String checkOut,
    required int guests,
    double? minPrice,
    double? maxPrice,
    int page = 1,
  }) async {
    try {
      final resp = await _client.dio.get('/properties', queryParameters: {
        'city': city,
        'checkin': checkIn,
        'checkout': checkOut,
        'guests': guests,
        if (minPrice != null) 'minPrice': minPrice,
        if (maxPrice != null) 'maxPrice': maxPrice,
        'page': page,
      });

      final rawList = resp.data['data'] as List<dynamic>;
      final properties = rawList
          .map((e) => _mapProperty(e as Map<String, dynamic>))
          .toList();

      final pagination = resp.data['pagination'] as Map<String, dynamic>;

      return PaginatedProperties(
        data: properties,
        total: (pagination['total'] as num).toInt(),
        page: (pagination['page'] as num).toInt(),
        totalPages: (pagination['totalPages'] as num).toInt(),
      );
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<PropertyModel> getPropertyDetail(
      String id, Map<String, dynamic> searchParams) async {
    try {
      final resp = await _client.dio.get('/properties/$id');
      return _mapProperty(resp.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<String>> getCities() async {
    try {
      final resp = await _client.dio.get('/properties/cities');
      return (resp.data as List<dynamic>).map((e) => e as String).toList();
    } catch (e) {
      return ['Yangon', 'Mandalay', 'Bagan', 'Inle Lake', 'Naypyitaw', 'Ngapali'];
    }
  }

  PropertyModel _mapProperty(Map<String, dynamic> p) {
    final imagesList = p['images'] as List<dynamic>? ?? [];
    final images = imagesList
        .map((img) {
          if (img is Map) return img['url'] as String? ?? '';
          return img as String? ?? '';
        })
        .where((url) => url.isNotEmpty)
        .toList();

    final amenitiesList = p['amenities'] as List<dynamic>? ?? [];
    final amenities = amenitiesList
        .map((a) {
          if (a is Map) return a['name'] as String? ?? '';
          return a as String? ?? '';
        })
        .where((n) => n.isNotEmpty)
        .toList();

    final roomsList = p['roomTypes'] as List<dynamic>? ?? [];
    final roomTypes = roomsList
        .map((r) => _mapRoomType(r as Map<String, dynamic>))
        .toList();

    final minPrice = roomTypes.isNotEmpty
        ? roomTypes
            .map((r) => r.pricePerNight)
            .reduce((a, b) => a < b ? a : b)
        : 0;

    return PropertyModel(
      id: p['id'] as String,
      name: p['name'] as String,
      description: p['description'] as String? ?? '',
      city: p['city'] as String,
      address: p['address'] as String,
      rating: (p['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (p['reviewCount'] as num?)?.toInt() ?? 0,
      starCount: (p['starCount'] as num?)?.toInt() ?? 3,
      images: images,
      amenities: amenities,
      minPrice: minPrice,
      freeBreakfast: p['freeBreakfast'] as bool? ?? false,
      freeCancellation: p['freeCancellation'] as bool? ?? false,
      latitude: (p['latitude'] as num?)?.toDouble(),
      longitude: (p['longitude'] as num?)?.toDouble(),
      roomTypes: roomTypes,
    );
  }

  RoomTypeModel _mapRoomType(Map<String, dynamic> r) {
    final imagesList = r['images'] as List<dynamic>? ?? [];
    final images = imagesList
        .map((img) {
          if (img is Map) return img['url'] as String? ?? '';
          return img as String? ?? '';
        })
        .where((url) => url.isNotEmpty)
        .toList();

    final amenitiesList = r['amenities'] as List<dynamic>? ?? [];
    final amenities = amenitiesList
        .map((a) {
          if (a is Map) return a['name'] as String? ?? '';
          return a as String? ?? '';
        })
        .where((n) => n.isNotEmpty)
        .toList();

    return RoomTypeModel(
      id: r['id'] as String,
      name: r['name'] as String,
      description: r['description'] as String? ?? '',
      pricePerNight: (r['pricePerNight'] as num).toInt(),
      maxGuests: (r['maxGuests'] as num?)?.toInt() ?? 2,
      availableRooms: (r['totalRooms'] as num?)?.toInt() ?? 1,
      amenities: amenities,
      images: images,
      breakfastIncluded: r['breakfastIncluded'] as bool? ?? false,
    );
  }
}