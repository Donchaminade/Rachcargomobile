import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/admin_repository.dart';

part 'admin_event.dart';
part 'admin_state.dart';

class AdminBloc extends Bloc<AdminEvent, AdminState> {
  final AdminRepository adminRepository;

  AdminBloc({required this.adminRepository}) : super(AdminInitial()) {
    on<LoadDashboardStats>(_onLoadStats);
    on<LoadColisList>(_onLoadColisList);
    on<LoadColisDetail>(_onLoadColisDetail);
    on<UpdateColisStatutRequested>(_onUpdateStatut);
    on<AddEtapeRequested>(_onAddEtape);
    on<CreateColisRequested>(_onCreateColis);
    on<BulkUpdateRequested>(_onBulkUpdate);
    on<CreateUserRequested>(_onCreateUser);
  }

  Future<void> _onLoadStats(LoadDashboardStats event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      final stats = await adminRepository.getDashboardStats();
      final pays = await adminRepository.getPays();
      emit(AdminDashboardLoaded(stats: stats, pays: pays));
    } catch (e) {
      emit(AdminError(_clean(e)));
    }
  }

  Future<void> _onLoadColisList(LoadColisList event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      final colisList = await adminRepository.getColisList(search: event.search);
      final pays = await adminRepository.getPays();
      emit(AdminColisListLoaded(colisList: colisList, pays: pays));
    } catch (e) {
      emit(AdminError(_clean(e)));
    }
  }

  Future<void> _onLoadColisDetail(LoadColisDetail event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      final colis = await adminRepository.getColisDetail(event.colisId);
      final pays = await adminRepository.getPays();
      emit(AdminColisDetailLoaded(colis: colis, pays: pays));
    } catch (e) {
      emit(AdminError(_clean(e)));
    }
  }

  Future<void> _onUpdateStatut(UpdateColisStatutRequested event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      await adminRepository.updateColisStatut(
        colisId: event.colisId,
        nouveauStatut: event.nouveauStatut,
        paysEtapeId: event.paysEtapeId,
        note: event.note,
      );
      emit(const AdminActionSuccess("Statut mis à jour !"));
    } catch (e) {
      emit(AdminError(_clean(e)));
    }
  }

  Future<void> _onAddEtape(AddEtapeRequested event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      await adminRepository.addEtape(
        colisId: event.colisId,
        paysEtapeId: event.paysEtapeId,
        description: event.description,
      );
      emit(const AdminActionSuccess("Position enregistrée !"));
    } catch (e) {
      emit(AdminError(_clean(e)));
    }
  }

  Future<void> _onCreateColis(CreateColisRequested event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      final trackingNumber = await adminRepository.createColis(event.colisData);
      emit(AdminActionSuccess("Colis créé !", extraData: trackingNumber));
      add(LoadDashboardStats());
    } catch (e) {
      emit(AdminError(_clean(e)));
    }
  }

  Future<void> _onBulkUpdate(BulkUpdateRequested event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      final count = await adminRepository.bulkUpdateStatus(
        paysDestinationId: event.paysDestinationId,
        paysRelaisActuelId: event.paysRelaisActuelId,
        nouveauStatut: event.nouveauStatut,
        nouveauPaysEtapeId: event.nouveauPaysEtapeId,
      );
      emit(AdminActionSuccess("$count colis mis à jour !"));
      add(LoadDashboardStats());
    } catch (e) {
      emit(AdminError(_clean(e)));
    }
  }

  Future<void> _onCreateUser(CreateUserRequested event, Emitter<AdminState> emit) async {
    emit(AdminLoading());
    try {
      await adminRepository.createUtilisateur(
        nom: event.nom,
        email: event.email,
        motDePasse: event.motDePasse,
        role: event.role,
        telephone: event.telephone,
      );
      emit(AdminActionSuccess("Utilisateur (${event.role}) créé !"));
      add(LoadDashboardStats());
    } catch (e) {
      emit(AdminError(_clean(e)));
    }
  }

  String _clean(Object e) => e.toString().replaceAll('Exception: ', '');
}
