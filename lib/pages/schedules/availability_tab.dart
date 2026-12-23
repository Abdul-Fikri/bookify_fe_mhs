import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';

class AvailabilityTab extends StatefulWidget {
  const AvailabilityTab({super.key, required this.businessId});

  final int businessId;

  @override
  State<AvailabilityTab> createState() => _AvailabilityTabState();
}

class _AvailabilityTabState extends State<AvailabilityTab> {
  final TextEditingController serviceC = TextEditingController();
  final TextEditingController dateC = TextEditingController();

  @override
  void dispose() {
    serviceC.dispose();
    dateC.dispose();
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

  // "2026-12-24T02:00:00Z" -> "09:00" (jam lokal)
  String _fmt(String iso) {
    final t = DateTime.parse(iso).toLocal();
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  void _check() {
    final serviceId = int.tryParse(serviceC.text.trim());
    if (serviceId == null || dateC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi ID layanan dan tanggal dulu.')),
      );
      return;
    }
    context.read<AvailabilityBloc>().add(
      AvailabilityEventLoad(
        businessId: widget.businessId,
        serviceId: serviceId,
        date: dateC.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: serviceC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'ID Layanan'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: dateC,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Tanggal',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _check,
                  child: const Text('Cek Ketersediaan'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: BlocConsumer<AvailabilityBloc, AvailabilityState>(
            listener: (context, state) {
              if (state is AvailabilityStateError) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            builder: (context, state) {
              if (state is AvailabilityStateLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is AvailabilityStateLoaded) {
                if (state.slots.isEmpty) {
                  return const Center(
                    child: Text('Tidak ada slot tersedia di tanggal ini.'),
                  );
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: state.slots
                        .map((s) => Chip(label: Text(_fmt(s))))
                        .toList(),
                  ),
                );
              }

              if (state is AvailabilityStateError) {
                return Center(child: Text(state.message));
              }

              return const Center(
                child: Text('Pilih tanggal lalu tekan "Cek Ketersediaan".'),
              );
            },
          ),
        ),
      ],
    );
  }
}
