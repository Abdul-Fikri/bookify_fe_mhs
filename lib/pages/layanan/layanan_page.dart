import 'package:bookify_fe_mhs/routes/router.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';

class LayananPage extends StatelessWidget {
  LayananPage({super.key});

  final TextEditingController searchC = TextEditingController();

  String selectedStatus = 'Semua';

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LayananBloc>();

    if (bloc.state is LayananStateInitial) {
      bloc.add(LayananEventLoad());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('LAYANAN'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () {
                context.pushNamed(Routes.addservices);
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    autocorrect: false,
                    controller: searchC,
                    decoration: InputDecoration(
                      labelText: 'Cari nama layanan',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    onSubmitted: (_) {
                      bloc.add(
                        LayananEventLoad(q: searchC.text.trim()),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    bloc.add(
                      LayananEventLoad(q: searchC.text.trim()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: const Text('CARI'),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Text('Status:'),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: selectedStatus,
                  items: const [
                    DropdownMenuItem(
                      value: 'Semua',
                      child: Text('Semua'),
                    ),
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
                      selectedStatus = value;
                      (context as Element).markNeedsBuild();
                    }
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: BlocConsumer<LayananBloc, LayananState>(
              listener: (context, state) {
                if (state is LayananStateError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                }

                if (state is LayananStateDeleted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );

                  bloc.add(
                    LayananEventLoad(q: searchC.text.trim()),
                  );
                }
              },
              builder: (context, state) {
                if (state is LayananStateLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state is LayananStateLoaded) {
                  final result = state.result;

                  final filteredData = result.data.where((layanan) {
                    return selectedStatus == 'Semua' ||
                        layanan.status.toLowerCase() == selectedStatus;
                  }).toList();

                  if (filteredData.isEmpty) {
                    return const Center(
                      child: Text('Belum ada data layanan.'),
                    );
                  }

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          itemCount: filteredData.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final layanan = filteredData[index];

                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: ListTile(
                                title: Text(layanan.name),
                                subtitle: Text(
                                  '${layanan.description ?? '-'}\n'
                                  'Durasi: ${layanan.durationMinutes} menit\n'
                                  'Harga: Rp ${layanan.price}',
                                ),
                                isThreeLine: true,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(layanan.status),

                                    // Tombol Edit
                                    IconButton(
                                      tooltip: 'Edit Layanan',
                                      icon: const Icon(Icons.edit),
                                      onPressed: () {
                                        context.pushNamed(
                                          Routes.editservices,
                                          extra: layanan,
                                        );
                                      },
                                    ),

                                    // Tombol Hapus
                                    IconButton(
                                      tooltip: 'Hapus layanan',
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (dialogContext) {
                                            return AlertDialog(
                                              title: const Text(
                                                'Hapus Layanan',
                                              ),
                                              content: Text(
                                                'Yakin ingin menghapus '
                                                '${layanan.name}?',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pop(
                                                      dialogContext,
                                                    );
                                                  },
                                                  child: const Text('Batal'),
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pop(
                                                      dialogContext,
                                                    );

                                                    bloc.add(
                                                      LayananEventDelete(
                                                        layanan.businessId,
                                                        layanan.id.toString(),
                                                      ),
                                                    );
                                                  },
                                                  child: const Text(
                                                    'Hapus',
                                                    style: TextStyle(
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            OutlinedButton(
                              onPressed: result.isFirstPage
                                  ? null
                                  : () {
                                      bloc.add(
                                        LayananEventLoad(
                                          page: result.currentPage - 1,
                                          q: searchC.text.trim(),
                                        ),
                                      );
                                    },
                              child: const Text('Prev'),
                            ),
                            Text(
                              'Hal ${result.currentPage} / '
                              '${result.lastPage} (${result.total})',
                            ),
                            OutlinedButton(
                              onPressed: !result.hasMore
                                  ? null
                                  : () {
                                      bloc.add(
                                        LayananEventLoad(
                                          page: result.currentPage + 1,
                                          q: searchC.text.trim(),
                                        ),
                                      );
                                    },
                              child: const Text('Next'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                if (state is LayananStateError) {
                  return Center(
                    child: Text(state.message),
                  );
                }

                return const Center(
                  child: Text('Silakan muat data layanan.'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
