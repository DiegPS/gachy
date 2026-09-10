import '../models/weapon_fate_state.dart';

abstract interface class WeaponFateRepository {
  Future<WeaponFateState?> getState({
    required String accountId,
    required String bannerId,
  });
  Future<void> saveState(WeaponFateState state);
  Future<void> clearState({
    required String accountId,
    required String bannerId,
  });
}
