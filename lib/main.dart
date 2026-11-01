import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/app_bloc_observer.dart';
import 'core/routes/route_generator.dart';
import 'core/routes/routes.dart';
import 'features/auth/logic/auth_cubit.dart';

void main() {
  Bloc.observer = AppBlocObserver();

  runApp(const DeliBox());
}

class DeliBox extends StatelessWidget {
  const DeliBox({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      minTextAdapt: true,
      splitScreenMode: true,

      builder: (context, child) {
        return BlocProvider(
          create: (context) => AuthCubit(),
          child: MaterialApp(
            title: 'DeliBox',
            debugShowCheckedModeBanner: false,
            initialRoute: Routes.login,

            onGenerateRoute: RouteGenerator.getRoute,

          ),
        );
      },
    );
  }
}
