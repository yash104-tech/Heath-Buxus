import 'conditions_models.dart';
import 'medical_contacts_models.dart';
import 'vitals_models.dart';

/// Boundary for everything under the My Health tab except Personal
/// Details (which lives on [HealthProfile]/profile_service) and
/// Immunizations/Insurance/Physical Activities (their own feature
/// modules). A real implementation persists to the local encrypted
/// database and syncs via the Cloud Platform API.
abstract interface class PersonalHealthRepository {
  // Clinical Vitals
  Future<List<VitalsEntry>> getVitalsEntries();
  Future<VitalsEntry> addVitalsEntry(VitalsEntry entry);
  Future<void> deleteVitalsEntry(String id);

  // Known medical conditions
  Future<List<MedicalCondition>> getConditions();
  Future<MedicalCondition> addCondition(MedicalCondition condition);
  Future<void> deleteCondition(String id);

  // Family medical history
  Future<List<FamilyMedicalHistoryEntry>> getFamilyHistory();
  Future<FamilyMedicalHistoryEntry> addFamilyHistory(
    FamilyMedicalHistoryEntry entry,
  );
  Future<void> deleteFamilyHistory(String id);

  // Allergies
  Future<List<Allergy>> getAllergies();
  Future<Allergy> addAllergy(Allergy allergy);
  Future<void> deleteAllergy(String id);

  // Habits
  Future<List<Habit>> getHabits();
  Future<Habit> addHabit(Habit habit);
  Future<void> deleteHabit(String id);

  // Menstrual info (nullable: not every profile has this)
  Future<MenstrualInfo?> getMenstrualInfo();
  Future<MenstrualInfo> updateMenstrualInfo(MenstrualInfo info);

  // Medical contacts
  Future<MedicalContacts> getMedicalContacts();
  Future<MedicalContacts> updateMedicalContacts(MedicalContacts contacts);
}
