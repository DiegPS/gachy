import 'dart:convert';

import '../models/uigf_42_document.dart';
import '../validation/uigf_validation_result.dart';
import '../validation/uigf_42_validator.dart';
import 'uigf_importer.dart';

class Uigf42Importer implements UigfImporter {
  const Uigf42Importer();

  @override
  ({Uigf42Document? document, UigfValidationResult validation})
  parseAndValidate(String jsonString) {
    Map<String, dynamic> rootMap;
    try {
      final decoded = json.decode(jsonString);
      if (decoded is! Map) {
        return (
          document: null,
          validation: const UigfValidationResult(
            isValid: false,
            issues: [
              UigfValidationIssue(
                severity: UigfIssueSeverity.fatal,
                code: 'ROOT_NOT_OBJECT',
                message: 'UIGF document must be a JSON object.',
                path: r'$',
              ),
            ],
          ),
        );
      }
      rootMap = Map<String, dynamic>.from(decoded);
    } catch (e) {
      return (
        document: null,
        validation: UigfValidationResult(
          isValid: false,
          issues: [
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'MALFORMED_JSON',
              message: 'Failed to parse JSON: $e',
              path: r'$',
            ),
          ],
        ),
      );
    }

    final validation = Uigf42Validator.validateDocument(rootMap);
    if (!validation.isValid) {
      return (document: null, validation: validation);
    }

    try {
      final doc = Uigf42Document.fromJson(rootMap);
      return (document: doc, validation: validation);
    } catch (e) {
      return (
        document: null,
        validation: UigfValidationResult(
          isValid: false,
          issues: [
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'DTO_DESERIALIZATION_ERROR',
              message: 'Error instantiating UIGF DTO models: $e',
              path: r'$',
            ),
            ...validation.issues,
          ],
        ),
      );
    }
  }
}
