import 'package:bookify_fe_mhs/routes/router.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';
import '../../models/business.dart';

class EditBusinessPage extends StatelessWidget {
  EditBusinessPage({super.key, required this.business}) {
    nameC.text = business.name;
    slugC.text = business.slug;
    descriptionC.text = business.description ?? '';
    phoneC.text = business.phone ?? '';
    emailC.text = business.email ?? '';
    addressC.text = business.address ?? '';
    cityC.text = business.city ?? '';
  }
  final Business business;
  final TextEditingController nameC = TextEditingController();
  final TextEditingController slugC = TextEditingController();
  final TextEditingController descriptionC = TextEditingController();
  final TextEditingController phoneC = TextEditingController();
  final TextEditingController emailC = TextEditingController();
  final TextEditingController addressC = TextEditingController();
  final TextEditingController cityC = TextEditingController();
  final TextEditingController timezoneC = TextEditingController(
    text: 'Asia/Jakarta',
  );
  final TextEditingController confirmationModeC = TextEditingController(
    text: 'automatic',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Business")),
      body: BlocConsumer<BusinessBloc, BusinessState>(
        listener: (context, state) {
          if (state is BusinessStateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
          if (state is BusinessStateUpdated) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('Business Updated')));
            context.read<BusinessBloc>().add(BusinessEventLoad());
            context.pop();
          }
        },
        builder: (context, state) {
          return Card(
            margin: EdgeInsets.all(10),
            color: Colors.white,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextField(
                  controller: nameC,
                  decoration: const InputDecoration(labelText: "Name Bussines"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: slugC,
                  decoration: const InputDecoration(labelText: "Slug"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionC,
                  decoration: const InputDecoration(labelText: "Deskription"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneC,
                  decoration: const InputDecoration(labelText: "Phone numbers"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailC,
                  decoration: const InputDecoration(labelText: "Email"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressC,
                  decoration: const InputDecoration(labelText: "address"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: cityC,
                  decoration: const InputDecoration(labelText: "city"),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: state is BusinessStateLoading
                      ? null
                      : () {
                          final updated = Business(
                            id: business.id,
                            ownerId: business.ownerId,
                            name: nameC.text.trim(),
                            slug: slugC.text.trim(),
                            description: descriptionC.text.trim().isEmpty
                                ? null
                                : descriptionC.text.trim(),
                            phone: phoneC.text.trim().isEmpty
                                ? null
                                : phoneC.text.trim(),
                            email: emailC.text.trim().isEmpty
                                ? null
                                : emailC.text.trim(),
                            address: addressC.text.trim().isEmpty
                                ? null
                                : addressC.text.trim(),
                            city: cityC.text.trim().isEmpty
                                ? null
                                : cityC.text.trim(),
                            timezone: 'Asia/Jakarta',
                            confirmationMode: 'automatic',
                            status: 'active',
                            createdAt: '',
                            updatedAt: '',
                          );
                          context.read<BusinessBloc>().add(
                            BusinessEventUpdate(updated),
                          );
                        },
                  child: state is BusinessStateLoading
                      ? const CircularProgressIndicator()
                      : const Text("Simpan"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
