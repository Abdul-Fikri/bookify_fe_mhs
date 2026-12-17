import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';
import '../../routes/router.dart';

class ForgotPasswordPage extends StatelessWidget {
  ForgotPasswordPage({super.key});

  final TextEditingController emailC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("FORGOT PASSWORD"),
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
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => context.goNamed(Routes.login),
                child: const Text("Back to Login"),
              ),
              TextButton(
                onPressed: () => context.goNamed(Routes.resetPassword),
                child: const Text("Have a token? Reset Password"),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              context.read<AuthBloc>().add(
                    AuthEventForgotPassword(emailC.text.trim()),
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
                if (state is AuthStateForgotPassword) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.response.message),
                      duration: const Duration(seconds: 3),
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
              builder: (context, state) {
                if (state is AuthStateLoading) {
                  return const Text("LOADING...");
                }
                return const Text("SEND RESET LINK");
              },
            ),
          ),
          const SizedBox(height: 20),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is! AuthStateForgotPassword) {
                return const SizedBox.shrink();
              }

              final res = state.response;
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(res.message),
                      if (res.token != null && res.token!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          "Token:",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SelectableText(res.token!),
                      ],
                      if (res.resetUrl != null &&
                          res.resetUrl!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          "Reset URL:",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SelectableText(res.resetUrl!),
                      ],
                      if (res.token != null && res.token!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              context.goNamed(
                                Routes.resetPassword,
                                extra: {
                                  'email': emailC.text.trim(),
                                  'token': res.token!,
                                },
                              );
                            },
                            child: const Text("GUNAKAN TOKEN & RESET PASSWORD"),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
