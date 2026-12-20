import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:venuemate_app/core/repositories/venue_repository.dart';
import 'package:venuemate_app/core/models/models.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

part 'explore_screen.g.dart';

@riverpod
class ExploreSearchQuery extends _$ExploreSearchQuery {
  @override
  String build() => '';
  void update(String query) => state = query;
}

@riverpod
Future<List<Venue>> filteredExploreVenues(Ref ref) async {
  final venuesAsync = ref.watch(venuesProvider);
  final searchQuery = ref.watch(exploreSearchQueryProvider).toLowerCase();

  return venuesAsync.maybeWhen(
    data: (venues) {
      if (searchQuery.isEmpty) return venues;
      return venues
          .where((v) =>
              v.name.toLowerCase().contains(searchQuery) ||
              (v.city?.toLowerCase().contains(searchQuery) ?? false))
          .toList();
    },
    orElse: () => [],
  );
}

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venuesAsync = ref.watch(filteredExploreVenuesProvider);
    const primaryColor = Color(0xFF064E3B);

    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: Text(
          'Explore Venues',
          style: GoogleFonts.bodoniModa(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: _buildSearchBar(ref),
          ),
          Expanded(
            child: venuesAsync.when(
              data: (venues) => _buildVenueList(context, venues),
              loading: () => const Center(child: PlatformCircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        onChanged: (val) => ref.read(exploreSearchQueryProvider.notifier).update(val),
        decoration: InputDecoration(
          hintText: 'Search by name or city...',
          hintStyle: GoogleFonts.jost(color: Colors.grey[400]),
          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF064E3B)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  Widget _buildVenueList(BuildContext context, List<Venue> venues) {
    if (venues.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[200]),
            const SizedBox(height: 16),
            Text(
              'No venues found',
              style: GoogleFonts.jost(color: Colors.grey[500], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: venues.length,
      itemBuilder: (context, index) {
        final venue = venues[index];
        return _ExploreVenueCard(venue: venue);
      },
    );
  }
}

class _ExploreVenueCard extends StatelessWidget {
  final Venue venue;
  const _ExploreVenueCard({required this.venue});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF064E3B);

    return GestureDetector(
      onTap: () => context.push('/venue/${venue.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey[100]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: venue.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: venue.imageUrl!,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 180,
                      color: Colors.grey[100],
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        venue.city ?? 'Islamabad',
                        style: GoogleFonts.jost(
                          color: primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const Icon(Icons.star_rounded, color: Color(0xFFCA8A04), size: 16),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    venue.name,
                    style: GoogleFonts.bodoniModa(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          venue.location ?? 'Main Area',
                          style: GoogleFonts.jost(color: Colors.grey[600], fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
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
