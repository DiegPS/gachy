import '../models/uigf_42_document.dart';
import '../validation/uigf_validation_result.dart';

abstract interface class UigfImporter {
  /// Validates and parses raw JSON string into a structured UIGF document.
  ({Uigf42Document? document, UigfValidationResult validation})
  parseAndValidate(String jsonString);
}
