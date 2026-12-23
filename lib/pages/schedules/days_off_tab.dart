import 'package:bookify_fe_mhs/routes/router.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';

class DaysOffTab extends StatefulWidget {
  const DaysOffTab({super.key, required this.businessId});

  final int businessId;

  @override
  State<DaysOffTab> createState() => _DaysOffTabState();
}

class _DaysOffTabState extends State<DaysOffTab> {
  @override
  void initState() {
    super.initState();
    // selalu muat ulang saat tab dibuka, supaya data sesuai bisnis yang dipilih
    context.read<ScheduleBloc>().add(
      ScheduleEventLoad(businessId: widget.businessId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                            businessId: widget.businessId,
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
            context.pushNamed(Routes.addSchedule, extra: widget.businessId),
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
