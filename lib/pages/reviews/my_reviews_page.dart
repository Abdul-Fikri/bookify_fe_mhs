import 'package:bookify_fe_mhs/bloc/bloc.dart';
import 'package:bookify_fe_mhs/pages/reviews/edit_my_review_page.dart';
import 'package:material_ui/material_ui.dart';

class ReviewsPage extends StatelessWidget {
  ReviewsPage({super.key});

  final TextEditingController searchC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReviewBloc>();
    if (bloc.state is ReviewStateInitial) {
      bloc.add(MyReviewEventLoad(q: searchC.text.trim()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Review Saya')),
      body: Column(
        children: [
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
                } else if (state is ReviewStateDeleted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                  context.read<ReviewBloc>().add(
                    MyReviewEventLoad(q: searchC.text.trim()),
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
                      final hasReply = review.ownerReply?.isNotEmpty ?? false;

                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      review.businessName ??
                                          'Bisnis #${review.businessId}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    "⭐ ${review.rating}/5",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  IconButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => EditReviewPage(
                                            reviewId: review.id,
                                            businessId: review.businessId,
                                            businessName:
                                                review.businessName ??
                                                'Bisnis #${review.businessName}',
                                            initialRating: review.rating,
                                            initialComment: review.comment,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                  ),

                                  SizedBox(width: 16),
                                  IconButton(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (dialogContext) => AlertDialog(
                                          title: const Text('Hapus Review?'),
                                          content: const Text(
                                            'Review yang dihapus tidak bisa dikembalikan.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(dialogContext),
                                              child: const Text('Batal'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(dialogContext);
                                                context.read<ReviewBloc>().add(
                                                  ReviewEventDelete(review.id),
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
                                        ),
                                      );
                                    },

                                    icon: const Icon(
                                      Icons.delete_forever,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${review.businessCity ?? '-'} • ${review.createdAt.length >= 10 ? review.createdAt.substring(0, 10) : review.createdAt}",
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text("Anda : ${review.comment}"),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Balasan Owner:",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      hasReply
                                          ? review.ownerReply!
                                          : "Belum ada balasan",
                                      style: TextStyle(
                                        color: hasReply
                                            ? Colors.black
                                            : Colors.grey,
                                        fontStyle: hasReply
                                            ? FontStyle.normal
                                            : FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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
