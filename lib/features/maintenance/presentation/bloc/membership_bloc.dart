import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/membership_repository.dart';
import 'membership_event.dart';
import 'membership_state.dart';

class MembershipBloc extends Bloc<MembershipEvent, MembershipState> {
  final MembershipRepository _repository;

  MembershipBloc(this._repository) : super(const MembershipInitial()) {
    on<LoadMemberships>(_onLoad);
    on<AddMembership>(_onAdd);
    on<UpdateMembership>(_onUpdate);
    on<SearchMembership>(_onSearch);
  }

  Future<void> _onLoad(
      LoadMemberships event,
      Emitter<MembershipState> emit,
      ) async {
    emit(const MembershipLoading());
    try {
      final list = await _repository.getAll();
      emit(MembershipsLoaded(list));
    } catch (e) {
      emit(MembershipError(e.toString()));
    }
  }

  Future<void> _onAdd(
      AddMembership event,
      Emitter<MembershipState> emit,
      ) async {
    emit(const MembershipLoading());
    try {
      await _repository.add(event.membership);
      emit(MembershipAdded(event.membership));
    } catch (e) {
      emit(MembershipError(e.toString()));
    }
  }

  Future<void> _onUpdate(
      UpdateMembership event,
      Emitter<MembershipState> emit,
      ) async {
    emit(const MembershipLoading());
    try {
      await _repository.update(event.membership);
      emit(MembershipUpdated(event.membership));
    } catch (e) {
      emit(MembershipError(e.toString()));
    }
  }

  Future<void> _onSearch(
      SearchMembership event,
      Emitter<MembershipState> emit,
      ) async {
    emit(const MembershipLoading());
    try {
      final result = await _repository.findByNumber(event.membershipNumber);
      emit(MembershipSearchResult(result));
    } catch (e) {
      emit(MembershipError(e.toString()));
    }
  }
}