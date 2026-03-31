import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../history/presentation/bloc/history_cubit.dart';
import '../../../services/domain/entities/pet_service.dart';
import '../../../services/presentation/widgets/service_card.dart';
import '../../../wallet/presentation/bloc/wallet_cubit.dart';
import '../bloc/booking_bloc.dart';
import '../bloc/booking_event.dart';
import '../bloc/booking_state.dart';

const _timeSlots = [
  '9:00 AM',
  '10:00 AM',
  '11:00 AM',
  '12:00 PM',
  '2:00 PM',
  '3:00 PM',
  '4:00 PM',
  '5:00 PM',
];

const _petTypes = ['Dog', 'Cat', 'Rabbit'];

class BookingPage extends StatelessWidget {
  final PetService service;

  const BookingPage({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BookingBloc>(),
      child: _BookingPageContent(service: service),
    );
  }
}

class _BookingPageContent extends StatefulWidget {
  final PetService service;

  const _BookingPageContent({required this.service});

  @override
  State<_BookingPageContent> createState() => _BookingPageContentState();
}

class _BookingPageContentState extends State<_BookingPageContent> {
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = serviceColor(widget.service.name);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth > 600;
    final hPad = isWide ? 32.0 : 20.0;
    final maxFormWidth = isWide ? 560.0 : double.infinity;

    return BlocListener<BookingBloc, BookingState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == BookingStatus.confirmed &&
            state.confirmedBooking != null) {
          // Deduct from wallet & save to history
          context
              .read<WalletCubit>()
              .deduct(state.confirmedBooking!.price, state.confirmedBooking!.serviceName);
          context.read<HistoryCubit>().addBooking(state.confirmedBooking!);
          context.pushNamed('confirmation', extra: state.confirmedBooking);
        } else if (state.status == BookingStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Something went wrong'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Book Appointment')),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 120),
          child: Center(
          child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxFormWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service + price header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.1),
                      color.withValues(alpha: 0.04),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withValues(alpha: 0.15)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(serviceIcon(widget.service.name),
                          color: color, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.service.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                          ),
                          Text(
                            widget.service.duration,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '\$${widget.service.price.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Date picker
              _SectionHeader(
                  icon: Icons.calendar_today_rounded, label: 'Select Date'),
              const SizedBox(height: 10),
              BlocBuilder<BookingBloc, BookingState>(
                buildWhen: (prev, curr) =>
                    prev.selectedDate != curr.selectedDate,
                builder: (context, state) {
                  return _DatePickerTile(
                    selectedDate: state.selectedDate,
                    color: color,
                    onTap: () => _pickDate(context),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Time slots
              _SectionHeader(
                  icon: Icons.schedule_rounded, label: 'Select Time Slot'),
              const SizedBox(height: 10),
              BlocBuilder<BookingBloc, BookingState>(
                buildWhen: (prev, curr) =>
                    prev.selectedTimeSlot != curr.selectedTimeSlot,
                builder: (context, state) {
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _timeSlots.map((slot) {
                      final selected = state.selectedTimeSlot == slot;
                      return ChoiceChip(
                        label: Text(slot),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: color.withValues(alpha: 0.15),
                        backgroundColor: cs.surface,
                        labelStyle: TextStyle(
                          color:
                              selected ? color : cs.onSurfaceVariant,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          fontSize: 13,
                        ),
                        side: BorderSide(
                          color: selected ? color : cs.outlineVariant,
                          width: selected ? 1.5 : 1,
                        ),
                        onSelected: (_) {
                          context
                              .read<BookingBloc>()
                              .add(TimeSlotSelected(slot));
                        },
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Pet type
              _SectionHeader(
                  icon: Icons.pets_rounded, label: 'Pet Type'),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  hintText: 'Choose your pet type',
                  prefixIcon: Icon(Icons.pets_rounded),
                ),
                items: _petTypes
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    context.read<BookingBloc>().add(PetTypeSelected(value));
                  }
                },
              ),
              const SizedBox(height: 24),

              // Address
              _SectionHeader(
                  icon: Icons.location_on_rounded, label: 'Address'),
              const SizedBox(height: 10),
              TextField(
                controller: _addressController,
                decoration: const InputDecoration(
                  hintText: 'Enter your address',
                  prefixIcon: Icon(Icons.location_on_rounded),
                ),
                textInputAction: TextInputAction.next,
                onChanged: (value) {
                  context.read<BookingBloc>().add(AddressChanged(value));
                },
              ),
              const SizedBox(height: 24),

              // Notes
              _SectionHeader(
                  icon: Icons.note_rounded, label: 'Notes (optional)'),
              const SizedBox(height: 10),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  hintText: 'Any special instructions...',
                  prefixIcon: Icon(Icons.note_rounded),
                ),
                maxLines: 3,
                textInputAction: TextInputAction.done,
                onChanged: (value) {
                  context.read<BookingBloc>().add(NotesChanged(value));
                },
              ),
            ],
          ),
          ),
          ),
        ),

        // Confirm button with price
        bottomNavigationBar: Container(
          padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 32),
          decoration: BoxDecoration(
            color: cs.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: BlocBuilder<BookingBloc, BookingState>(
            builder: (context, state) {
              final isSubmitting = state.status == BookingStatus.submitting;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                      ),
                      Text(
                        '\$${widget.service.price.toStringAsFixed(2)}',
                        style:
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: state.isFormValid && !isSubmitting
                          ? () {
                              final wallet = context.read<WalletCubit>();
                              if (wallet.state.balance < widget.service.price) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                        'Insufficient wallet balance. Please add funds.'),
                                    backgroundColor: AppColors.error,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                  ),
                                );
                                return;
                              }
                              context
                                  .read<BookingBloc>()
                                  .add(BookingSubmitted(widget.service));
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        disabledBackgroundColor: cs.outlineVariant,
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Confirm Booking'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: serviceColor(widget.service.name),
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && context.mounted) {
      context.read<BookingBloc>().add(DateSelected(picked));
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: cs.onSurface),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
        ),
      ],
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final DateTime? selectedDate;
  final Color color;
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.selectedDate,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selectedDate != null ? color : cs.outlineVariant,
            width: selectedDate != null ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              color: selectedDate != null ? color : cs.onSurfaceVariant,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selectedDate != null
                    ? DateFormat('EEEE, MMMM d, yyyy').format(selectedDate!)
                    : 'Choose a date',
                style: TextStyle(
                  color: selectedDate != null
                      ? cs.onSurface
                      : cs.onSurfaceVariant,
                  fontWeight:
                      selectedDate != null ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down_rounded,
                color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
