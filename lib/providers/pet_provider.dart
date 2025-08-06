import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pet.dart';
import '../database/database_helper.dart';

class PetNotifier extends StateNotifier<AsyncValue<List<Pet>>> {
  PetNotifier() : super(const AsyncValue.loading()) {
    loadPets();
  }

  final _databaseHelper = DatabaseHelper.instance;

  Future<void> loadPets() async {
    try {
      state = const AsyncValue.loading();
      final pets = await _databaseHelper.getPets();
      state = AsyncValue.data(pets);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addPet(Pet pet) async {
    try {
      await _databaseHelper.insertPet(pet);
      await loadPets();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updatePet(Pet pet) async {
    try {
      await _databaseHelper.updatePet(pet);
      await loadPets();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deletePet(int petId) async {
    try {
      await _databaseHelper.deletePet(petId);
      await loadPets();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<Pet?> getPetById(int id) async {
    try {
      return await _databaseHelper.getPetById(id);
    } catch (error) {
      return null;
    }
  }
}

final petProvider = StateNotifierProvider<PetNotifier, AsyncValue<List<Pet>>>(
  (ref) => PetNotifier(),
);

final selectedPetProvider = StateProvider<Pet?>((ref) => null);

final currentPetProvider = Provider<Pet?>((ref) {
  final pets = ref.watch(petProvider);
  final selectedPet = ref.watch(selectedPetProvider);
  
  return pets.when(
    data: (petList) {
      if (selectedPet != null) {
        return petList.firstWhere(
          (pet) => pet.id == selectedPet.id,
          orElse: () => petList.isNotEmpty ? petList.first : selectedPet,
        );
      }
      return petList.isNotEmpty ? petList.first : null;
    },
    loading: () => selectedPet,
    error: (_, __) => selectedPet,
  );
});