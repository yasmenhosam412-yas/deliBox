import '../data/models/service_model.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeTabChanged extends HomeState {
  final int index;
  HomeTabChanged(this.index);
}

class HomeServicesLoading extends HomeState {}

class HomeServicesSuccess extends HomeState {
  final List<ServiceModel> services;
  HomeServicesSuccess(this.services);
}

class HomeServicesError extends HomeState {
  final String errorMessage;
  HomeServicesError(this.errorMessage);
}
