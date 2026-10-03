import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';

class AppBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    if (kDebugMode) {
      print('🔄 الـ Cubit الحالي: ${bloc.runtimeType} -> التغيير: $change');
    }
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    if (kDebugMode) {
      print('❌ خطأ في الـ Cubit: ${bloc.runtimeType} -> الخطأ: $error');
    }
    super.onError(bloc, error, stackTrace);
  }
}
