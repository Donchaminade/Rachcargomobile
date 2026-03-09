import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'blocs/auth/auth_bloc.dart';
import 'blocs/tracking/tracking_bloc.dart';
import 'blocs/admin/admin_bloc.dart';
import 'core/theme/app_colors.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/tracking_repository.dart';
import 'data/repositories/admin_repository.dart';
import 'presentation/screens/auth/login_screen.dart';

// Placeholder for now, implemented next
import 'presentation/screens/admin/admin_dashboard.dart';
import 'presentation/screens/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final AuthRepository authRepository = AuthRepository();
  
  runApp(MyApp(authRepository: authRepository));
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;

  const MyApp({Key? key, required this.authRepository}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(authRepository: authRepository)..add(CheckAuthStatus()),
        ),
        BlocProvider<TrackingBloc>(
          create: (context) => TrackingBloc(trackingRepository: TrackingRepository()),
        ),
        BlocProvider<AdminBloc>(
          create: (context) => AdminBloc(adminRepository: AdminRepository()),
        ),
      ],
      child: MaterialApp(
        title: 'Rachcargo Logistics',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.background,
          textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primaryDark,
            elevation: 0,
            centerTitle: true,
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
