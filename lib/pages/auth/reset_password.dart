import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';
import '../../routes/router.dart';

class ResetPasswordPage extends StatelessWidget {
  ResetPasswordPage({
    super.key,
    String? initialEmail,
    String? initialToken,
  })  : emailC = TextEditingController(text: initialEmail ?? ''),
        tokenC = TextEditingController(text: initialToken ?? '');

  final TextEditingController emailC;
  final TextEditingController tokenC;
  final TextEditingController passC = TextEditingController();
  final TextEditingController confirmPassC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("RESET PASSWORD"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            autocorrect: false,
            controller: emailC,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: "Email",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            autocorrect: false,
            controller: tokenC,
            decoration: InputDecoration(
              labelText: "Reset Token",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            autocorrect: false,
            controller: passC,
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
              labelText: "Confirm Password",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => context.goNamed(Routes.login),
              child: const Text("Back to Login"),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              context.read<AuthBloc>().add(
                    AuthEventResetPassword(
                      email: emailC.text.trim(),
                      token: tokenC.text.trim(),
                      password: passC.text,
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
            child: BlocConsumer<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state is AuthStateResetPasswordSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Password berhasil direset. Silakan login."),
                      duration: Duration(seconds: 2),
                    ),
                  );
                  context.goNamed(Routes.login);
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
              builder: (context, state) {
                if (state is AuthStateLoading) {
                  return const Text("LOADING...");
                }
                return const Text("RESET PASSWORD");
              },
            ),
          ),
        ],
      ),
    );
  }
}
