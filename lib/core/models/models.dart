import 'package:json_annotation/json_annotation.dart';

class Venue {
  final String id;
  final String name;
  final String? description;
  final String? location;
  final String? city;
  final String? imageUrl;

  const Venue({
    required this.id,
    required this.name,
    this.description,
    this.location,
    this.city,
    this.imageUrl,
  });

  factory Venue.fromJson(Map<String, dynamic> json) => Venue(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        location: json['address'] as String?,
        city: json['city'] as String?,
        imageUrl: json['cover_image'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'location': location,
        'city': city,
        'cover_image': imageUrl,
      };

  Venue copyWith({
    String? id,
    String? name,
    String? description,
    String? location,
    String? city,
    String? imageUrl,
  }) {
    return Venue(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      city: city ?? this.city,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

class Hall {
  final String id;
  final String venueId;
  final String name;
  final int capacity;
  final int hallRent;
  final String? imageUrl;
  final Venue? venue;

  const Hall({
    required this.id,
    required this.venueId,
    required this.name,
    required this.capacity,
    required this.hallRent,
    this.imageUrl,
    this.venue,
  });

  factory Hall.fromJson(Map<String, dynamic> json) => Hall(
        id: json['id'] as String,
        venueId: json['venue_id'] as String,
        name: json['name'] as String,
        capacity: json['capacity'] as int,
        hallRent: (json['hall_rent'] as num).toInt(),
        imageUrl: json['image_url'] as String?,
        venue: json['venues'] != null ? Venue.fromJson(json['venues'] as Map<String, dynamic>) : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'venue_id': venueId,
        'name': name,
        'capacity': capacity,
        'hall_rent': hallRent,
        'image_url': imageUrl,
      };
}

class MenuCategory {
  final String id;
  final String name;
  final String? description;

  const MenuCategory({
    required this.id,
    required this.name,
    this.description,
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) => MenuCategory(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
      };
}

class MenuItem {
  final String id;
  final String categoryId;
  final String name;
  final String? description;
  final String? imageUrl;
  final MenuCategory? category;

  const MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    this.description,
    this.imageUrl,
    this.category,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String,
        categoryId: json['category_id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        imageUrl: json['image_url'] as String?,
        category: json['category'] != null
            ? MenuCategory.fromJson(json['category'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category_id': categoryId,
        'name': name,
        'description': description,
        'image_url': imageUrl,
      };
}

class PackageSlot {
  final String id;
  final String packageId;
  final String categoryId;
  final int quantity;
  final MenuCategory? category;

  const PackageSlot({
    required this.id,
    required this.packageId,
    required this.categoryId,
    required this.quantity,
    this.category,
  });

  factory PackageSlot.fromJson(Map<String, dynamic> json) => PackageSlot(
        id: json['id'] as String,
        packageId: json['package_id'] as String,
        categoryId: json['category_id'] as String,
        quantity: (json['quantity'] as num).toInt(),
        category: json['category'] != null
            ? MenuCategory.fromJson(json['category'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'package_id': packageId,
        'category_id': categoryId,
        'quantity': quantity,
      };

  PackageSlot copyWith({
    String? id,
    String? packageId,
    String? categoryId,
    int? quantity,
    MenuCategory? category,
  }) {
    return PackageSlot(
      id: id ?? this.id,
      packageId: packageId ?? this.packageId,
      categoryId: categoryId ?? this.categoryId,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
    );
  }
}

class MenuPackage {
  final String id;
  final String venueId;
  final String name;
  final int pricePerHead;
  final String? description;
  final List<PackageSlot>? slots;

  const MenuPackage({
    required this.id,
    required this.venueId,
    required this.name,
    required this.pricePerHead,
    this.description,
    this.slots,
  });

  factory MenuPackage.fromJson(Map<String, dynamic> json) => MenuPackage(
        id: json['id'] as String,
        venueId: json['venue_id'] as String,
        name: json['name'] as String,
        pricePerHead: (json['price_per_head'] as num).toInt(),
        description: json['description'] as String?,
        slots: (json['slots'] as List?)
            ?.map((e) => PackageSlot.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'venue_id': venueId,
        'name': name,
        'price_per_head': pricePerHead,
        'description': description,
      };

  MenuPackage copyWith({
    String? id,
    String? venueId,
    String? name,
    int? pricePerHead,
    String? description,
    List<PackageSlot>? slots,
  }) {
    return MenuPackage(
      id: id ?? this.id,
      venueId: venueId ?? this.venueId,
      name: name ?? this.name,
      pricePerHead: pricePerHead ?? this.pricePerHead,
      description: description ?? this.description,
      slots: slots ?? this.slots,
    );
  }
}

class Booking {
  final String id;
  final String? hallId;
  final String? userId;
  final String? customerName;
  final String? customerPhone;
  final String? eventType;
  final int? guestCount;
  final DateTime date;
  final String slot;
  final int totalPrice;
  final String status;
  final String? menuPackageId;
  final Hall? hall;
  final MenuPackage? menuPackage;

  const Booking({
    required this.id,
    this.hallId,
    this.userId,
    this.customerName,
    this.customerPhone,
    this.eventType,
    this.guestCount,
    required this.date,
    required this.slot,
    required this.totalPrice,
    required this.status,
    this.menuPackageId,
    this.hall,
    this.menuPackage,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String,
        hallId: json['hall_id'] as String?,
        userId: json['user_id'] as String?,
        customerName: json['customer_name'] as String?,
        customerPhone: json['customer_phone'] as String?,
        eventType: json['event_type'] as String?,
        guestCount: json['guest_count'] as int?,
        date: DateTime.parse(json['date'] as String),
        slot: json['slot'] as String,
        totalPrice: (json['total_price'] as num).toInt(),
        status: json['status'] as String,
        menuPackageId: json['menu_package_id'] as String?,
        hall: json['halls'] != null ? Hall.fromJson(json['halls'] as Map<String, dynamic>) : null,
        menuPackage: json['menu_packages'] != null
            ? MenuPackage.fromJson(json['menu_packages'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'hall_id': hallId,
        'user_id': userId,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'event_type': eventType,
        'guest_count': guestCount,
        'date': date.toIso8601String(),
        'slot': slot,
        'total_price': totalPrice,
        'status': status,
        'menu_package_id': menuPackageId,
      };
}
