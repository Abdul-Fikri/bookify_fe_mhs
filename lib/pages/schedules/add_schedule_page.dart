import 'package:bookify_fe_mhs/routes/router.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';
import '../../models/schedule.dart';

class AddSchedulePage extends StatefulWidget {
  const AddSchedulePage({super.key, required this.businessId});

  final int businessId;

  @override
  State<AddSchedulePage> createState() => _AddSchedulePageState();
}

class _AddSchedulePageState extends State<AddSchedulePage> {
  final TextEditingController dateC = TextEditingController();
  final TextEditingController reasonC = TextEditingController();

  @override
  void dispose() {
    dateC.dispose();
    reasonC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (result != null) {
      dateC.text = result.toIso8601String().split('T').first; // yyyy-MM-dd
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Hari Libur +")),
      body: BlocConsumer<ScheduleBloc, ScheduleState>(
        listener: (context, state) {
          if (state is ScheduleStateSaved) {
            // snackbar sukses/error sudah ditampilkan halaman daftar
            context.pop();
          }
        },
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                controller: dateC,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: "Tanggal",
                  suffixIcon: Icon(Icons.calendar_today),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonC,
                decoration: const InputDecoration(labelText: "Alasan"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: state is ScheduleStateLoading
                    ? null
                    : () {
                        if (dateC.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Pilih tanggal dulu."),
                            ),
                          );
                          return;
                        }
                        final schedule = Schedule(
                          id: 0,
                          businessId: widget.businessId,
                          date: dateC.text,
                          reason: reasonC.text.trim(),
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                        );
                        context.read<ScheduleBloc>().add(
                          ScheduleEventSave(schedule),
                        );
                      },
                child: state is ScheduleStateLoading
                    ? const CircularProgressIndicator()
                    : const Text("Simpan"),
              ),
            ],
          );
        },
      ),
    );
  }
}
