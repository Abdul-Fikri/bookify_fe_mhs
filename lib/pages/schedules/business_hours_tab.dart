import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';
import '../../models/business_hours.dart';

class BusinessHoursTab extends StatefulWidget {
  const BusinessHoursTab({super.key, required this.businessId});

  final int businessId;

  @override
  State<BusinessHoursTab> createState() => _BusinessHoursTabState();
}

class _BusinessHoursTabState extends State<BusinessHoursTab> {
  static const _days = [
    'Minggu',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  List<BusinessHours> _hours = [];

  @override
  void initState() {
    super.initState();
    context.read<BusinessHoursBloc>().add(
      BusinessHoursEventLoad(businessId: widget.businessId),
    );
  }

  Future<void> _pickTime(int index, {required bool isOpen}) async {
    final current = isOpen ? _hours[index].openTime : _hours[index].closeTime;
    final parts = current.split(':');
    final result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 9,
        minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
      ),
    );
    if (result == null) return;

    final text =
        '${result.hour.toString().padLeft(2, '0')}:${result.minute.toString().padLeft(2, '0')}';
    setState(() {
      _hours[index] = isOpen
          ? _hours[index].copyWith(openTime: text)
          : _hours[index].copyWith(closeTime: text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BusinessHoursBloc, BusinessHoursState>(
      listener: (context, state) {
        if (state is BusinessHoursStateLoaded) {
          setState(() => _hours = List.of(state.hours));
        } else if (state is BusinessHoursStateSaved) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is BusinessHoursStateError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        if (state is BusinessHoursStateLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_hours.isEmpty) {
          if (state is BusinessHoursStateError) {
            return Center(child: Text(state.message));
          }
          return const Center(child: Text('Belum ada jam operasional.'));
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: _hours.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final h = _hours[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: ListTile(
                      title: Text(_days[h.dayOfWeek]),
                      subtitle: h.isClosed
                          ? const Text('Tutup')
                          : Row(
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      _pickTime(index, isOpen: true),
                                  child: Text(h.openTime),
                                ),
                                const Text('-'),
                                TextButton(
                                  onPressed: () =>
                                      _pickTime(index, isOpen: false),
                                  child: Text(h.closeTime),
                                ),
                              ],
                            ),
                      trailing: Switch(
                        value: !h.isClosed, // hidup = buka
                        onChanged: (open) => setState(() {
                          _hours[index] = h.copyWith(isClosed: !open);
                        }),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    context.read<BusinessHoursBloc>().add(
                      BusinessHoursEventSave(
                        businessId: widget.businessId,
                        hours: _hours,
                      ),
                    );
                  },
                  child: const Text('Simpan'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
