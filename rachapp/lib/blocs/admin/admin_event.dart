part of 'admin_bloc.dart';

abstract class AdminEvent extends Equatable {
  const AdminEvent();
  @override
  List<Object?> get props => [];
}

class LoadDashboardStats extends AdminEvent {}

class LoadColisList extends AdminEvent {
  final String? search;
  const LoadColisList({this.search});
  @override
  List<Object?> get props => [search];
}

class LoadColisDetail extends AdminEvent {
  final int colisId;
  const LoadColisDetail(this.colisId);
  @override
  List<Object?> get props => [colisId];
}

class UpdateColisStatutRequested extends AdminEvent {
  final int colisId;
  final String nouveauStatut;
  final int paysEtapeId;
  final String? note;
  const UpdateColisStatutRequested({
    required this.colisId,
    required this.nouveauStatut,
    required this.paysEtapeId,
    this.note,
  });
  @override
  List<Object?> get props => [colisId, nouveauStatut, paysEtapeId, note];
}

class AddEtapeRequested extends AdminEvent {
  final int colisId;
  final int paysEtapeId;
  final String description;
  const AddEtapeRequested({required this.colisId, required this.paysEtapeId, required this.description});
  @override
  List<Object?> get props => [colisId, paysEtapeId, description];
}

class CreateColisRequested extends AdminEvent {
  final Map<String, dynamic> colisData;
  const CreateColisRequested(this.colisData);
  @override
  List<Object?> get props => [colisData];
}

class BulkUpdateRequested extends AdminEvent {
  final int paysDestinationId;
  final int paysRelaisActuelId;
  final String nouveauStatut;
  final int nouveauPaysEtapeId;
  const BulkUpdateRequested({
    required this.paysDestinationId,
    required this.paysRelaisActuelId,
    required this.nouveauStatut,
    required this.nouveauPaysEtapeId,
  });
  @override
  List<Object?> get props => [paysDestinationId, paysRelaisActuelId, nouveauStatut, nouveauPaysEtapeId];
}

class CreateUserRequested extends AdminEvent {
  final String nom;
  final String email;
  final String motDePasse;
  final String role;
  final String? telephone;
  const CreateUserRequested({required this.nom, required this.email, required this.motDePasse, required this.role, this.telephone});
  @override
  List<Object?> get props => [nom, email, motDePasse, role, telephone];
}
