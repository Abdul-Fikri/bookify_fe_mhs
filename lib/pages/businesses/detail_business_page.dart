import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';
import '../../models/business.dart';

class DetailBusinessPage extends StatelessWidget {
  const DetailBusinessPage({super.key, required this.business});

  final Business business;

  @override
  Widget build(BuildContext context) {
    context.read<BusinessBloc>().add(BusinessEventLoadDetail(business.id));
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Business")),
      body: BlocConsumer<BusinessBloc, BusinessState>(
        listener: (context, state) {
          if (state is BusinessStateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final detail = state is BusinessStateLoadDetail
              ? state.business
              : business;

          return Card(
            margin: EdgeInsets.all(10),
            color: Colors.white,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text("Slug: ${detail.slug}"),
                SizedBox(height: 5,),
                Text("Owner: ${detail.owner?.name ?? '-'}"),
                SizedBox(height: 5,),
                Text("Status: ${detail.status}"),
                SizedBox(height: 5,),
                Text("Deskripsi: ${detail.description ?? '-'}"),
                SizedBox(height: 5,),
                Text("Telepon: ${detail.phone ?? '-'}"),
                SizedBox(height: 5,),
                Text("Email: ${detail.email ?? '-'}"),
                SizedBox(height: 5,),
                Text("Alamat: ${detail.address ?? '-'}"),
                SizedBox(height: 5,),
                Text("Kota: ${detail.city ?? '-'}"),
                SizedBox(height: 5,),
                Text("Timezone: ${detail.timezone}"),
                SizedBox(height: 5,),
                Text("Confirmation Mode: ${detail.confirmationMode}"),
              ],
            ),
          );
        },
      ),
    );
  }
}
