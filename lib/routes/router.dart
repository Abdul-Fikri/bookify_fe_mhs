import 'package:bookify_fe_mhs/pages/schedules/add_schedule_page.dart';
import 'package:bookify_fe_mhs/models/layanan.dart';
import 'package:bookify_fe_mhs/pages/layanan/edit_layanan_page.dart';
import 'package:bookify_fe_mhs/models/business.dart';
import 'package:bookify_fe_mhs/models/layanan.dart';
import 'package:bookify_fe_mhs/pages/bookings/add_kategori_page.dart';
import 'package:bookify_fe_mhs/pages/businesses/add_business_page.dart';
import 'package:bookify_fe_mhs/pages/businesses/detail_business_page.dart';
import 'package:bookify_fe_mhs/pages/businesses/edit_business_page.dart';
import 'package:bookify_fe_mhs/pages/layanan/edit_layanan_page.dart';
import 'package:bookify_fe_mhs/pages/reviews/add_review_page.dart';
import 'package:bookify_fe_mhs/pages/reviews/business_review_page.dart';
import 'package:bookify_fe_mhs/pages/schedules/add_schedule_page.dart';
import 'package:go_router/go_router.dart';

import '../models/booking.dart';
import '../pages/bookings/add_booking_page.dart';
import '../pages/bookings/bookings_page.dart';
import '../pages/bookings/edit_booking_page.dart';
import '../pages/bookings/owner_bookings_page.dart';
import '../pages/bookings/show_booking_page.dart';
import '../pages/bookings/show_owner_booking_page.dart';
import '../pages/businesses/businesses_page.dart';
import '../pages/error.dart';
import '../pages/auth/forgot_password.dart';
import '../pages/auth/login.dart';
import '../pages/auth/profile.dart';
import '../pages/auth/register.dart';
import '../pages/auth/reset_password.dart';
import '../pages/bookings/bookings_page.dart';
import '../pages/businesses/businesses_page.dart';
import '../pages/error.dart';
import '../pages/home.dart';
import '../pages/layanan/add_layanan_page.dart';
import '../pages/layanan/layanan_page.dart';
import '../pages/reviews/my_reviews_page.dart';
import '../pages/schedules/schedules_page.dart';
import '../pages/notifications/notifications_page.dart';
import '../services/auth_service.dart';

export 'package:go_router/go_router.dart';

part 'route_name.dart';

final _authService = AuthService();

const _publicPaths = {
  '/login',
  '/register',
  '/forgot-password',
  '/reset-password',
};

final router = GoRouter(
  redirect: (context, state) async {
    final isLoggedIn = await _authService.hasToken();
    final isPublic = _publicPaths.contains(state.matchedLocation);

    if (!isLoggedIn && !isPublic) {
      return '/login';
    }
    if (isLoggedIn && isPublic) {
      return '/';
    }
    return null;
  },
  errorBuilder: (context, state) => const ErrorPage(),
  routes: [
    GoRoute(
      path: '/',
      name: Routes.home,
      builder: (context, state) => const HomePage(),
      routes: [
        GoRoute(
          path: 'profile',
          name: Routes.profile,
          builder: (context, state) => ProfilePage(),
        ),
        GoRoute(
          path: 'businesses',
          name: Routes.businesses,
          builder: (context, state) => BusinessesPage(),
          routes: [
            GoRoute(
              path: 'businessReview',
              name: Routes.businessReview,
              builder: (context, state) => BusinessReviewsPage(),
            ),
            GoRoute(
              path: 'add',
              name: Routes.addBusiness,
              builder: (context, state) => AddBusinessPage(),
            ),
            GoRoute(
              path: 'edit',
              name: Routes.editBusiness,
              builder: (context, state) {
                final business = state.extra as Business;
                return EditBusinessPage(business: business);
              },
            ),
            GoRoute(
              path: ':id/reviews/add',
              name: Routes.addReview,
              builder: (context, state) {
                final businessId = int.parse(state.pathParameters['id']!);
                final businessName =
                    state.extra as String? ?? 'Bisnis #$businessId';
                return AddReviewPage(
                  businessId: businessId,
                  businessName: businessName,
                );
              },
            ),
            GoRoute(
              path: 'detail',
              name: Routes.detailBusiness,
              builder: (context, state) {
                final business = state.extra as Business;
                return DetailBusinessPage(business: business);
              },
            ),
          ],
        ),
        GoRoute(
          path: 'services',
          name: Routes.services,
          builder: (context, state) => LayananPage(),
          routes: [
            GoRoute(
              path: 'add',
              name: Routes.addservices,
              builder: (context, state) => const AddLayananPage(),
            ),
            GoRoute(
              path: 'edit',
              name: Routes.editservices,
              builder: (context, state) {
                final layanan = state.extra as Layanan;
                return EditLayananPage(layanan: layanan);
              },
            ),
          ],
        ),
        GoRoute(
          path: 'schedules',
          name: Routes.schedules,
          builder: (context, state) {
            final extra = state.extra;
            final id = extra is Business
                ? extra.id
                : extra is int
                ? extra
                : 18;
            return SchedulesPage(businessId: id);
          },
          routes: [
            GoRoute(
              path: 'add',
              name: Routes.addSchedule,
              builder: (context, state) {
                final extra = state.extra;
                final businessId = extra is int ? extra : 18;
                return AddSchedulePage(businessId: businessId);
              },
            ),
          ],
        ),
        GoRoute(
          path: 'bookings',
          name: Routes.bookings,
          builder: (context, state) => const BookingsPage(),
          routes: [
            GoRoute(
              path: 'tambah',
              name: Routes.bookingAdd,
              builder: (context, state) => const AddBookingPage(),
            ),
            GoRoute(
              path: 'owner',
              name: Routes.ownerBookings,
              builder: (context, state) => const OwnerBookingsPage(),
              routes: [
                GoRoute(
                  path: ':businessId/:bookingId',
                  name: Routes.ownerBookingDetail,
                  builder: (context, state) {
                    final businessId = int.tryParse(
                      state.pathParameters['businessId'] ?? '',
                    );
                    final bookingId = int.tryParse(
                      state.pathParameters['bookingId'] ?? '',
                    );
                    if (businessId == null || bookingId == null) {
                      return const ErrorPage();
                    }
                    final item = state.extra is Booking
                        ? state.extra as Booking
                        : null;
                    return ShowOwnerBookingPage(
                      businessId: businessId,
                      bookingId: bookingId,
                      initialItem: item,
                    );
                  },
                ),
              ],
            ),
            GoRoute(
              path: ':id',
              name: Routes.bookingDetail,
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '');
                if (id == null) return const ErrorPage();
                final item = state.extra is Booking
                    ? state.extra as Booking
                    : null;
                return ShowBookingPage(bookingId: id, initialItem: item);
              },
              routes: [
                GoRoute(
                  path: 'edit',
                  name: Routes.bookingEdit,
                  builder: (context, state) {
                    final item = state.extra;
                    if (item is! Booking) return const ErrorPage();
                    return EditBookingPage(item: item);
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'reviews',
          name: Routes.reviews,
          builder: (context, state) => ReviewsPage(),
        ),
        GoRoute(
          path: 'notifications',
          name: Routes.notifications,
          builder: (context, state) => const NotificationsPage(),
        ),
      ],
    ),
    GoRoute(
      path: '/login',
      name: Routes.login,
      builder: (context, state) => LoginPage(),
    ),
    GoRoute(
      path: '/register',
      name: Routes.register,
      builder: (context, state) => RegisterPage(),
    ),
    GoRoute(
      path: '/forgot-password',
      name: Routes.forgotPassword,
      builder: (context, state) => ForgotPasswordPage(),
    ),
    GoRoute(
      path: '/reset-password',
      name: Routes.resetPassword,
      builder: (context, state) {
        final extra = state.extra as Map<String, String>?;
        return ResetPasswordPage(
          initialEmail: extra?['email'],
          initialToken: extra?['token'],
        );
      },
    ),
  ],
);
