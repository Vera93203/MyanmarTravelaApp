class PropertyModel {
  final String id;
  final String name;
  final String description;
  final String city;
  final String address;
  final double rating;
  final int reviewCount;
  final int starCount;
  final List<String> images;
  final List<String> amenities;
  final int minPrice;
  final bool freeBreakfast;
  final bool freeCancellation;
  final double? latitude;
  final double? longitude;
  final List<RoomTypeModel>? roomTypes;

  const PropertyModel({
    required this.id,
    required this.name,
    required this.description,
    required this.city,
    required this.address,
    required this.rating,
    required this.reviewCount,
    required this.starCount,
    required this.images,
    required this.amenities,
    required this.minPrice,
    required this.freeBreakfast,
    required this.freeCancellation,
    this.latitude,
    this.longitude,
    this.roomTypes,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) => PropertyModel(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        city: json['city'] as String,
        address: json['address'] as String,
        rating: (json['rating'] as num).toDouble(),
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
        starCount: (json['starCount'] as num?)?.toInt() ?? 3,
        images: (json['images'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        amenities: (json['amenities'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        minPrice: (json['minPrice'] as num).toInt(),
        freeBreakfast: json['freeBreakfast'] as bool? ?? false,
        freeCancellation: json['freeCancellation'] as bool? ?? false,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        roomTypes: (json['roomTypes'] as List<dynamic>?)
            ?.map((e) => RoomTypeModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class RoomTypeModel {
  final String id;
  final String name;
  final String description;
  final int pricePerNight;
  final int maxGuests;
  final int availableRooms;
  final List<String> amenities;
  final List<String> images;
  final bool breakfastIncluded;

  const RoomTypeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerNight,
    required this.maxGuests,
    required this.availableRooms,
    required this.amenities,
    required this.images,
    required this.breakfastIncluded,
  });

  factory RoomTypeModel.fromJson(Map<String, dynamic> json) => RoomTypeModel(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        pricePerNight: (json['pricePerNight'] as num).toInt(),
        maxGuests: (json['maxGuests'] as num).toInt(),
        availableRooms: (json['availableRooms'] as num?)?.toInt() ?? 0,
        amenities: (json['amenities'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        images: (json['images'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        breakfastIncluded: json['breakfastIncluded'] as bool? ?? false,
      );
}

class PaginatedProperties {
  final List<PropertyModel> data;
  final int total;
  final int page;
  final int totalPages;

  const PaginatedProperties({
    required this.data,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  factory PaginatedProperties.fromJson(Map<String, dynamic> json) =>
      PaginatedProperties(
        data: (json['data'] as List<dynamic>)
            .map((e) => PropertyModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        total: (json['total'] as num).toInt(),
        page: (json['page'] as num).toInt(),
        totalPages: (json['totalPages'] as num).toInt(),
      );
}
