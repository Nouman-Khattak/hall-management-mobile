import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:venuemate_app/core/models/models.dart';
import 'package:venuemate_app/core/models/models.dart';
import 'package:venuemate_app/core/repositories/venue_repository.dart';

part 'booking_controller.g.dart';

class BookingState {
  final int step;
  final Hall? selectedHall;
  final DateTime? date;
  final String? slot; // 'lunch' or 'dinner'
  final int guestCount;
  final MenuPackage? selectedPackage;
  final Map<String, List<String>> selectedDishes; // slotId -> list of dishIds
  final bool isSubmitting;
  final String? error;

  BookingState({
    this.step = 1,
    this.selectedHall,
    this.date,
    this.slot,
    this.guestCount = 100,
    this.selectedPackage,
    this.selectedDishes = const {},
    this.isSubmitting = false,
    this.error,
  });

  BookingState copyWith({
    int? step,
    Hall? selectedHall,
    DateTime? date,
    String? slot,
    int? guestCount,
    MenuPackage? selectedPackage,
    Map<String, List<String>>? selectedDishes,
    bool? isSubmitting,
    String? error,
  }) {
    return BookingState(
      step: step ?? this.step,
      selectedHall: selectedHall ?? this.selectedHall,
      date: date ?? this.date,
      slot: slot ?? this.slot,
      guestCount: guestCount ?? this.guestCount,
      selectedPackage: selectedPackage ?? this.selectedPackage,
      selectedDishes: selectedDishes ?? this.selectedDishes,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error ?? this.error,
    );
  }
}

@riverpod
class BookingController extends _$BookingController {
  @override
  BookingState build() => BookingState();

  void nextStep() => state = state.copyWith(step: state.step + 1);
  void prevStep() => state = state.copyWith(step: state.step - 1);
  void goToStep(int step) => state = state.copyWith(step: step);

  void selectHall(Hall hall) => state = state.copyWith(selectedHall: hall);
  
  void setDate(DateTime date) => state = state.copyWith(date: date);
  
  void setSlot(String slot) => state = state.copyWith(slot: slot);
  
  void setGuestCount(int count) => state = state.copyWith(guestCount: count);

  void selectPackage(MenuPackage package) {
    state = state.copyWith(
      selectedPackage: package,
      selectedDishes: {}, // Reset selections when package changes
    );
  }

  void toggleDish(String slotId, String dishId, int maxQuantity) {
    final currentDishes = Map<String, List<String>>.from(state.selectedDishes);
    final selectedInSlot = List<String>.from(currentDishes[slotId] ?? []);

    if (selectedInSlot.contains(dishId)) {
      selectedInSlot.remove(dishId);
    } else if (selectedInSlot.length < maxQuantity) {
      selectedInSlot.add(dishId);
    }

    currentDishes[slotId] = selectedInSlot;
    state = state.copyWith(selectedDishes: currentDishes);
  }

  bool isStep3Valid() {
    final pkg = state.selectedPackage;
    if (pkg == null || pkg.slots == null) return false;

    for (final slot in pkg.slots!) {
      final selected = state.selectedDishes[slot.id] ?? [];
      if (selected.length != slot.quantity) return false;
    }
    return true;
  }

  Future<bool> confirmBooking() async {
    if (state.isSubmitting) return false;

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final repo = ref.read(venueRepositoryProvider);
      final selections = state.selectedDishes.values.expand((element) => element).toList();

      await repo.submitBooking(
        hallId: state.selectedHall!.id,
        customerName: "Mobile User", // TODO: Get from auth profile
        customerPhone: "0000000000",
        eventType: "Mobile Event",
        guestCount: state.guestCount,
        date: state.date!,
        slot: state.slot!,
        totalPrice: state.selectedPackage!.pricePerHead * state.guestCount,
        menuPackageId: state.selectedPackage!.id,
        selections: selections,
      );

      state = state.copyWith(isSubmitting: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e.toString());
      return false;
    }
  }
}
