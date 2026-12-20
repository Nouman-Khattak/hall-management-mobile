// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'venue_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(venueRepository)
final venueRepositoryProvider = VenueRepositoryProvider._();

final class VenueRepositoryProvider
    extends
        $FunctionalProvider<VenueRepository, VenueRepository, VenueRepository>
    with $Provider<VenueRepository> {
  VenueRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'venueRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$venueRepositoryHash();

  @$internal
  @override
  $ProviderElement<VenueRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VenueRepository create(Ref ref) {
    return venueRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VenueRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VenueRepository>(value),
    );
  }
}

String _$venueRepositoryHash() => r'44c8f7abed016796a62c2255277b4acdf0607123';

@ProviderFor(venues)
final venuesProvider = VenuesProvider._();

final class VenuesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Venue>>,
          List<Venue>,
          FutureOr<List<Venue>>
        >
    with $FutureModifier<List<Venue>>, $FutureProvider<List<Venue>> {
  VenuesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'venuesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$venuesHash();

  @$internal
  @override
  $FutureProviderElement<List<Venue>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Venue>> create(Ref ref) {
    return venues(ref);
  }
}

String _$venuesHash() => r'17d4978e136c3f9b94a8b2d4ccacf63004722e71';

@ProviderFor(venueHalls)
final venueHallsProvider = VenueHallsFamily._();

final class VenueHallsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Hall>>,
          List<Hall>,
          FutureOr<List<Hall>>
        >
    with $FutureModifier<List<Hall>>, $FutureProvider<List<Hall>> {
  VenueHallsProvider._({
    required VenueHallsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'venueHallsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$venueHallsHash();

  @override
  String toString() {
    return r'venueHallsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Hall>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Hall>> create(Ref ref) {
    final argument = this.argument as String;
    return venueHalls(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is VenueHallsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$venueHallsHash() => r'07df8241dba75a3328629bfac53e3d6f1b9617d5';

final class VenueHallsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Hall>>, String> {
  VenueHallsFamily._()
    : super(
        retry: null,
        name: r'venueHallsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  VenueHallsProvider call(String venueId) =>
      VenueHallsProvider._(argument: venueId, from: this);

  @override
  String toString() => r'venueHallsProvider';
}

@ProviderFor(venueMenuData)
final venueMenuDataProvider = VenueMenuDataFamily._();

final class VenueMenuDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<
            ({
              List<MenuCategory> categories,
              List<MenuItem> items,
              List<MenuPackage> packages,
            })
          >,
          ({
            List<MenuCategory> categories,
            List<MenuItem> items,
            List<MenuPackage> packages,
          }),
          FutureOr<
            ({
              List<MenuCategory> categories,
              List<MenuItem> items,
              List<MenuPackage> packages,
            })
          >
        >
    with
        $FutureModifier<
          ({
            List<MenuCategory> categories,
            List<MenuItem> items,
            List<MenuPackage> packages,
          })
        >,
        $FutureProvider<
          ({
            List<MenuCategory> categories,
            List<MenuItem> items,
            List<MenuPackage> packages,
          })
        > {
  VenueMenuDataProvider._({
    required VenueMenuDataFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'venueMenuDataProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$venueMenuDataHash();

  @override
  String toString() {
    return r'venueMenuDataProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<
    ({
      List<MenuCategory> categories,
      List<MenuItem> items,
      List<MenuPackage> packages,
    })
  >
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<
    ({
      List<MenuCategory> categories,
      List<MenuItem> items,
      List<MenuPackage> packages,
    })
  >
  create(Ref ref) {
    final argument = this.argument as String;
    return venueMenuData(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is VenueMenuDataProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$venueMenuDataHash() => r'd5f76948a9490ac63a7c7d63fd0900234f22479c';

final class VenueMenuDataFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<
            ({
              List<MenuCategory> categories,
              List<MenuItem> items,
              List<MenuPackage> packages,
            })
          >,
          String
        > {
  VenueMenuDataFamily._()
    : super(
        retry: null,
        name: r'venueMenuDataProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  VenueMenuDataProvider call(String venueId) =>
      VenueMenuDataProvider._(argument: venueId, from: this);

  @override
  String toString() => r'venueMenuDataProvider';
}
