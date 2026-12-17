import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  final TextEditingController nameC = TextEditingController();
  final TextEditingController currentPassC = TextEditingController();
  final TextEditingController newPassC = TextEditingController();
  final TextEditingController confirmPassC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final currentState = context.read<AuthBloc>().state;
    if (currentState is AuthStateLogin && nameC.text.isEmpty) {
      nameC.text = currentState.user.name;
    }

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthStateLogin) {
          nameC.text = state.user.name;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Profil berhasil diperbarui."),
              duration: Duration(seconds: 2),
            ),
          );
        }
        if (state is AuthStatePasswordChanged) {
          currentPassC.clear();
          newPassC.clear();
          confirmPassC.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Password berhasil diubah."),
              duration: Duration(seconds: 2),
            ),
          );
        }
        if (state is AuthStateError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("PROFILE"),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              autocorrect: false,
              controller: nameC,
              decoration: InputDecoration(
                labelText: "Name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                context.read<AuthBloc>().add(
                      AuthEventUpdateProfile(nameC.text.trim()),
                    );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  if (state is AuthStateLoading) {
                    return const Text("LOADING...");
                  }
                  return const Text("UPDATE PROFILE");
                },
              ),
            ),
            const SizedBox(height: 32),
            TextField(
              autocorrect: false,
              controller: currentPassC,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Current Password",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              autocorrect: false,
              controller: newPassC,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "New Password (min 8 chars)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              autocorrect: false,
              controller: confirmPassC,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Confirm New Password",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                context.read<AuthBloc>().add(
                      AuthEventChangePassword(
                        currentPassword: currentPassC.text,
                        password: newPassC.text,
                        passwordConfirmation: confirmPassC.text,
                      ),
                    );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  if (state is AuthStateLoading) {
                    return const Text("LOADING...");
                  }
                  return const Text("CHANGE PASSWORD");
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
