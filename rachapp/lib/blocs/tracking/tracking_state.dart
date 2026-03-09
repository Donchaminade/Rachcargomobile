part of 'tracking_bloc.dart';

abstract class TrackingState extends Equatable {
  const TrackingState();
  
  @override
  List<Object> get props => [];
}

class TrackingInitial extends TrackingState {}

class TrackingLoading extends TrackingState {}

class TrackingLoaded extends TrackingState {
  final List<Colis> colisList;

  const TrackingLoaded(this.colisList);

  @override
  List<Object> get props => [colisList];
}

class TrackingHistoryLoaded extends TrackingState {
  final List<String> history;

  const TrackingHistoryLoaded(this.history);

  @override
  List<Object> get props => [history];
}

class TrackingError extends TrackingState {
  final String message;

  const TrackingError(this.message);

  @override
  List<Object> get props => [message];
}
