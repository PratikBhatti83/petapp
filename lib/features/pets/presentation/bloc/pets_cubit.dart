import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/pet_profile.dart';

class PetsState extends Equatable {
  final List<PetProfile> pets;

  const PetsState({this.pets = const []});

  @override
  List<Object?> get props => [pets];
}

/// Manages pet profiles with persistence.
class PetsCubit extends Cubit<PetsState> {
  final SharedPreferences _prefs;
  static const _key = 'pet_profiles';

  PetsCubit(this._prefs) : super(const PetsState()) {
    _load();
  }

  void _load() {
    final json = _prefs.getString(_key);
    if (json != null) {
      final list = (jsonDecode(json) as List)
          .map((e) => PetProfile.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(PetsState(pets: list));
    } else {
      // First launch — seed with a default pet
      const seed = PetsState(pets: [
        PetProfile(
          id: '1',
          name: 'Buddy',
          type: 'Dog',
          breed: 'Golden Retriever',
          age: 3,
        ),
      ]);
      emit(seed);
      _save(seed.pets);
    }
  }

  void _save(List<PetProfile> pets) {
    _prefs.setString(_key, jsonEncode(pets.map((p) => p.toJson()).toList()));
  }

  void addPet(PetProfile pet) {
    final updated = [...state.pets, pet];
    emit(PetsState(pets: updated));
    _save(updated);
  }

  void deletePet(String id) {
    final updated = state.pets.where((p) => p.id != id).toList();
    emit(PetsState(pets: updated));
    _save(updated);
  }
}
