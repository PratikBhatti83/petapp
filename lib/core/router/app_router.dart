import 'package:go_router/go_router.dart';

import '../../features/booking/domain/entities/booking.dart';
import '../../features/booking/presentation/pages/booking_confirmation_page.dart';
import '../../features/booking/presentation/pages/booking_page.dart';
import '../../features/services/domain/entities/pet_service.dart';
import '../../features/services/presentation/pages/service_detail_page.dart';
import '../../features/shell/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const MainShell(),
    ),
    GoRoute(
      path: '/service-detail',
      name: 'serviceDetail',
      builder: (context, state) {
        final service = state.extra! as PetService;
        return ServiceDetailPage(service: service);
      },
    ),
    GoRoute(
      path: '/booking',
      name: 'booking',
      builder: (context, state) {
        final service = state.extra! as PetService;
        return BookingPage(service: service);
      },
    ),
    GoRoute(
      path: '/confirmation',
      name: 'confirmation',
      builder: (context, state) {
        final booking = state.extra! as Booking;
        return BookingConfirmationPage(booking: booking);
      },
    ),
  ],
);
