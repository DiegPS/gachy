import 'uigf_validation_result.dart';

/// Comprehensive schema validator for UIGF 4.2 documents and records.
/// Uniformed Interchangeable GachaLog Format standard.
class Uigf42Validator {
  static final RegExp _idRegex = RegExp(r'^[0-9]{1,19}$');
  static final RegExp _numericRegex = RegExp(r'^[0-9]+$');
  static final RegExp _timeFormatRegex = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2}):(\d{2})$',
  );

  static const Set<String> _validUigfGachaTypes = {
    '100', // Beginner Wish
    '200', // Standard Wish
    '301', // Character Event Wish (shared pity pool)
    '302', // Weapon Event Wish
    '500', // Chronicled Wish
  };

  static const Set<String> _validRawGachaTypes = {
    '100', // Beginner
    '200', // Standard
    '301', // Character Event 1
    '302', // Weapon Event
    '400', // Character Event 2
    '500', // Chronicled Wish
  };

  static const Set<String> _validOpGachaTypes = {
    '1000',
    '2000',
    '20011',
    '20012',
    '20021',
    '20022',
  };

  /// Returns true if [id] conforms to the 1..19 digits numeric constraint.
  static bool validateRecordId(String id) => _idRegex.hasMatch(id);

  /// Returns true if [timeString] is a strictly valid calendar date/time.
  static bool validateCalendarTime(String timeString) =>
      validateRealCalendarTime(timeString) == null;

  /// Validates an individual hk4e wish entry against the schema.
  static UigfValidationResult validateHk4eWish(
    Map<String, dynamic> wish,
    String path,
  ) {
    final issues = _validateHk4eWishRecord(wish, path);
    final hasFatal = issues.any((i) => i.severity == UigfIssueSeverity.fatal);
    return UigfValidationResult(isValid: !hasFatal, issues: issues);
  }

  /// Validates an individual hk4e_ugc record against the schema.
  static UigfValidationResult validateHk4eUgcRecord(
    Map<String, dynamic> rec,
    String path,
  ) {
    final issues = _validateHk4eUgcRecord(rec, path);
    final hasFatal = issues.any((i) => i.severity == UigfIssueSeverity.fatal);
    return UigfValidationResult(isValid: !hasFatal, issues: issues);
  }

  /// Validates a parsed JSON root map against the UIGF specification.
  static UigfValidationResult validateDocument(Map<String, dynamic> root) {
    final issues = <UigfValidationIssue>[];
    int totalAccounts = 0;
    int totalWishes = 0;
    int totalUgc = 0;
    int unresolvedItemIds = 0;

    // 1. Root info validation (MANDATORY)
    if (!root.containsKey('info') || root['info'] == null) {
      issues.add(
        const UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'MISSING_INFO',
          message: 'UIGF document root must contain an "info" object.',
          path: 'info',
        ),
      );
      return UigfValidationResult(isValid: false, issues: issues);
    }

    final rawInfo = root['info'];
    if (rawInfo is! Map) {
      issues.add(
        const UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'INVALID_INFO_TYPE',
          message: 'The "info" property must be a JSON object.',
          path: 'info',
        ),
      );
      return UigfValidationResult(isValid: false, issues: issues);
    }

    final info = Map<String, dynamic>.from(rawInfo);

    // Validate version
    final versionStr = info['version']?.toString().trim() ?? '';
    if (versionStr.isEmpty) {
      issues.add(
        const UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'MISSING_VERSION',
          message: 'The "info.version" string is required.',
          path: 'info.version',
        ),
      );
    } else if (versionStr.startsWith('v3') ||
        versionStr.startsWith('v2') ||
        versionStr.startsWith('v1')) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'UNSUPPORTED_LEGACY_VERSION',
          message:
              'Legacy UIGF version "$versionStr" is not supported by the UIGF v4 parser. Please use a UIGF v4 converter.',
          path: 'info.version',
        ),
      );
    } else if (versionStr != 'v4.2' &&
        versionStr != 'v4.1' &&
        versionStr != 'v4.0') {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.warning,
          code: 'UNKNOWN_FUTURE_VERSION',
          message:
              'Document version "$versionStr" is newer than implemented v4.2 baseline. Parsing will proceed in compatibility mode.',
          path: 'info.version',
        ),
      );
    }

    // Validate export_app
    if (info['export_app'] == null ||
        info['export_app'].toString().trim().isEmpty) {
      issues.add(
        const UigfValidationIssue(
          severity: UigfIssueSeverity.warning,
          code: 'MISSING_EXPORT_APP',
          message:
              'Field "info.export_app" should identify the exporting tool.',
          path: 'info.export_app',
        ),
      );
    }

    // 2. Validate hk4e (Genshin Impact Standard Wishes)
    final rawHk4e = root['hk4e'];
    if (rawHk4e == null) {
      // UIGF root requires only 'info'. If hk4e is absent, document is structurally valid
      // but contains no Genshin data (e.g. only Star Rail or ZZZ).
      issues.add(
        const UigfValidationIssue(
          severity: UigfIssueSeverity.info,
          code: 'NO_GENSHIN_DATA',
          message: 'Valid UIGF document, but no "hk4e" (Genshin Impact) data section was found.',
          path: 'hk4e',
        ),
      );
    } else if (rawHk4e is! List) {
      issues.add(
        const UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'INVALID_HK4E_TYPE',
          message: 'The "hk4e" section must be a JSON array of accounts.',
          path: 'hk4e',
        ),
      );
    } else {
      totalAccounts = rawHk4e.length;
      if (totalAccounts == 0) {
        issues.add(
          const UigfValidationIssue(
            severity: UigfIssueSeverity.info,
            code: 'EMPTY_HK4E_ACCOUNTS',
            message: 'The "hk4e" array is empty.',
            path: 'hk4e',
          ),
        );
      }

      for (int a = 0; a < rawHk4e.length; a++) {
        final accRaw = rawHk4e[a];
        final accPath = 'hk4e[$a]';
        if (accRaw is! Map) {
          issues.add(
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'INVALID_ACCOUNT_ENTRY',
              message: 'Account entry at $accPath must be an object.',
              path: accPath,
            ),
          );
          continue;
        }

        final acc = Map<String, dynamic>.from(accRaw);
        final uidStr = acc['uid']?.toString().trim() ?? '';
        if (uidStr.isEmpty) {
          issues.add(
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'MISSING_UID',
              message: 'Account at $accPath is missing required "uid".',
              path: '$accPath.uid',
            ),
          );
        }

        if (!acc.containsKey('timezone') || acc['timezone'] == null) {
          issues.add(
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'MISSING_TIMEZONE',
              message:
                  'Account at $accPath is missing required integer "timezone".',
              path: '$accPath.timezone',
            ),
          );
        }

        final rawList = acc['list'];
        if (rawList == null) {
          issues.add(
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'MISSING_WISH_LIST',
              message: 'Account at $accPath is missing "list" array.',
              path: '$accPath.list',
            ),
          );
        } else if (rawList is! List) {
          issues.add(
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'INVALID_WISH_LIST_TYPE',
              message: 'Account "list" at $accPath.list must be an array.',
              path: '$accPath.list',
            ),
          );
        } else {
          totalWishes += rawList.length;
          for (int w = 0; w < rawList.length; w++) {
            final wishRaw = rawList[w];
            final wishPath = '$accPath.list[$w]';
            if (wishRaw is! Map) {
              issues.add(
                UigfValidationIssue(
                  severity: UigfIssueSeverity.fatal,
                  code: 'INVALID_WISH_ENTRY',
                  message: 'Wish record at $wishPath must be an object.',
                  path: wishPath,
                ),
              );
              continue;
            }

            final wish = Map<String, dynamic>.from(wishRaw);
            final wishIssues = _validateHk4eWishRecord(wish, wishPath);
            issues.addAll(wishIssues);
            if (wish['item_id'] == null ||
                wish['item_id'].toString().trim().isEmpty) {
              unresolvedItemIds++;
            }
          }
        }
      }
    }

    void validateGameSection(
      String section,
      Set<String> allowedTypes, {
      required bool requiresGachaId,
    }) {
      final rawAccounts = root[section];
      if (rawAccounts == null) return;
      if (rawAccounts is! List) {
        issues.add(
          UigfValidationIssue(
            severity: UigfIssueSeverity.fatal,
            code: 'INVALID_${section.toUpperCase()}_TYPE',
            message: 'The "$section" section must be an array of accounts.',
            path: section,
          ),
        );
        return;
      }
      totalAccounts += rawAccounts.length;
      for (
        var accountIndex = 0;
        accountIndex < rawAccounts.length;
        accountIndex++
      ) {
        final accountPath = '$section[$accountIndex]';
        final rawAccount = rawAccounts[accountIndex];
        if (rawAccount is! Map) {
          issues.add(
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'INVALID_GAME_ACCOUNT',
              message: 'Account at $accountPath must be an object.',
              path: accountPath,
            ),
          );
          continue;
        }
        final account = Map<String, dynamic>.from(rawAccount);
        if ((account['uid']?.toString().trim() ?? '').isEmpty) {
          issues.add(
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'MISSING_UID',
              message: 'Account at $accountPath is missing required "uid".',
              path: '$accountPath.uid',
            ),
          );
        }
        if (account['timezone'] is! int) {
          issues.add(
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'INVALID_TIMEZONE',
              message: 'Account at $accountPath requires integer "timezone".',
              path: '$accountPath.timezone',
            ),
          );
        }
        final records = account['list'];
        if (records is! List) {
          issues.add(
            UigfValidationIssue(
              severity: UigfIssueSeverity.fatal,
              code: 'INVALID_PULL_LIST',
              message: 'Account at $accountPath requires a "list" array.',
              path: '$accountPath.list',
            ),
          );
          continue;
        }
        totalWishes += records.length;
        for (var recordIndex = 0; recordIndex < records.length; recordIndex++) {
          final recordPath = '$accountPath.list[$recordIndex]';
          final rawRecord = records[recordIndex];
          if (rawRecord is! Map) {
            issues.add(
              UigfValidationIssue(
                severity: UigfIssueSeverity.fatal,
                code: 'INVALID_PULL_ENTRY',
                message: 'Pull at $recordPath must be an object.',
                path: recordPath,
              ),
            );
            continue;
          }
          final record = Map<String, dynamic>.from(rawRecord);
          final id = record['id']?.toString() ?? '';
          final type = record['gacha_type']?.toString() ?? '';
          final itemId = record['item_id']?.toString() ?? '';
          final time = record['time']?.toString() ?? '';
          if (!_idRegex.hasMatch(id)) {
            issues.add(
              UigfValidationIssue(
                severity: UigfIssueSeverity.fatal,
                code: 'INVALID_RECORD_ID',
                message: 'Pull ID must contain 1 to 19 digits.',
                path: '$recordPath.id',
              ),
            );
          }
          if (!allowedTypes.contains(type)) {
            issues.add(
              UigfValidationIssue(
                severity: UigfIssueSeverity.fatal,
                code: 'INVALID_GACHA_TYPE',
                message: 'Pool type "$type" is invalid for $section.',
                path: '$recordPath.gacha_type',
              ),
            );
          }
          if (itemId.isEmpty) {
            issues.add(
              UigfValidationIssue(
                severity: UigfIssueSeverity.fatal,
                code: 'MISSING_ITEM_ID',
                message: 'Pull is missing required "item_id".',
                path: '$recordPath.item_id',
              ),
            );
          }
          if (validateRealCalendarTime(time) != null) {
            issues.add(
              UigfValidationIssue(
                severity: UigfIssueSeverity.fatal,
                code: 'INVALID_TIME',
                message: 'Pull time must be a real YYYY-MM-DD HH:mm:ss value.',
                path: '$recordPath.time',
              ),
            );
          }
          if (requiresGachaId &&
              (record['gacha_id']?.toString().trim() ?? '').isEmpty) {
            issues.add(
              UigfValidationIssue(
                severity: UigfIssueSeverity.fatal,
                code: 'MISSING_GACHA_ID',
                message: 'Star Rail pulls require "gacha_id".',
                path: '$recordPath.gacha_id',
              ),
            );
          }
        }
      }
    }

    validateGameSection('hkrpg', const {
      '1',
      '2',
      '11',
      '12',
      '21',
      '22',
    }, requiresGachaId: true);
    validateGameSection('nap', const {
      '1',
      '2',
      '3',
      '5',
      '102',
      '103',
    }, requiresGachaId: false);

    // 3. Validate hk4e_ugc (Miliastra Wonderland)
    final rawHk4eUgc = root['hk4e_ugc'];
    if (rawHk4eUgc != null) {
      if (versionStr == 'v4.0' || versionStr == 'v4.1') {
        issues.add(
          UigfValidationIssue(
            severity: UigfIssueSeverity.warning,
            code: 'UGC_UNSUPPORTED_IN_VERSION',
            message:
                'Section "hk4e_ugc" was introduced in UIGF v4.2, but document declares "$versionStr".',
            path: 'hk4e_ugc',
          ),
        );
      }

      if (rawHk4eUgc is! List) {
        issues.add(
          const UigfValidationIssue(
            severity: UigfIssueSeverity.fatal,
            code: 'INVALID_HK4E_UGC_TYPE',
            message: 'The "hk4e_ugc" section must be a JSON array.',
            path: 'hk4e_ugc',
          ),
        );
      } else {
        for (int u = 0; u < rawHk4eUgc.length; u++) {
          final ugcAccRaw = rawHk4eUgc[u];
          final ugcPath = 'hk4e_ugc[$u]';
          if (ugcAccRaw is! Map) {
            issues.add(
              UigfValidationIssue(
                severity: UigfIssueSeverity.fatal,
                code: 'INVALID_UGC_ACCOUNT',
                message: 'UGC account entry at $ugcPath must be an object.',
                path: ugcPath,
              ),
            );
            continue;
          }

          final ugcAcc = Map<String, dynamic>.from(ugcAccRaw);
          final rawUgcList = ugcAcc['list'];
          if (rawUgcList is List) {
            totalUgc += rawUgcList.length;
            for (int r = 0; r < rawUgcList.length; r++) {
              final recRaw = rawUgcList[r];
              final recPath = '$ugcPath.list[$r]';
              if (recRaw is! Map) {
                issues.add(
                  UigfValidationIssue(
                    severity: UigfIssueSeverity.fatal,
                    code: 'INVALID_UGC_RECORD',
                    message: 'UGC record at $recPath must be an object.',
                    path: recPath,
                  ),
                );
                continue;
              }
              final rec = Map<String, dynamic>.from(recRaw);
              issues.addAll(_validateHk4eUgcRecord(rec, recPath));
            }
          }
        }
      }
    }

    final hasFatal = issues.any((i) => i.severity == UigfIssueSeverity.fatal);

    return UigfValidationResult(
      isValid: !hasFatal,
      issues: issues,
      totalAccountsFound: totalAccounts,
      totalWishesFound: totalWishes,
      totalUgcFound: totalUgc,
      unresolvedItemIdCount: unresolvedItemIds,
    );
  }

  static List<UigfValidationIssue> _validateHk4eWishRecord(
    Map<String, dynamic> wish,
    String path,
  ) {
    final issues = <UigfValidationIssue>[];

    // id: Required, 1..19 digits string
    if (!wish.containsKey('id') || wish['id'] == null) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'MISSING_RECORD_ID',
          message: 'Wish record is missing required "id".',
          path: '$path.id',
        ),
      );
    } else {
      final idStr = wish['id'].toString().trim();
      if (!_idRegex.hasMatch(idStr)) {
        issues.add(
          UigfValidationIssue(
            severity: UigfIssueSeverity.fatal,
            code: 'INVALID_RECORD_ID',
            message:
                'Record "id" must be a digits-only string between 1 and 19 characters (got "$idStr").',
            path: '$path.id',
          ),
        );
      }
    }

    // uigf_gacha_type: Required string
    if (!wish.containsKey('uigf_gacha_type') ||
        wish['uigf_gacha_type'] == null) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'MISSING_UIGF_GACHA_TYPE',
          message: 'Wish record is missing required "uigf_gacha_type".',
          path: '$path.uigf_gacha_type',
        ),
      );
    } else {
      final uigfTypeStr = wish['uigf_gacha_type'].toString().trim();
      if (!_validUigfGachaTypes.contains(uigfTypeStr)) {
        issues.add(
          UigfValidationIssue(
            severity: UigfIssueSeverity.fatal,
            code: 'INVALID_UIGF_GACHA_TYPE',
            message:
                'Invalid "uigf_gacha_type" "$uigfTypeStr". Must be one of: 100, 200, 301, 302, 500.',
            path: '$path.uigf_gacha_type',
          ),
        );
      }
    }

    // gacha_type: Required string
    if (!wish.containsKey('gacha_type') || wish['gacha_type'] == null) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'MISSING_GACHA_TYPE',
          message: 'Wish record is missing required raw "gacha_type".',
          path: '$path.gacha_type',
        ),
      );
    } else {
      final rawTypeStr = wish['gacha_type'].toString().trim();
      if (!_validRawGachaTypes.contains(rawTypeStr)) {
        issues.add(
          UigfValidationIssue(
            severity: UigfIssueSeverity.fatal,
            code: 'INVALID_RAW_GACHA_TYPE',
            message:
                'Invalid raw "gacha_type" "$rawTypeStr". Must be one of: 100, 200, 301, 302, 400, 500.',
            path: '$path.gacha_type',
          ),
        );
      }
    }

    // item_id: Required as field in schema, but may be empty string in real data
    if (!wish.containsKey('item_id')) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'MISSING_ITEM_ID_FIELD',
          message:
              'Wish record schema requires "item_id" property to be present.',
          path: '$path.item_id',
        ),
      );
    } else {
      final itemIdStr = wish['item_id']?.toString().trim() ?? '';
      if (itemIdStr.isEmpty) {
        issues.add(
          UigfValidationIssue(
            severity: UigfIssueSeverity.warning,
            code: 'EMPTY_ITEM_ID',
            message: 'Wish record has empty "item_id". Structurally valid, but identity is unresolved.',
            path: '$path.item_id',
          ),
        );
      }
    }

    // count: Must be String when present
    if (wish.containsKey('count') && wish['count'] != null) {
      if (wish['count'] is! String) {
        issues.add(
          UigfValidationIssue(
            severity: UigfIssueSeverity.fatal,
            code: 'INVALID_COUNT_TYPE',
            message:
                'Field "count" must be a String per UIGF schema (got ${wish['count'].runtimeType}).',
            path: '$path.count',
          ),
        );
      }
    }

    // time: Required, must be strict valid calendar date and time
    if (!wish.containsKey('time') || wish['time'] == null) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'MISSING_TIME',
          message: 'Wish record is missing required "time".',
          path: '$path.time',
        ),
      );
    } else {
      final timeStr = wish['time'].toString().trim();
      final timeError = validateRealCalendarTime(timeStr);
      if (timeError != null) {
        issues.add(
          UigfValidationIssue(
            severity: UigfIssueSeverity.fatal,
            code: 'INVALID_TIME',
            message: timeError,
            path: '$path.time',
          ),
        );
      }
    }

    return issues;
  }

  static List<UigfValidationIssue> _validateHk4eUgcRecord(
    Map<String, dynamic> rec,
    String path,
  ) {
    final issues = <UigfValidationIssue>[];

    // id: Required, 1..19 digits
    final idStr = rec['id']?.toString().trim() ?? '';
    if (idStr.isEmpty || !_idRegex.hasMatch(idStr)) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'UGC_INVALID_ID',
          message: 'UGC record "id" must be 1..19 digits (got "$idStr").',
          path: '$path.id',
        ),
      );
    }

    // schedule_id: Non-empty numeric string
    final schedStr = rec['schedule_id']?.toString().trim() ?? '';
    if (schedStr.isEmpty || !_numericRegex.hasMatch(schedStr)) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'UGC_INVALID_SCHEDULE_ID',
          message:
              'UGC record "schedule_id" must be a non-empty numeric string.',
          path: '$path.schedule_id',
        ),
      );
    }

    // item_id: Non-empty numeric string
    final itemIdStr = rec['item_id']?.toString().trim() ?? '';
    if (itemIdStr.isEmpty || !_numericRegex.hasMatch(itemIdStr)) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'UGC_INVALID_ITEM_ID',
          message: 'UGC record "item_id" must be a non-empty numeric string.',
          path: '$path.item_id',
        ),
      );
    }

    // rank_type: Non-empty numeric string
    final rankStr = rec['rank_type']?.toString().trim() ?? '';
    if (rankStr.isEmpty || !_numericRegex.hasMatch(rankStr)) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'UGC_INVALID_RANK_TYPE',
          message: 'UGC record "rank_type" must be a non-empty numeric string.',
          path: '$path.rank_type',
        ),
      );
    }

    // item_type: Non-empty string
    final itemTypeStr = rec['item_type']?.toString().trim() ?? '';
    if (itemTypeStr.isEmpty) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'UGC_MISSING_ITEM_TYPE',
          message: 'UGC record "item_type" cannot be empty.',
          path: '$path.item_type',
        ),
      );
    }

    // item_name: Non-empty string
    final itemNameStr = rec['item_name']?.toString().trim() ?? '';
    if (itemNameStr.isEmpty) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'UGC_MISSING_ITEM_NAME',
          message: 'UGC record "item_name" cannot be empty.',
          path: '$path.item_name',
        ),
      );
    }

    // op_gacha_type: Must be one of 1000, 2000, 20011, 20012, 20021, 20022
    final opGachaStr = rec['op_gacha_type']?.toString().trim() ?? '';
    if (!_validOpGachaTypes.contains(opGachaStr)) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'UGC_INVALID_OP_GACHA_TYPE',
          message:
              'UGC record "op_gacha_type" must be one of: 1000, 2000, 20011, 20012, 20021, 20022 (got "$opGachaStr").',
          path: '$path.op_gacha_type',
        ),
      );
    }

    // time: Valid calendar date/time
    final timeStr = rec['time']?.toString().trim() ?? '';
    final timeErr = validateRealCalendarTime(timeStr);
    if (timeErr != null) {
      issues.add(
        UigfValidationIssue(
          severity: UigfIssueSeverity.fatal,
          code: 'UGC_INVALID_TIME',
          message: timeErr,
          path: '$path.time',
        ),
      );
    }

    return issues;
  }

  /// Validates that a string is a strictly real calendar date and 24-hour time.
  /// Rejects strings like '2026-02-30 12:00:00' or '2026-13-40 25:99:99'.
  /// Returns null on success or an error description string on failure.
  static String? validateRealCalendarTime(String timeString) {
    final match = _timeFormatRegex.firstMatch(timeString);
    if (match == null) {
      return 'Timestamp "$timeString" does not match required format "YYYY-MM-DD HH:mm:ss".';
    }

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final hour = int.parse(match.group(4)!);
    final minute = int.parse(match.group(5)!);
    final second = int.parse(match.group(6)!);

    if (year < 2020 || year > 2100) {
      return 'Year $year is outside expected range 2020..2100.';
    }
    if (month < 1 || month > 12) {
      return 'Month $month is invalid (must be 1..12).';
    }
    if (hour < 0 || hour > 23) {
      return 'Hour $hour is invalid (must be 0..23).';
    }
    if (minute < 0 || minute > 59) {
      return 'Minute $minute is invalid (must be 0..59).';
    }
    if (second < 0 || second > 59) {
      return 'Second $second is invalid (must be 0..59).';
    }

    final maxDays = daysInMonth(year, month);
    if (day < 1 || day > maxDays) {
      return 'Day $day is invalid for month $month in year $year (max is $maxDays).';
    }

    return null;
  }

  static int daysInMonth(int year, int month) {
    switch (month) {
      case 1:
      case 3:
      case 5:
      case 7:
      case 8:
      case 10:
      case 12:
        return 31;
      case 4:
      case 6:
      case 9:
      case 11:
        return 30;
      case 2:
        final isLeapYear =
            (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
        return isLeapYear ? 29 : 28;
      default:
        return 0;
    }
  }
}
