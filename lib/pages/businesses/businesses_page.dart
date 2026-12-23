import 'package:bookify_fe_mhs/routes/router.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';

class BusinessesPage extends StatelessWidget {
  BusinessesPage({super.key});

  final TextEditingController searchC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<BusinessBloc>();
    if (bloc.state is BusinessStateInitial) {
      bloc.add(BusinessEventLoad());
    }

    return Scaffold(
      appBar: AppBar(title: const Text("BUSINESSES (MHS 1)")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.pushNamed(Routes.addBusiness);
        },
        icon: const Icon(Icons.add),
        label: const Text('+ Business'),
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
                      labelText: "Cari nama bisnis",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    context.read<BusinessBloc>().add(
                      BusinessEventLoad(page: 1, q: searchC.text.trim()),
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
                  child: const Text("CARI"),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocConsumer<BusinessBloc, BusinessState>(
              listener: (context, state) {
                if (state is BusinessStateError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is BusinessStateLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is BusinessStateLoaded) {
                  final result = state.result;
                  if (result.data.isEmpty) {
                    return const Center(child: Text("Belum ada data bisnis."));
                  }

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: result.data.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final biz = result.data[index];
                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: ListTile(
                                title: Text(biz.name),
                                subtitle: Text(
                                  '${biz.city ?? '-'} • Owner: ${biz.owner?.name ?? '-'}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(biz.status),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.info_outline),
                                      onPressed: () {
                                        context.pushNamed(
                                          Routes.detailBusiness,
                                          extra: biz,
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.schedule_outlined),
                                      onPressed: () {
                                        context.pushNamed(
                                          Routes.schedules,
                                          extra: biz.id,
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () {
                                        context.pushNamed(
                                          Routes.editBusiness,
                                          extra: biz,
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () {
                                        context.read<BusinessBloc>().add(
                                          BusinessEventDelete(
                                            biz.id.toString(),
                                          ),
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            OutlinedButton(
                              onPressed: result.isFirstPage
                                  ? null
                                  : () {
                                      context.read<BusinessBloc>().add(
                                        BusinessEventLoad(
                                          page: result.currentPage - 1,
                                          q: searchC.text.trim(),
                                        ),
                                      );
                                    },
                              child: const Text("Prev"),
                            ),
                            Text(
                              "Hal ${result.currentPage} / ${result.lastPage} (${result.total})",
                            ),
                            OutlinedButton(
                              onPressed: !result.hasMore
                                  ? null
                                  : () {
                                      context.read<BusinessBloc>().add(
                                        BusinessEventLoad(
                                          page: result.currentPage + 1,
                                          q: searchC.text.trim(),
                                        ),
                                      );
                                    },
                              child: const Text("Next"),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return const Center(child: Text("Silakan refresh halaman ini"));
              },
            ),
          ),
        ],
      ),
    );
  }
}
