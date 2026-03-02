class Property {
  final String id;
  final String name;
  final String city;
  final String address;
  final double rating;
  final int reviewCount;
  final double pricePerNight;
  final List<String> images;
  final List<String> amenities;
  final List<RoomType> roomTypes;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? propertyType;
  final int starCount;
  final bool freeBreakfast;
  final bool freeCancellation;

  const Property({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.rating,
    required this.reviewCount,
    required this.pricePerNight,
    required this.images,
    required this.amenities,
    required this.roomTypes,
    this.description,
    this.latitude,
    this.longitude,
    this.propertyType,
    this.starCount = 3,
    this.freeBreakfast = false,
    this.freeCancellation = false,
  });

  factory Property.fromJson(Map<String, dynamic> json) => Property(
        id: json['id'] as String,
        name: json['name'] as String,
        city: json['city'] as String,
        address: json['address'] as String,
        rating: (json['rating'] as num).toDouble(),
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
        pricePerNight: (json['pricePerNight'] ?? json['minPrice'] ?? 0 as num).toDouble(),
        images: (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
        amenities: (json['amenities'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
        roomTypes: (json['roomTypes'] as List<dynamic>?)
                ?.map((e) => RoomType.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        description: json['description'] as String?,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        propertyType: json['propertyType'] as String?,
        starCount: (json['starCount'] as num?)?.toInt() ?? 3,
        freeBreakfast: json['freeBreakfast'] as bool? ?? false,
        freeCancellation: json['freeCancellation'] as bool? ?? false,
      );
}

class RoomType {
  final String id;
  final String name;
  final double pricePerNight;
  final int maxGuests;
  final List<String> amenities;
  final String? description;
  final List<String> images;
  final bool isAvailable;
  final int availableRooms;
  final bool breakfastIncluded;

  const RoomType({
    required this.id,
    required this.name,
    required this.pricePerNight,
    required this.maxGuests,
    required this.amenities,
    this.description,
    this.images = const [],
    this.isAvailable = true,
    this.availableRooms = 0,
    this.breakfastIncluded = false,
  });

  factory RoomType.fromJson(Map<String, dynamic> json) => RoomType(
        id: json['id'] as String,
        name: json['name'] as String,
        pricePerNight: (json['pricePerNight'] as num).toDouble(),
        maxGuests: (json['maxGuests'] as num).toInt(),
        amenities: (json['amenities'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
        description: json['description'] as String?,
        images: (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
        isAvailable: json['isAvailable'] as bool? ?? true,
        availableRooms: (json['availableRooms'] as num?)?.toInt() ?? 0,
        breakfastIncluded: json['breakfastIncluded'] as bool? ?? false,
      );
}

class PropertySearchParams {
  final String city;
  final DateTime checkin;
  final DateTime checkout;
  final int guests;
  final int page;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final String? sortBy;

  const PropertySearchParams({
    required this.city,
    required this.checkin,
    required this.checkout,
    required this.guests,
    this.page = 1,
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.sortBy,
  });
}
