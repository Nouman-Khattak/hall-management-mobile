import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:venuemate_app/features/booking/providers/booking_controller.dart';
import 'package:venuemate_app/core/models/models.dart';
import 'package:venuemate_app/core/models/models.dart';
import 'package:venuemate_app/core/repositories/venue_repository.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

class BookingWizardScreen extends ConsumerWidget {
  final String venueId;

  const BookingWizardScreen({super.key, required this.venueId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookingControllerProvider);
    final hallsAsync = ref.watch(venueHallsProvider(venueId));

    return PlatformScaffold(
      iosContentPadding: true,
      appBar: PlatformAppBar(
        title: Text(
          'Reserve Your Event',
          style: GoogleFonts.bodoniModa(fontWeight: FontWeight.bold),
        ),
      ),
      body: hallsAsync.when(
        data: (halls) {
          final menuDataAsync = ref.watch(venueMenuDataProvider(venueId));

          return menuDataAsync.when(
            data: (menuData) {
              switch (state.step) {
                case 1:
                  return _Step1EventDetails(halls: halls);
                case 2:
                  return _Step2PackageSelection(packages: menuData.packages);
                case 3:
                  return _Step3DishCustomization(
                    items: menuData.items,
                    selectedPackage: state.selectedPackage!,
                  );
                case 4:
                  return _Step4Review(venueId: venueId);
                default:
                  return const Center(child: Text('Coming Soon'));
              }
            },
            loading: () => const Center(child: PlatformCircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          );
        },
        loading: () => const Center(child: PlatformCircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

class _Step1EventDetails extends ConsumerWidget {
  final List<Hall> halls;
  const _Step1EventDetails({required this.halls});

  static Widget buildProgress(int step) {
    return Row(
      children: [
        for (int i = 1; i <= 4; i++) ...[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: i <= step ? const Color(0xFF064E3B) : Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text('$i',
                  style: TextStyle(
                    color: i <= step ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                  )),
            ),
          ),
          if (i < 4)
            Expanded(
                child: Divider(
                    color: i < step ? const Color(0xFF064E3B) : Colors.grey[200])),
        ]
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookingControllerProvider);
    final controller = ref.read(bookingControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildProgress(1),
          const SizedBox(height: 32),
          Text('Choose Hall', style: _sectionStyle),
          const SizedBox(height: 16),
          _buildHallSelector(context, state, controller),
          const SizedBox(height: 32),
          Text('Event Date', style: _sectionStyle),
          const SizedBox(height: 16),
          _buildDatePicker(context, state, controller),
          const SizedBox(height: 32),
          Text('Timing Slot', style: _sectionStyle),
          const SizedBox(height: 16),
          _buildSlotPicker(state, controller),
          const SizedBox(height: 48),
          PlatformElevatedButton(
            onPressed:
                (state.selectedHall != null && state.date != null && state.slot != null)
                    ? () => controller.nextStep()
                    : null,
            material: (_, __) => MaterialElevatedButtonData(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: const Color(0xFF064E3B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            cupertino: (_, __) => CupertinoElevatedButtonData(
              padding: const EdgeInsets.symmetric(vertical: 16),
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFF064E3B),
            ),
            child: const Text('Next: Choose Package',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildHallSelector(
      BuildContext context, BookingState state, BookingController controller) {
    return Column(
      children: halls.map((hall) {
        final isSelected = state.selectedHall?.id == hall.id;
        return GestureDetector(
          onTap: () => controller.selectHall(hall),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                  color: isSelected ? const Color(0xFF064E3B) : Colors.grey[300]!,
                  width: 2),
              borderRadius: BorderRadius.circular(16),
              color:
                  isSelected ? const Color(0xFF064E3B).withOpacity(0.05) : Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hall.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('Capacity: ${hall.capacity} guests',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
                if (isSelected) const Icon(Icons.check_circle, color: Color(0xFF065F46)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDatePicker(
      BuildContext context, BookingState state, BookingController controller) {
    final dateStr = state.date == null
        ? 'Select Date'
        : DateFormat('EEE, MMM d, yyyy').format(state.date!);

    return GestureDetector(
      onTap: () async {
        if (isCupertino(context)) {
          showCupertinoModalPopup(
            context: context,
            builder: (_) => Container(
              height: 250,
              color: Colors.white,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: state.date ?? DateTime.now().add(const Duration(days: 1)),
                minimumDate: DateTime.now(),
                onDateTimeChanged: (val) => controller.setDate(val),
              ),
            ),
          );
        } else {
          final picked = await showDatePicker(
            context: context,
            initialDate: state.date ?? DateTime.now().add(const Duration(days: 1)),
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );
          if (picked != null) controller.setDate(picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(dateStr, style: const TextStyle(fontWeight: FontWeight.bold)),
            const Icon(Icons.calendar_today, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotPicker(BookingState state, BookingController controller) {
    return Row(
      children: ['lunch', 'dinner'].map((s) {
        final isSelected = state.slot == s;
        return Expanded(
          child: GestureDetector(
            onTap: () => controller.setSlot(s),
            child: Container(
              margin: EdgeInsets.only(
                  right: s == 'lunch' ? 8 : 0, left: s == 'dinner' ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF064E3B) : Colors.white,
                border: Border.all(
                    color: isSelected ? const Color(0xFF064E3B) : Colors.grey[300]!),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  s.toUpperCase(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  TextStyle get _sectionStyle =>
      GoogleFonts.jost(fontSize: 18, fontWeight: FontWeight.bold);
}

class _Step2PackageSelection extends ConsumerWidget {
  final List<MenuPackage> packages;
  const _Step2PackageSelection({required this.packages});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookingControllerProvider);
    final controller = ref.read(bookingControllerProvider.notifier);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: _Step1EventDetails.buildProgress(2),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: packages.length,
            itemBuilder: (context, index) {
              final pkg = packages[index];
              final isSelected = state.selectedPackage?.id == pkg.id;

              return GestureDetector(
                onTap: () => controller.selectPackage(pkg),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF064E3B).withOpacity(0.05)
                        : Colors.white,
                    border: Border.all(
                      color: isSelected ? const Color(0xFF064E3B) : Colors.grey[200]!,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(pkg.name,
                                style: GoogleFonts.bodoniModa(
                                    fontSize: 20, fontWeight: FontWeight.bold)),
                          ),
                          Text(
                            'PKR ${pkg.pricePerHead}',
                            style: GoogleFonts.jost(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF064E3B)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: (pkg.slots ?? []).map((s) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${s.quantity}x ${s.category?.name ?? "Items"}',
                              style: const TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Expanded(
                child: PlatformElevatedButton(
                  onPressed: () => controller.prevStep(),
                  child: Text('Back', style: TextStyle(color: Colors.grey[700])),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: PlatformElevatedButton(
                  onPressed:
                      state.selectedPackage != null ? () => controller.nextStep() : null,
                  material: (_, __) => MaterialElevatedButtonData(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF064E3B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      minimumSize: const Size(0, 56),
                    ),
                  ),
                  cupertino: (_, __) => CupertinoElevatedButtonData(
                    color: const Color(0xFF064E3B),
                    borderRadius: BorderRadius.circular(16),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Customize Menu',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Step3DishCustomization extends ConsumerWidget {
  final List<MenuItem> items;
  final MenuPackage selectedPackage;

  const _Step3DishCustomization({
    required this.items,
    required this.selectedPackage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookingControllerProvider);
    final controller = ref.read(bookingControllerProvider.notifier);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: _Step1EventDetails.buildProgress(3),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: selectedPackage.slots?.length ?? 0,
            itemBuilder: (context, index) {
              final slotRule = selectedPackage.slots![index];
              final availableItems =
                  items.where((i) => i.categoryId == slotRule.categoryId).toList();
              final selectedInSlot = state.selectedDishes[slotRule.id] ?? [];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${slotRule.category?.name} Selection',
                        style: GoogleFonts.jost(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: selectedInSlot.length == slotRule.quantity
                              ? Colors.green[100]
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${selectedInSlot.length} / ${slotRule.quantity}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: selectedInSlot.length == slotRule.quantity
                                ? Colors.green[700]
                                : Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: availableItems.length,
                    itemBuilder: (context, idx) {
                      final item = availableItems[idx];
                      final isSelected = selectedInSlot.contains(item.id);

                      return GestureDetector(
                        onTap: () =>
                            controller.toggleDish(slotRule.id, item.id, slotRule.quantity),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF064E3B)
                                  : Colors.grey[200]!,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(14)),
                                  child: item.imageUrl != null
                                      ? CachedNetworkImage(
                                          imageUrl: item.imageUrl!,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => Center(
                                            child: PlatformCircularProgressIndicator(),
                                          ),
                                          errorWidget: (context, url, error) => Container(
                                            color: Colors.grey[100],
                                            child: Icon(
                                              slotRule.category?.name?.toLowerCase().contains('drink') == true
                                                  ? Icons.local_drink_rounded
                                                  : Icons.restaurant_rounded,
                                              color: Colors.grey[400],
                                              size: 32,
                                            ),
                                          ),
                                        )
                                      : Container(
                                          color: Colors.grey[100],
                                          child: Icon(
                                            slotRule.category?.name?.toLowerCase().contains('drink') == true
                                                ? Icons.local_drink_rounded
                                                : Icons.restaurant_rounded,
                                            color: Colors.grey[400],
                                            size: 32,
                                          ),
                                        ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  item.name,
                                  style: const TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Expanded(
                child: PlatformElevatedButton(
                  onPressed: () => controller.prevStep(),
                  child: Text('Back', style: TextStyle(color: Colors.grey[700])),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: PlatformElevatedButton(
                  onPressed:
                      controller.isStep3Valid() ? () => controller.nextStep() : null,
                  material: (_, __) => MaterialElevatedButtonData(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF064E3B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      minimumSize: const Size(0, 56),
                    ),
                  ),
                  cupertino: (_, __) => CupertinoElevatedButtonData(
                    color: const Color(0xFF064E3B),
                    borderRadius: BorderRadius.circular(16),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Review Order',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Step4Review extends ConsumerWidget {
  final String venueId;
  const _Step4Review({required this.venueId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookingControllerProvider);
    final controller = ref.read(bookingControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Step1EventDetails.buildProgress(4),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.grey[100]!),
            ),
            child: Column(
              children: [
                _buildReviewItem('Hall', state.selectedHall?.name ?? ''),
                const Divider(height: 32),
                _buildReviewItem('Date', DateFormat('MMMM d, yyyy').format(state.date!)),
                const Divider(height: 32),
                _buildReviewItem('Slot', state.slot?.toUpperCase() ?? ''),
                const Divider(height: 32),
                _buildReviewItem('Package', state.selectedPackage?.name ?? ''),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: PlatformElevatedButton(
                  onPressed: () => controller.prevStep(),
                  child: Text('Edit Menu', style: TextStyle(color: Colors.grey[700])),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: PlatformElevatedButton(
                  onPressed: state.isSubmitting
                      ? null
                      : () async {
                          final success = await controller.confirmBooking();
                          if (success && context.mounted) {
                            showPlatformDialog(
                              context: context,
                              builder: (_) => PlatformAlertDialog(
                                title: const Text('Booking Success!'),
                                content: const Text(
                                    'Your request has been submitted. We will contact you shortly.'),
                                actions: [
                                  PlatformDialogAction(
                                    child: const Text('Done'),
                                    onPressed: () {
                                      Navigator.of(context).pop(); // Close dialog
                                      context.go('/'); // Go home
                                    },
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                  material: (_, __) => MaterialElevatedButtonData(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFCA8A04), // Gold
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      minimumSize: const Size(0, 56),
                    ),
                  ),
                  cupertino: (_, __) => CupertinoElevatedButtonData(
                    color: const Color(0xFFCA8A04),
                    borderRadius: BorderRadius.circular(16),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: state.isSubmitting
                      ? const PlatformCircularProgressIndicator()
                      : const Text('Confirm Booking',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                state.error!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.bold)),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
      ],
    );
  }
}
