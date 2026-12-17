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
        BlocProvider<ServiceBloc>(
          create: (context) => ServiceBloc(),
        ),
        BlocProvider<ScheduleBloc>(
          create: (context) => ScheduleBloc(),
        ),
        BlocProvider<BookingBloc>(
          create: (context) => BookingBloc(),
        ),
        BlocProvider<ReviewBloc>(
          create: (context) => ReviewBloc(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Bookify',
        routerConfig: router,
      ),
    );
  }
}
