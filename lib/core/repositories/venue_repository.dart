import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:venuemate_app/core/models/models.dart';
import 'package:venuemate_app/core/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:intl/intl.dart';

part 'venue_repository.g.dart';

class VenueRepository {
  final SupabaseClient _supabase;

  VenueRepository(this._supabase);

  Future<List<Venue>> getVenues() async {
    final response = await _supabase.from('venues').select().order('name');

    return (response as List).map((json) => Venue.fromJson(json)).toList();
  }

  Future<List<Hall>> getVenueHalls(String venueId) async {
    final response = await _supabase
        .from('halls')
        .select()
        .eq('venue_id', venueId)
        .order('name');

    return (response as List).map((json) => Hall.fromJson(json)).toList();
  }

  Future<({
    List<MenuCategory> categories,
    List<MenuItem> items,
    List<MenuPackage> packages,
  })> getVenueMenuData(String venueId) async {
    final futures = await Future.wait([
      _supabase.from('menu_categories').select().order('name'),
      _supabase
          .from('menu_items')
          .select('*, category:menu_categories(*)')
          .eq('venue_id', venueId),
      _supabase
          .from('menu_packages')
          .select('*, slots:package_slots(*, category:menu_categories(*))')
          .eq('venue_id', venueId),
    ]);

    final categories = (futures[0] as List)
        .map((json) => MenuCategory.fromJson(json))
        .toList();
    
    final items = (futures[1] as List)
        .map((json) => MenuItem.fromJson(json))
        .toList();

    final packages = (futures[2] as List)
        .map((json) => MenuPackage.fromJson(json))
        .toList();

    return (categories: categories, items: items, packages: packages);
  }

  Future<void> submitBooking({
    required String hallId,
    required String customerName,
    required String customerPhone,
    required String eventType, // e.g. 'Wedding'
    required int guestCount,
    required DateTime date,
    required String slot, // 'lunch' or 'dinner'
    required int totalPrice,
    required String menuPackageId,
    required List<String> selections,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User must be logged in');

    final dateStr = DateFormat('yyyy-MM-dd').format(date);

    // 0. Pre-check availability
    final existingSlot = await _supabase
        .from('hall_slots')
        .select('id')
        .eq('hall_id', hallId)
        .eq('date', dateStr)
        .eq('slot', slot)
        .maybeSingle();

    if (existingSlot != null) {
      throw Exception('This slot was just taken. Please choose another.');
    }

    // 1. Insert Booking
    final booking = await _supabase.from('bookings').insert({
      'hall_id': hallId,
      'user_id': user.id,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'event_type': eventType,
      'guest_count': guestCount,
      'date': dateStr,
      'slot': slot,
      'total_price': totalPrice,
      'menu_package_id': menuPackageId,
      'status': 'pending',
      'payment_status': 'unpaid',
    }).select('id').single();

    final bookingId = booking['id'] as String;

    // 2. Insert Selections
    if (selections.isNotEmpty) {
      final selectionRows = selections
          .map((itemId) => {
                'booking_id': bookingId,
                'menu_item_id': itemId,
              })
          .toList();

      await _supabase.from('booking_menu_selections').insert(selectionRows);
    }
  }
}

@riverpod
VenueRepository venueRepository(Ref ref) {
  return VenueRepository(Supabase.instance.client);
}

@riverpod
Future<List<Venue>> venues(Ref ref) {
  return ref.watch(venueRepositoryProvider).getVenues();
}

@riverpod
Future<List<Hall>> venueHalls(Ref ref, String venueId) {
  return ref.watch(venueRepositoryProvider).getVenueHalls(venueId);
}

@riverpod
Future<({
  List<MenuCategory> categories,
  List<MenuItem> items,
  List<MenuPackage> packages,
})> venueMenuData(Ref ref, String venueId) {
  return ref.watch(venueRepositoryProvider).getVenueMenuData(venueId);
}
