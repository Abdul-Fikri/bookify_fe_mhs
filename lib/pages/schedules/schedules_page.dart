import 'package:material_ui/material_ui.dart';
import 'package:bookify_fe_mhs/routes/router.dart';

import '../../bloc/bloc.dart';

class SchedulesPage extends StatelessWidget {
  const SchedulesPage({super.key, this.businessId = 18});

  final int businessId;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ScheduleBloc>();
    if (bloc.state is ScheduleStateInitial) {
      bloc.add(ScheduleEventLoad(businessId: businessId));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('HARI LIBUR (MHS 3)')),
      body: BlocConsumer<ScheduleBloc, ScheduleState>(
        listener: (context, state) {
          if (state is ScheduleStateSaved) {
            _snack(context, state.message);
          } else if (state is ScheduleStateDeleted) {
            _snack(context, state.message);
          } else if (state is ScheduleStateError) {
            _snack(context, state.message);
          }
        },
        builder: (context, state) {
          if (state is ScheduleStateLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ScheduleStateLoaded) {
            final items = state.result.data;

            if (items.isEmpty) {
              return const Center(child: Text('Belum ada hari libur.'));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: ListTile(
                    title: Text(item.date),
                    subtitle: Text(item.reason),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        context.read<ScheduleBloc>().add(
                          ScheduleEventDelete(
                            businessId: businessId,
                            id: item.id,
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            );
          }
          if (state is ScheduleStateError) {
            return Center(child: Text(state.message));
          }
          return const Center(child: Text('Silakan muat data.'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            context.pushNamed(Routes.addSchedule, extra: businessId),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
