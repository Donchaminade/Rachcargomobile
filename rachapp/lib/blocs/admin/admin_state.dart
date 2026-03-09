part of 'admin_bloc.dart';

abstract class AdminState extends Equatable {
  const AdminState();
  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {}
class AdminLoading extends AdminState {}

class AdminDashboardLoaded extends AdminState {
  final Map<String, dynamic> stats;
  final List<Map<String, dynamic>> pays;
  const AdminDashboardLoaded({required this.stats, required this.pays});
  @override
  List<Object?> get props => [stats, pays];
}

class AdminColisListLoaded extends AdminState {
  final List<Map<String, dynamic>> colisList;
  final List<Map<String, dynamic>> pays;
  const AdminColisListLoaded({required this.colisList, required this.pays});
  @override
  List<Object?> get props => [colisList, pays];
}

class AdminColisDetailLoaded extends AdminState {
  final Map<String, dynamic> colis;
  final List<Map<String, dynamic>> pays;
  const AdminColisDetailLoaded({required this.colis, required this.pays});
  @override
  List<Object?> get props => [colis, pays];
}

class AdminError extends AdminState {
  final String message;
  const AdminError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminActionSuccess extends AdminState {
  final String message;
  final String? extraData; // optional tracking number etc.
  const AdminActionSuccess(this.message, {this.extraData});
  @override
  List<Object?> get props => [message, extraData];
}
