part of 'tracking_bloc.dart';

abstract class TrackingEvent extends Equatable {
  const TrackingEvent();

  @override
  List<Object> get props => [];
}

class LoadTrackingHistory extends TrackingEvent {}

class TrackPackageRequested extends TrackingEvent {
  final String query;

  const TrackPackageRequested(this.query);

  @override
  List<Object> get props => [query];
}
