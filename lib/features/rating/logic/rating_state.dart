abstract class RatingState {}
class RatingInitial extends RatingState {}
class RatingStarsChanged extends RatingState {}
class RatingLoading extends RatingState {}
class RatingSuccess extends RatingState {}
class RatingError extends RatingState {
  final String error;
  RatingError(this.error);
}
