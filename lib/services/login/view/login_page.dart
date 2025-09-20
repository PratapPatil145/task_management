import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appscrip_task_management/services/login/bloc/auth_bloc.dart';
import 'package:appscrip_task_management/services/login/model/login_model.dart';
import 'package:appscrip_task_management/services/task/ui/task_list_page.dart';
import 'package:appscrip_task_management/view/components/common_button.dart';
import 'package:appscrip_task_management/view/utility/loading_status.dart';
import 'package:appscrip_task_management/view/utility/utils.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  LoadingStatus status= LoadingStatus.initial;

  List<Task> tasks=[];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    tasks = [
      Task(
        title: "Review PR",
        description: "Review the pull request for bug fixes",
        dueDate: DateTime.now().add(Duration(days: 2)),
        priority: "High",
        status: "In Progress",
        assignedUser: "Alice",
      ),
      Task(
        title: "Release Update",
        description: "Release the new app version",
        dueDate: DateTime.now().add(Duration(days: 5)),
        priority: "Medium",
        status: "To-Do",
        assignedUser: "Bob",
      ),

    ];



  }
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      BlocProvider.of<AuthBloc>(
        context,
      ).add(AuthEvent.signIn(userName: email, password: password));
      // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Logged in as $email')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6D0EB5), Color(0xFF4059F1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Login',
                        style: TextStyle(
                          color: Color(0xFF4059F1),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Email is required';
                          }
                          final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                          if (!emailRegex.hasMatch(value)) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      BlocListener<AuthBloc, AuthState>(
                        listener: (context, state) => state.maybeWhen(
                          loading: (l) => status = l,
                          failure: (l, failure) {
                            failure.maybeWhen(
                                anotherFailure: (errorMsg) => Utils.showToast(errorMsg), orElse: () {});
                            return status = l;
                          },
                          success: (l,LoginModel){
                            status=l;
                            return Navigator.push(context, MaterialPageRoute(builder: (context)=>TaskListPage(tasks: tasks,)));
                          },
                          orElse: () => null,
                        ),
                        child: BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) => CommonButton(
                            width: double.infinity,
                            label: "Login" ?? "",
                            // load: status == LoadingStatus.loading ? true : false,
                            onPressed: () {
                              print("login button taped---------");
                              if (_formKey.currentState?.validate() ?? false) {
                                if (_emailController.text.trim().isNotEmpty &&
                                    _passwordController.text
                                        .trim()
                                        .isNotEmpty) {
                                  try {
                                    BlocProvider.of<AuthBloc>(context).add(
                                      AuthEvent.signIn(
                                        userName: _emailController.text,
                                        password: _passwordController.text,
                                      ),
                                    );
                                  }  catch (e) {
                                    print(e);
                                  }
                                }
                              }
                            },
                          ),
                        ),
                      ),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Login',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
