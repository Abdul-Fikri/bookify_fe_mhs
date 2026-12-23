import 'package:bookify_fe_mhs/routes/router.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';
import '../../models/layanan.dart';

class EditLayananPage extends StatelessWidget {
  EditLayananPage({super.key, required this.layanan}) {
    nameC.text = layanan.name;
    descriptionC.text = layanan.description ?? '';
    durationC.text = layanan.durationMinutes.toString();
    priceC.text = layanan.price;
    statusC.text = layanan.status;
  }

  final Layanan layanan;

  final TextEditingController nameC = TextEditingController();
  final TextEditingController descriptionC = TextEditingController();
  final TextEditingController durationC = TextEditingController();
  final TextEditingController priceC = TextEditingController();
  final TextEditingController statusC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Layanan')),
      body: BlocConsumer<LayananBloc, LayananState>(
        listener: (context, state) {
          if (state is LayananStateError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }

          if (state is LayananStateUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Layanan berhasil diperbarui'),
              ),
            );

            context.read<LayananBloc>().add(
              LayananEventLoad(),
            );

            context.pop();
          }
        },
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                controller: nameC,
                decoration: const InputDecoration(
                  labelText: 'Nama Layanan',
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: descriptionC,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: durationC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Durasi (Menit)',
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: priceC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                ),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: statusC.text,
                decoration: const InputDecoration(
                  labelText: 'Status',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'active',
                    child: Text('Active'),
                  ),
                  DropdownMenuItem(
                    value: 'inactive',
                    child: Text('Inactive'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    statusC.text = value;
                  }
                },
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: state is LayananStateLoading
                    ? null
                    : () {
                        final updated = Layanan(
                          id: layanan.id,
                          businessId: layanan.businessId,
                          name: nameC.text.trim(),
                          description:
                              descriptionC.text.trim().isEmpty
                                  ? null
                                  : descriptionC.text.trim(),
                          durationMinutes:
                              int.tryParse(durationC.text.trim()) ?? 0,
                          price: priceC.text.trim(),
                          status: statusC.text,
                          createdAt: layanan.createdAt,
                          updatedAt: layanan.updatedAt,
                        );

                        context.read<LayananBloc>().add(
                          LayananEventUpdate(
                            layanan.businessId,
                            updated,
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
