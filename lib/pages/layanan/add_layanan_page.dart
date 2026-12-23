import 'package:bookify_fe_mhs/routes/router.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';
import '../../models/layanan.dart';

class AddLayananPage extends StatefulWidget {
  const AddLayananPage({super.key});

  @override
  State<AddLayananPage> createState() => _AddLayananPageState();
}

class _AddLayananPageState extends State<AddLayananPage> {
  final TextEditingController nameC = TextEditingController();
  final TextEditingController descriptionC = TextEditingController();
  final TextEditingController durationC = TextEditingController();
  final TextEditingController priceC = TextEditingController();

  int? selectedBusinessId;

  @override
  void initState() {
    super.initState();
    context.read<BusinessBloc>().add(BusinessEventLoad());
  }

  @override
  void dispose() {
    nameC.dispose();
    descriptionC.dispose();
    durationC.dispose();
    priceC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Layanan +'),
      ),
      body: BlocConsumer<LayananBloc, LayananState>(
        listener: (context, state) {
          if (state is LayananStateError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }

          if (state is LayananStateSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );

            context.read<LayananBloc>().add(LayananEventLoad());
            context.pop();
          }
        },
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              BlocBuilder<BusinessBloc, BusinessState>(
                builder: (context, businessState) {
                  if (businessState is BusinessStateLoading) {
                    return const LinearProgressIndicator();
                  }

                  if (businessState is BusinessStateLoaded) {
                    final businesses = businessState.result.data;

                    return DropdownButtonFormField<int>(
                      value: selectedBusinessId,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Bisnis',
                        border: OutlineInputBorder(),
                      ),
                      items: businesses.map((business) {
                        return DropdownMenuItem<int>(
                          value: business.id,
                          child: Text(business.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedBusinessId = value;
                        });
                      },
                    );
                  }

                  if (businessState is BusinessStateError) {
                    return Text(businessState.message);
                  }

                  return const Text('Memuat data bisnis...');
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameC,
                decoration: const InputDecoration(
                  labelText: 'Nama Layanan',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionC,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: durationC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Durasi (menit)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: state is LayananStateLoading
                    ? null
                    : () {
                        final name = nameC.text.trim();
                        final description = descriptionC.text.trim();
                        final duration =
                            int.tryParse(durationC.text.trim());
                        final price = priceC.text.trim();

                        if (selectedBusinessId == null ||
                            name.isEmpty ||
                            duration == null ||
                            duration <= 0 ||
                            price.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Lengkapi bisnis, nama, durasi, dan harga.',
                              ),
                            ),
                          );
                          return;
                        }

                        final layanan = Layanan(
                          id: 0,
                          businessId: selectedBusinessId!,
                          name: name,
                          description: description.isEmpty
                              ? null
                              : description,
                          durationMinutes: duration,
                          price: price,
                          status: 'active',
                          createdAt: '',
                          updatedAt: '',
                        );

                        context.read<LayananBloc>().add(
                          LayananEventSave(
                            selectedBusinessId!,
                            layanan,
                          ),
                        );
                      },
                child: state is LayananStateLoading
                    ? const CircularProgressIndicator()
                    : const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }
}
