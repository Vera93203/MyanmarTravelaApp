import '../../features/properties/data/models/property_model.dart';
import '../../features/booking/data/models/booking_model.dart';

class MockData {
  static final List<Map<String, dynamic>> _propertiesJson = [
    {
      'id': '1',
      'name': 'Sedona Hotel Yangon',
      'description': 'A luxury 5-star hotel in the heart of Yangon, offering stunning views of Inya Lake with world-class amenities and impeccable service.',
      'city': 'Yangon',
      'address': 'Kaba Aye Pagoda Road, Yankin Township, Yangon',
      'rating': 4.8,
      'reviewCount': 1240,
      'starCount': 5,
      'images': [
        'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
        'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=800',
        'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=800',
      ],
      'amenities': ['wifi', 'pool', 'gym', 'restaurant', 'parking', 'ac'],
      'minPrice': 180000,
      'freeBreakfast': true,
      'freeCancellation': true,
      'latitude': 16.8409,
      'longitude': 96.1735,
    },
    {
      'id': '2',
      'name': 'Amata Garden Resort',
      'description': 'Peaceful resort surrounded by lush gardens with traditional Myanmar architecture blended with modern comforts.',
      'city': 'Yangon',
      'address': '7, Kanner Road, Bahan Township, Yangon',
      'rating': 4.5,
      'reviewCount': 876,
      'starCount': 4,
      'images': [
        'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=800',
        'https://images.unsplash.com/photo-1529290130-4ca3753253ae?w=800',
      ],
      'amenities': ['wifi', 'pool', 'restaurant', 'parking', 'ac'],
      'minPrice': 95000,
      'freeBreakfast': false,
      'freeCancellation': true,
      'latitude': 16.8221,
      'longitude': 96.1499,
    },
    {
      'id': '3',
      'name': 'Shwe Ingyinn Hotel',
      'description': 'Comfortable mid-range hotel in Mandalay, perfect for exploring the royal city and nearby temples.',
      'city': 'Mandalay',
      'address': '35th Street, Chan Aye Thar Zan Township, Mandalay',
      'rating': 4.2,
      'reviewCount': 542,
      'starCount': 3,
      'images': [
        'https://images.unsplash.com/photo-1549294413-26f195200c16?w=800',
        'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800',
      ],
      'amenities': ['wifi', 'ac', 'restaurant'],
      'minPrice': 55000,
      'freeBreakfast': true,
      'freeCancellation': false,
      'latitude': 21.9588,
      'longitude': 96.0891,
    },
    {
      'id': '4',
      'name': 'Aureum Palace Bagan',
      'description': 'Experience ancient Bagan like royalty in this spectacular palace resort with views of thousands of pagodas across the plains.',
      'city': 'Bagan',
      'address': 'Myinkaba Village, Bagan Archaeological Zone',
      'rating': 4.9,
      'reviewCount': 2100,
      'starCount': 5,
      'images': [
        'https://images.unsplash.com/photo-1562790351-d273a961e0e9?w=800',
        'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=800',
      ],
      'amenities': ['wifi', 'pool', 'gym', 'restaurant', 'parking', 'ac'],
      'minPrice': 250000,
      'freeBreakfast': true,
      'freeCancellation': true,
      'latitude': 21.1717,
      'longitude': 94.8585,
    },
    {
      'id': '5',
      'name': 'Inle Princess Resort',
      'description': 'Floating bungalows over the serene Inle Lake with traditional Intha architecture and spectacular sunset views.',
      'city': 'Inle Lake',
      'address': 'Nampan Village, Inle Lake, Shan State',
      'rating': 4.7,
      'reviewCount': 1650,
      'starCount': 5,
      'images': [
        'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
        'https://images.unsplash.com/photo-1474823396538-2b026b9ae69e?w=800',
      ],
      'amenities': ['wifi', 'restaurant', 'ac'],
      'minPrice': 320000,
      'freeBreakfast': true,
      'freeCancellation': true,
      'latitude': 20.5200,
      'longitude': 96.9000,
    },
    {
      'id': '6',
      'name': 'Central Hotel Naypyitaw',
      'description': 'Modern business hotel in the capital city, ideal for government officials and business travelers.',
      'city': 'Naypyitaw',
      'address': 'Hotel Zone, Zabuthiri Township, Naypyitaw',
      'rating': 4.0,
      'reviewCount': 320,
      'starCount': 4,
      'images': [
        'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800',
      ],
      'amenities': ['wifi', 'pool', 'gym', 'restaurant', 'parking', 'ac'],
      'minPrice': 120000,
      'freeBreakfast': true,
      'freeCancellation': false,
      'latitude': 19.7633,
      'longitude': 96.0785,
    },
  ];

  static final List<Map<String, dynamic>> _roomTypesJson = [
    {
      'id': 'r1',
      'name': 'Deluxe Room',
      'description': 'Spacious room with garden view, king-size bed, and modern amenities.',
      'pricePerNight': 180000,
      'maxGuests': 2,
      'availableRooms': 5,
      'amenities': ['wifi', 'ac', 'tv', 'minibar'],
      'images': ['https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'],
      'breakfastIncluded': true,
    },
    {
      'id': 'r2',
      'name': 'Superior Suite',
      'description': 'Elegant suite with lake view, separate living area, and premium facilities.',
      'pricePerNight': 280000,
      'maxGuests': 3,
      'availableRooms': 2,
      'amenities': ['wifi', 'ac', 'tv', 'minibar', 'jacuzzi', 'bathtub'],
      'images': ['https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'],
      'breakfastIncluded': true,
    },
    {
      'id': 'r3',
      'name': 'Standard Room',
      'description': 'Comfortable room with essential amenities at an affordable price.',
      'pricePerNight': 120000,
      'maxGuests': 2,
      'availableRooms': 8,
      'amenities': ['wifi', 'ac', 'tv'],
      'images': ['https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=800'],
      'breakfastIncluded': false,
    },
  ];

  static List<PropertyModel> get properties => _propertiesJson
      .map((e) => PropertyModel.fromJson(e))
      .toList();

  static PropertyModel propertyWithRooms(String id) {
    final base = _propertiesJson.firstWhere((p) => p['id'] == id,
        orElse: () => _propertiesJson.first);
    final withRooms = Map<String, dynamic>.from(base)
      ..['roomTypes'] = _roomTypesJson;
    return PropertyModel.fromJson(withRooms);
  }

  static PaginatedProperties paginatedProperties({
    String? city,
    int page = 1,
    double? minPrice,
    double? maxPrice,
  }) {
    var filtered = properties;
    if (city != null && city.isNotEmpty) {
      filtered = filtered
          .where((p) => p.city.toLowerCase().contains(city.toLowerCase()))
          .toList();
    }
    if (minPrice != null) {
      filtered = filtered.where((p) => p.minPrice >= minPrice).toList();
    }
    if (maxPrice != null) {
      filtered = filtered.where((p) => p.minPrice <= maxPrice).toList();
    }
    return PaginatedProperties(
      data: filtered,
      total: filtered.length,
      page: page,
      totalPages: 1,
    );
  }

  static List<BookingModel> get myBookings => [
        BookingModel(
          id: 'BK001',
          propertyId: '1',
          propertyName: 'Sedona Hotel Yangon',
          roomTypeId: 'r1',
          roomTypeName: 'Deluxe Room',
          checkIn: '2024-12-20',
          checkOut: '2024-12-23',
          guests: 2,
          customerName: 'Mg Aung',
          phone: '09123456789',
          totalPrice: 540000,
          status: 'confirmed',
          propertyImage: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=400',
        ),
        BookingModel(
          id: 'BK002',
          propertyId: '4',
          propertyName: 'Aureum Palace Bagan',
          roomTypeId: 'r2',
          roomTypeName: 'Superior Suite',
          checkIn: '2025-01-15',
          checkOut: '2025-01-18',
          guests: 2,
          customerName: 'Mg Aung',
          phone: '09123456789',
          totalPrice: 840000,
          status: 'pending',
          propertyImage: 'https://images.unsplash.com/photo-1562790351-d273a961e0e9?w=400',
        ),
      ];
}
