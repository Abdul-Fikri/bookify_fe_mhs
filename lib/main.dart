import 'package:material_ui/material_ui.dart';

import 'bloc/bloc.dart';
import 'routes/router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc()..add(AuthEventCheckSession()),
        ),
        BlocProvider<BusinessBloc>(
          create: (context) => BusinessBloc(),
        ),
        BlocProvider<LayananBloc>(
          create: (context) => LayananBloc(),
        ),
        BlocProvider<ScheduleBloc>(
          create: (context) => ScheduleBloc(),
        ),
        BlocProvider<BookingBloc>(
          create: (context) => BookingBloc(),
        ),
        BlocProvider<NotificationBloc>(
          create: (context) => NotificationBloc(),
        ),
        BlocProvider<ReviewBloc>(
          create: (context) => ReviewBloc(),
        ),
        BlocProvider<BusinessHoursBloc>(
          create: (context) => BusinessHoursBloc(),
        ),
        BlocProvider<AvailabilityBloc>(
          create: (context) => AvailabilityBloc(),
        ),
      ],
      
      child: MaterialApp.router(
        title: 'Bookify',
        routerConfig: router,
      ),
    );
  }
}
