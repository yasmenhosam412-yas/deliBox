import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'rating_state.dart';

class RatingCubit extends Cubit<RatingState> {
 RatingCubit() : super(RatingInitial());

  int selectedStars = 0;
  final commentController = TextEditingController();


  void updateStars(int stars) {
    selectedStars = stars;
    emit(RatingStarsChanged());
  }

  void submitRating() async {
    if (selectedStars == 0) {
      emit(RatingError("برجاء اختيار عدد النجوم لتقييم الطلب أولاً"));
      return;
    }

    emit(RatingLoading());
    try {
      // API

      await Future.delayed(const Duration(seconds: 2));
      emit(RatingSuccess());
    } catch (e) {
      emit(RatingError("فشل في إرسال التقييم، حاول مجدداً"));
    }
  }
}
