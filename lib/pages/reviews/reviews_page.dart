import 'package:bookify_fe_mhs/bloc/bloc.dart';
import 'package:material_ui/material_ui.dart';

class ReviewsPage extends StatelessWidget {
  final int? businessId;
  ReviewsPage({super.key, this.businessId});

  final TextEditingController searchC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReviewBloc>();
    if (bloc.state is ReviewStateInitial) {
      bloc.add(ReviewEventLoad(business: businessId, q: searchC.text.trim()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(businessId != null ? 'Review Bisnis' : 'Semua Review Saya'),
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
                      labelText: "Cari review",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    context.read<ReviewBloc>().add(
                      ReviewEventLoad(
                        business: businessId,
                        q: searchC.text.trim(),
                      ),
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
            child: BlocConsumer<ReviewBloc, ReviewState>(
              listener: (context, state) {
                if (state is ReviewStateError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is ReviewStateLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ReviewStateLoaded) {
                  final reviews = state.reviews;
                  if (reviews.isEmpty) {
                    return const Center(child: Text("Belum ada data Review."));
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: reviews.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final review = reviews[index];
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: ListTile(
                          title: Text(review.comment),
                          subtitle: Text("Rating: ${review.rating}/5"),
                          trailing: (review.ownerReply?.isNotEmpty ?? false)
                              ? const Icon(Icons.reply)
                              : null,
                        ),
                      );
                    },
                  );
                }
                if (state is ReviewStateError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Error: ${state.message}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return const Center(child: Text("Silakan muat data review."));
              },
            ),
          ),
        ],
      ),
    );
  }
}
