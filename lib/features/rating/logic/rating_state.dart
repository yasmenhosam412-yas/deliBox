abstract class RatingState {}
class RatingInitial extends RatingState {}
class RatingStarsChanged extends RatingState {}
class RatingOrderLoaded extends RatingState {}
class RatingLoading extends RatingState {}
class RatingSuccess extends RatingState {}

/// This place was rated before, so the screen should close.
class RatingAlreadyDone extends RatingState {}

class RatingError extends RatingState {
  final String error;
  RatingError(this.error);
}
