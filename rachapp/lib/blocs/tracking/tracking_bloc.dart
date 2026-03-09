import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/colis_model.dart';
import '../../data/repositories/tracking_repository.dart';

part 'tracking_event.dart';
part 'tracking_state.dart';

class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  final TrackingRepository trackingRepository;

  TrackingBloc({required this.trackingRepository}) : super(TrackingInitial()) {
    on<LoadTrackingHistory>(_onLoadHistory);
    on<TrackPackageRequested>(_onTrackPackage);
  }

  Future<void> _onLoadHistory(LoadTrackingHistory event, Emitter<TrackingState> emit) async {
    final history = await trackingRepository.getTrackingHistory();
    emit(TrackingHistoryLoaded(history));
  }

  Future<void> _onTrackPackage(TrackPackageRequested event, Emitter<TrackingState> emit) async {
    emit(TrackingLoading());
    try {
      final results = await trackingRepository.trackColis(event.query);
      emit(TrackingLoaded(results));
    } catch (e) {
      emit(TrackingError(e.toString()));
    }
  }
}
