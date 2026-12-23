import 'package:material_ui/material_ui.dart';

import '../bloc/bloc.dart';
import '../routes/router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final menus = [
      (
        title: "Businesses (Mhs 1)",
        icon: Icons.storefront,
        route: Routes.businesses,
      ),
      (
        title: "Services (Mhs 2)",
        icon: Icons.design_services,
        route: Routes.services,
      ),
      (
        title: "Schedules (Mhs 3)",
        icon: Icons.schedule,
        route: Routes.schedules,
      ),
      (
        title: "Bookings (Mhs 4)",
        icon: Icons.calendar_month,
        route: Routes.bookings,
      ),
      (
        title: "My Review",
        icon: Icons.rate_review,
        route: Routes.reviews,
      ),
      (
        title: "Business Review",
        icon: Icons.rate_review,
        route: Routes.businessReview,
      ),

      (title: "Profile", icon: Icons.person, route: Routes.profile),
    ];

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthStateLogout) {
          context.goNamed(Routes.login);
        }
        if (state is AuthStateError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("HOME"),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'Notifikasi',
              onPressed: () => context.goNamed(Routes.notifications),
              icon: const Icon(Icons.notifications_outlined),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: menus.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (context, index) {
                final item = menus[index];
                return Material(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    onTap: () => context.goNamed(item.route),
                    borderRadius: BorderRadius.circular(9),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.icon, size: 36),
                          const SizedBox(height: 10),
                          Text(item.title, textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            context.read<AuthBloc>().add(AuthEventLogout());
          },
          child: const Icon(Icons.logout),
        ),
      ),
    );
  }
}
