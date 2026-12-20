import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:venuemate_app/core/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'booking_repository.g.dart';

class BookingRepository {
  final SupabaseClient _supabase;

  BookingRepository(this._supabase);

  Future<List<Booking>> getMyBookings() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final response = await _supabase
        .from('bookings')
        .select('*, halls(*, venues(*)), menu_packages(*)')
        .eq('user_id', user.id)
        .order('date', ascending: false);

    return (response as List).map((json) => Booking.fromJson(json)).toList();
  }
}

@riverpod
BookingRepository bookingRepository(Ref ref) {
  return BookingRepository(Supabase.instance.client);
}

@riverpod
Future<List<Booking>> myBookings(Ref ref) {
  return ref.watch(bookingRepositoryProvider).getMyBookings();
}
