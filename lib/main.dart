import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'config/app_theme.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/auth_state.dart';
import 'cubits/book_cubit.dart';
import 'cubits/book_state.dart';
import 'cubits/loan_cubit.dart';
import 'cubits/loan_state.dart';
import 'pages/home_page.dart';
import 'services/api_service.dart';
import 'utils/helpers.dart';

void main() => runApp(MyApp(api: ApiService()));

class MyApp extends StatelessWidget {
  final ApiService api;
  const MyApp({super.key, required this.api});
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => AuthCubit(api)..checkLogin()),
      BlocProvider(create: (_) => BookCubit(api)..load()),
      BlocProvider(create: (_) => LoanCubit(api)),
    ],
    child: MultiBlocListener(listeners: [
      BlocListener<AuthCubit, AuthState>(listener: (context, state) {
        if (state.message != null) showMessage(state.message!, isError: state.isError);
        if (state.user == null && !state.isLoading && !state.isChecking) {
          context.read<LoanCubit>().reset();
        }
      }),
      BlocListener<BookCubit, BookState>(listener: (_, state) {
        if (state.error != null) showMessage(state.error!, isError: true);
        if (state.message != null) showMessage(state.message!);
      }),
      BlocListener<LoanCubit, LoanState>(listener: (_, state) {
        if (state.error != null) showMessage(state.error!, isError: true);
        if (state.message != null) showMessage(state.message!);
      }),
    ], child: MaterialApp(title: 'SiPustaka', debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey, theme: AppTheme.light, home: const HomePage())),
  );
}
