import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_citas/core/theme/app_theme.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_bloc.dart';
import 'package:medi_citas/injection_container.dart';
import 'package:medi_citas/navigation/app_router.dart';

class MediCitasApp extends StatelessWidget {
  const MediCitasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<HistoryBloc>(),
        ),
      ],
      child: MaterialApp.router(
        title: 'MediCitas',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: appRouter,
      ),
    );
  }
}
