// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountsTableTable extends AccountsTable
    with TableInfo<$AccountsTableTable, AccountEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('genshin'),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverMeta = const VerificationMeta('server');
  @override
  late final GeneratedColumn<String> server = GeneratedColumn<String>(
    'server',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('america'),
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customLabelMeta = const VerificationMeta(
    'customLabel',
  );
  @override
  late final GeneratedColumn<String> customLabel = GeneratedColumn<String>(
    'custom_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Traveler'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gameId,
    uid,
    server,
    nickname,
    customLabel,
    createdAt,
    lastUsedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('server')) {
      context.handle(
        _serverMeta,
        server.isAcceptableOrUnknown(data['server']!, _serverMeta),
      );
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    }
    if (data.containsKey('custom_label')) {
      context.handle(
        _customLabelMeta,
        customLabel.isAcceptableOrUnknown(
          data['custom_label']!,
          _customLabelMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {gameId, uid},
  ];
  @override
  AccountEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      server: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      ),
      customLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_label'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      )!,
    );
  }

  @override
  $AccountsTableTable createAlias(String alias) {
    return $AccountsTableTable(attachedDatabase, alias);
  }
}

class AccountEntry extends DataClass implements Insertable<AccountEntry> {
  /// Stable internal identifier (primary key)
  final String id;

  /// Stable game namespace. New games add adapters, never account columns.
  final String gameId;

  /// Official HoYoverse UID discovered from an authenticated Wish History.
  /// A UID is unique only inside a game namespace.
  final String uid;

  /// Server region code (e.g. 'america', 'europe', 'asia', 'tw_hk_mo')
  final String server;

  /// In-game Traveler nickname if provided
  final String? nickname;

  /// User-defined label / profile alias
  final String customLabel;

  /// Account profile creation timestamp
  final DateTime createdAt;

  /// Timestamp of when the account was last actively selected
  final DateTime lastUsedAt;
  const AccountEntry({
    required this.id,
    required this.gameId,
    required this.uid,
    required this.server,
    this.nickname,
    required this.customLabel,
    required this.createdAt,
    required this.lastUsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['game_id'] = Variable<String>(gameId);
    map['uid'] = Variable<String>(uid);
    map['server'] = Variable<String>(server);
    if (!nullToAbsent || nickname != null) {
      map['nickname'] = Variable<String>(nickname);
    }
    map['custom_label'] = Variable<String>(customLabel);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    return map;
  }

  AccountsTableCompanion toCompanion(bool nullToAbsent) {
    return AccountsTableCompanion(
      id: Value(id),
      gameId: Value(gameId),
      uid: Value(uid),
      server: Value(server),
      nickname: nickname == null && nullToAbsent
          ? const Value.absent()
          : Value(nickname),
      customLabel: Value(customLabel),
      createdAt: Value(createdAt),
      lastUsedAt: Value(lastUsedAt),
    );
  }

  factory AccountEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountEntry(
      id: serializer.fromJson<String>(json['id']),
      gameId: serializer.fromJson<String>(json['gameId']),
      uid: serializer.fromJson<String>(json['uid']),
      server: serializer.fromJson<String>(json['server']),
      nickname: serializer.fromJson<String?>(json['nickname']),
      customLabel: serializer.fromJson<String>(json['customLabel']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastUsedAt: serializer.fromJson<DateTime>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'gameId': serializer.toJson<String>(gameId),
      'uid': serializer.toJson<String>(uid),
      'server': serializer.toJson<String>(server),
      'nickname': serializer.toJson<String?>(nickname),
      'customLabel': serializer.toJson<String>(customLabel),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastUsedAt': serializer.toJson<DateTime>(lastUsedAt),
    };
  }

  AccountEntry copyWith({
    String? id,
    String? gameId,
    String? uid,
    String? server,
    Value<String?> nickname = const Value.absent(),
    String? customLabel,
    DateTime? createdAt,
    DateTime? lastUsedAt,
  }) => AccountEntry(
    id: id ?? this.id,
    gameId: gameId ?? this.gameId,
    uid: uid ?? this.uid,
    server: server ?? this.server,
    nickname: nickname.present ? nickname.value : this.nickname,
    customLabel: customLabel ?? this.customLabel,
    createdAt: createdAt ?? this.createdAt,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
  );
  AccountEntry copyWithCompanion(AccountsTableCompanion data) {
    return AccountEntry(
      id: data.id.present ? data.id.value : this.id,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      uid: data.uid.present ? data.uid.value : this.uid,
      server: data.server.present ? data.server.value : this.server,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      customLabel: data.customLabel.present
          ? data.customLabel.value
          : this.customLabel,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountEntry(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('uid: $uid, ')
          ..write('server: $server, ')
          ..write('nickname: $nickname, ')
          ..write('customLabel: $customLabel, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    gameId,
    uid,
    server,
    nickname,
    customLabel,
    createdAt,
    lastUsedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountEntry &&
          other.id == this.id &&
          other.gameId == this.gameId &&
          other.uid == this.uid &&
          other.server == this.server &&
          other.nickname == this.nickname &&
          other.customLabel == this.customLabel &&
          other.createdAt == this.createdAt &&
          other.lastUsedAt == this.lastUsedAt);
}

class AccountsTableCompanion extends UpdateCompanion<AccountEntry> {
  final Value<String> id;
  final Value<String> gameId;
  final Value<String> uid;
  final Value<String> server;
  final Value<String?> nickname;
  final Value<String> customLabel;
  final Value<DateTime> createdAt;
  final Value<DateTime> lastUsedAt;
  final Value<int> rowid;
  const AccountsTableCompanion({
    this.id = const Value.absent(),
    this.gameId = const Value.absent(),
    this.uid = const Value.absent(),
    this.server = const Value.absent(),
    this.nickname = const Value.absent(),
    this.customLabel = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsTableCompanion.insert({
    required String id,
    this.gameId = const Value.absent(),
    required String uid,
    this.server = const Value.absent(),
    this.nickname = const Value.absent(),
    this.customLabel = const Value.absent(),
    required DateTime createdAt,
    required DateTime lastUsedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       uid = Value(uid),
       createdAt = Value(createdAt),
       lastUsedAt = Value(lastUsedAt);
  static Insertable<AccountEntry> custom({
    Expression<String>? id,
    Expression<String>? gameId,
    Expression<String>? uid,
    Expression<String>? server,
    Expression<String>? nickname,
    Expression<String>? customLabel,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastUsedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameId != null) 'game_id': gameId,
      if (uid != null) 'uid': uid,
      if (server != null) 'server': server,
      if (nickname != null) 'nickname': nickname,
      if (customLabel != null) 'custom_label': customLabel,
      if (createdAt != null) 'created_at': createdAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? gameId,
    Value<String>? uid,
    Value<String>? server,
    Value<String?>? nickname,
    Value<String>? customLabel,
    Value<DateTime>? createdAt,
    Value<DateTime>? lastUsedAt,
    Value<int>? rowid,
  }) {
    return AccountsTableCompanion(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      uid: uid ?? this.uid,
      server: server ?? this.server,
      nickname: nickname ?? this.nickname,
      customLabel: customLabel ?? this.customLabel,
      createdAt: createdAt ?? this.createdAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (server.present) {
      map['server'] = Variable<String>(server.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (customLabel.present) {
      map['custom_label'] = Variable<String>(customLabel.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsTableCompanion(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('uid: $uid, ')
          ..write('server: $server, ')
          ..write('nickname: $nickname, ')
          ..write('customLabel: $customLabel, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WishesTableTable extends WishesTable
    with TableInfo<$WishesTableTable, WishEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WishesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('genshin'),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _externalWishIdMeta = const VerificationMeta(
    'externalWishId',
  );
  @override
  late final GeneratedColumn<String> externalWishId = GeneratedColumn<String>(
    'external_wish_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<DateTime> time = GeneratedColumn<DateTime>(
    'time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemNameMeta = const VerificationMeta(
    'itemName',
  );
  @override
  late final GeneratedColumn<String> itemName = GeneratedColumn<String>(
    'item_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemTypeMeta = const VerificationMeta(
    'itemType',
  );
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
    'item_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rarityMeta = const VerificationMeta('rarity');
  @override
  late final GeneratedColumn<int> rarity = GeneratedColumn<int>(
    'rarity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gachaTypeMeta = const VerificationMeta(
    'gachaType',
  );
  @override
  late final GeneratedColumn<String> gachaType = GeneratedColumn<String>(
    'gacha_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bannerTypeMeta = const VerificationMeta(
    'bannerType',
  );
  @override
  late final GeneratedColumn<String> bannerType = GeneratedColumn<String>(
    'banner_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bannerIdMeta = const VerificationMeta(
    'bannerId',
  );
  @override
  late final GeneratedColumn<String> bannerId = GeneratedColumn<String>(
    'banner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bannerNameMeta = const VerificationMeta(
    'bannerName',
  );
  @override
  late final GeneratedColumn<String> bannerName = GeneratedColumn<String>(
    'banner_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importSessionIdMeta = const VerificationMeta(
    'importSessionId',
  );
  @override
  late final GeneratedColumn<String> importSessionId = GeneratedColumn<String>(
    'import_session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NULL REFERENCES import_sessions(id) ON DELETE SET NULL',
  );
  static const VerificationMeta _pityMeta = const VerificationMeta('pity');
  @override
  late final GeneratedColumn<int> pity = GeneratedColumn<int>(
    'pity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _radianceResolutionMeta =
      const VerificationMeta('radianceResolution');
  @override
  late final GeneratedColumn<String> radianceResolution =
      GeneratedColumn<String>(
        'radiance_resolution',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('not_applicable'),
      );
  static const VerificationMeta _previousFiveStarNameMeta =
      const VerificationMeta('previousFiveStarName');
  @override
  late final GeneratedColumn<String> previousFiveStarName =
      GeneratedColumn<String>(
        'previous_five_star_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wishesSincePreviousFiveStarMeta =
      const VerificationMeta('wishesSincePreviousFiveStar');
  @override
  late final GeneratedColumn<int> wishesSincePreviousFiveStar =
      GeneratedColumn<int>(
        'wishes_since_previous_five_star',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _rawLangMeta = const VerificationMeta(
    'rawLang',
  );
  @override
  late final GeneratedColumn<String> rawLang = GeneratedColumn<String>(
    'raw_lang',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gameId,
    accountId,
    externalWishId,
    time,
    itemName,
    itemId,
    itemType,
    rarity,
    gachaType,
    bannerType,
    bannerId,
    bannerName,
    source,
    importSessionId,
    pity,
    result,
    radianceResolution,
    previousFiveStarName,
    wishesSincePreviousFiveStar,
    rawLang,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wishes';
  @override
  VerificationContext validateIntegrity(
    Insertable<WishEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('external_wish_id')) {
      context.handle(
        _externalWishIdMeta,
        externalWishId.isAcceptableOrUnknown(
          data['external_wish_id']!,
          _externalWishIdMeta,
        ),
      );
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    } else if (isInserting) {
      context.missing(_timeMeta);
    }
    if (data.containsKey('item_name')) {
      context.handle(
        _itemNameMeta,
        itemName.isAcceptableOrUnknown(data['item_name']!, _itemNameMeta),
      );
    } else if (isInserting) {
      context.missing(_itemNameMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    }
    if (data.containsKey('item_type')) {
      context.handle(
        _itemTypeMeta,
        itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_itemTypeMeta);
    }
    if (data.containsKey('rarity')) {
      context.handle(
        _rarityMeta,
        rarity.isAcceptableOrUnknown(data['rarity']!, _rarityMeta),
      );
    } else if (isInserting) {
      context.missing(_rarityMeta);
    }
    if (data.containsKey('gacha_type')) {
      context.handle(
        _gachaTypeMeta,
        gachaType.isAcceptableOrUnknown(data['gacha_type']!, _gachaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_gachaTypeMeta);
    }
    if (data.containsKey('banner_type')) {
      context.handle(
        _bannerTypeMeta,
        bannerType.isAcceptableOrUnknown(data['banner_type']!, _bannerTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_bannerTypeMeta);
    }
    if (data.containsKey('banner_id')) {
      context.handle(
        _bannerIdMeta,
        bannerId.isAcceptableOrUnknown(data['banner_id']!, _bannerIdMeta),
      );
    }
    if (data.containsKey('banner_name')) {
      context.handle(
        _bannerNameMeta,
        bannerName.isAcceptableOrUnknown(data['banner_name']!, _bannerNameMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('import_session_id')) {
      context.handle(
        _importSessionIdMeta,
        importSessionId.isAcceptableOrUnknown(
          data['import_session_id']!,
          _importSessionIdMeta,
        ),
      );
    }
    if (data.containsKey('pity')) {
      context.handle(
        _pityMeta,
        pity.isAcceptableOrUnknown(data['pity']!, _pityMeta),
      );
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    }
    if (data.containsKey('radiance_resolution')) {
      context.handle(
        _radianceResolutionMeta,
        radianceResolution.isAcceptableOrUnknown(
          data['radiance_resolution']!,
          _radianceResolutionMeta,
        ),
      );
    }
    if (data.containsKey('previous_five_star_name')) {
      context.handle(
        _previousFiveStarNameMeta,
        previousFiveStarName.isAcceptableOrUnknown(
          data['previous_five_star_name']!,
          _previousFiveStarNameMeta,
        ),
      );
    }
    if (data.containsKey('wishes_since_previous_five_star')) {
      context.handle(
        _wishesSincePreviousFiveStarMeta,
        wishesSincePreviousFiveStar.isAcceptableOrUnknown(
          data['wishes_since_previous_five_star']!,
          _wishesSincePreviousFiveStarMeta,
        ),
      );
    }
    if (data.containsKey('raw_lang')) {
      context.handle(
        _rawLangMeta,
        rawLang.isAcceptableOrUnknown(data['raw_lang']!, _rawLangMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {accountId, externalWishId},
  ];
  @override
  WishEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WishEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      externalWishId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_wish_id'],
      ),
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}time'],
      )!,
      itemName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_name'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      ),
      itemType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_type'],
      )!,
      rarity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rarity'],
      )!,
      gachaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gacha_type'],
      )!,
      bannerType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_type'],
      )!,
      bannerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_id'],
      ),
      bannerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_name'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      importSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}import_session_id'],
      ),
      pity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pity'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      radianceResolution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}radiance_resolution'],
      )!,
      previousFiveStarName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_five_star_name'],
      ),
      wishesSincePreviousFiveStar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wishes_since_previous_five_star'],
      ),
      rawLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_lang'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WishesTableTable createAlias(String alias) {
    return $WishesTableTable(attachedDatabase, alias);
  }
}

class WishEntry extends DataClass implements Insertable<WishEntry> {
  /// Internal unique ID for the wish record
  final String id;

  /// Explicit game namespace. Duplicated from the owning account deliberately
  /// so exports and integrity checks never infer a pull's protocol.
  final String gameId;

  /// Reference to owning account with cascade delete
  final String accountId;

  /// Official HoYoverse unique wish ID (when available from game logs or UIGF)
  final String? externalWishId;

  /// Timestamp of the pull
  final DateTime time;

  /// In-game item name (e.g. 'Mona', 'Favonius Sword')
  final String itemName;

  /// Official item ID if provided in import
  final String? itemId;

  /// 'character' or 'weapon'
  final String itemType;

  /// Star rarity (3, 4, 5)
  final int rarity;

  /// Official gachaType code ('301', '400', '302', '200', '100')
  final String gachaType;

  /// Standardized banner category ('character_event', 'weapon_event', 'standard', 'beginner')
  final String bannerType;
  final String? bannerId;
  final String? bannerName;

  /// Source of the record ('automatic', 'uigf', 'paimon_backup', 'manual', 'app_backup')
  final String source;

  /// Optional link to import session
  final String? importSessionId;

  /// Evaluated pull pity at the moment this wish occurred
  final int pity;

  /// Result outcome: 'featured', 'off_banner', 'guaranteed', 'unknown', 'not_applicable'
  final String result;

  /// User-verifiable Capturing Radiance classification. Derived candidates
  /// use 'possible'; explicit answers persist as 'confirmed'/'not_triggered'.
  final String radianceResolution;

  /// For 5★ pulls: name of the previously obtained 5★
  final String? previousFiveStarName;

  /// Wishes elapsed since previous 5★
  final int? wishesSincePreviousFiveStar;

  /// Original source language code captured during import (e.g. 'es', 'en', 'es-es')
  final String? rawLang;

  /// Database record creation timestamp
  final DateTime createdAt;
  const WishEntry({
    required this.id,
    required this.gameId,
    required this.accountId,
    this.externalWishId,
    required this.time,
    required this.itemName,
    this.itemId,
    required this.itemType,
    required this.rarity,
    required this.gachaType,
    required this.bannerType,
    this.bannerId,
    this.bannerName,
    required this.source,
    this.importSessionId,
    required this.pity,
    required this.result,
    required this.radianceResolution,
    this.previousFiveStarName,
    this.wishesSincePreviousFiveStar,
    this.rawLang,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['game_id'] = Variable<String>(gameId);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || externalWishId != null) {
      map['external_wish_id'] = Variable<String>(externalWishId);
    }
    map['time'] = Variable<DateTime>(time);
    map['item_name'] = Variable<String>(itemName);
    if (!nullToAbsent || itemId != null) {
      map['item_id'] = Variable<String>(itemId);
    }
    map['item_type'] = Variable<String>(itemType);
    map['rarity'] = Variable<int>(rarity);
    map['gacha_type'] = Variable<String>(gachaType);
    map['banner_type'] = Variable<String>(bannerType);
    if (!nullToAbsent || bannerId != null) {
      map['banner_id'] = Variable<String>(bannerId);
    }
    if (!nullToAbsent || bannerName != null) {
      map['banner_name'] = Variable<String>(bannerName);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || importSessionId != null) {
      map['import_session_id'] = Variable<String>(importSessionId);
    }
    map['pity'] = Variable<int>(pity);
    map['result'] = Variable<String>(result);
    map['radiance_resolution'] = Variable<String>(radianceResolution);
    if (!nullToAbsent || previousFiveStarName != null) {
      map['previous_five_star_name'] = Variable<String>(previousFiveStarName);
    }
    if (!nullToAbsent || wishesSincePreviousFiveStar != null) {
      map['wishes_since_previous_five_star'] = Variable<int>(
        wishesSincePreviousFiveStar,
      );
    }
    if (!nullToAbsent || rawLang != null) {
      map['raw_lang'] = Variable<String>(rawLang);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WishesTableCompanion toCompanion(bool nullToAbsent) {
    return WishesTableCompanion(
      id: Value(id),
      gameId: Value(gameId),
      accountId: Value(accountId),
      externalWishId: externalWishId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalWishId),
      time: Value(time),
      itemName: Value(itemName),
      itemId: itemId == null && nullToAbsent
          ? const Value.absent()
          : Value(itemId),
      itemType: Value(itemType),
      rarity: Value(rarity),
      gachaType: Value(gachaType),
      bannerType: Value(bannerType),
      bannerId: bannerId == null && nullToAbsent
          ? const Value.absent()
          : Value(bannerId),
      bannerName: bannerName == null && nullToAbsent
          ? const Value.absent()
          : Value(bannerName),
      source: Value(source),
      importSessionId: importSessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(importSessionId),
      pity: Value(pity),
      result: Value(result),
      radianceResolution: Value(radianceResolution),
      previousFiveStarName: previousFiveStarName == null && nullToAbsent
          ? const Value.absent()
          : Value(previousFiveStarName),
      wishesSincePreviousFiveStar:
          wishesSincePreviousFiveStar == null && nullToAbsent
          ? const Value.absent()
          : Value(wishesSincePreviousFiveStar),
      rawLang: rawLang == null && nullToAbsent
          ? const Value.absent()
          : Value(rawLang),
      createdAt: Value(createdAt),
    );
  }

  factory WishEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WishEntry(
      id: serializer.fromJson<String>(json['id']),
      gameId: serializer.fromJson<String>(json['gameId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      externalWishId: serializer.fromJson<String?>(json['externalWishId']),
      time: serializer.fromJson<DateTime>(json['time']),
      itemName: serializer.fromJson<String>(json['itemName']),
      itemId: serializer.fromJson<String?>(json['itemId']),
      itemType: serializer.fromJson<String>(json['itemType']),
      rarity: serializer.fromJson<int>(json['rarity']),
      gachaType: serializer.fromJson<String>(json['gachaType']),
      bannerType: serializer.fromJson<String>(json['bannerType']),
      bannerId: serializer.fromJson<String?>(json['bannerId']),
      bannerName: serializer.fromJson<String?>(json['bannerName']),
      source: serializer.fromJson<String>(json['source']),
      importSessionId: serializer.fromJson<String?>(json['importSessionId']),
      pity: serializer.fromJson<int>(json['pity']),
      result: serializer.fromJson<String>(json['result']),
      radianceResolution: serializer.fromJson<String>(
        json['radianceResolution'],
      ),
      previousFiveStarName: serializer.fromJson<String?>(
        json['previousFiveStarName'],
      ),
      wishesSincePreviousFiveStar: serializer.fromJson<int?>(
        json['wishesSincePreviousFiveStar'],
      ),
      rawLang: serializer.fromJson<String?>(json['rawLang']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'gameId': serializer.toJson<String>(gameId),
      'accountId': serializer.toJson<String>(accountId),
      'externalWishId': serializer.toJson<String?>(externalWishId),
      'time': serializer.toJson<DateTime>(time),
      'itemName': serializer.toJson<String>(itemName),
      'itemId': serializer.toJson<String?>(itemId),
      'itemType': serializer.toJson<String>(itemType),
      'rarity': serializer.toJson<int>(rarity),
      'gachaType': serializer.toJson<String>(gachaType),
      'bannerType': serializer.toJson<String>(bannerType),
      'bannerId': serializer.toJson<String?>(bannerId),
      'bannerName': serializer.toJson<String?>(bannerName),
      'source': serializer.toJson<String>(source),
      'importSessionId': serializer.toJson<String?>(importSessionId),
      'pity': serializer.toJson<int>(pity),
      'result': serializer.toJson<String>(result),
      'radianceResolution': serializer.toJson<String>(radianceResolution),
      'previousFiveStarName': serializer.toJson<String?>(previousFiveStarName),
      'wishesSincePreviousFiveStar': serializer.toJson<int?>(
        wishesSincePreviousFiveStar,
      ),
      'rawLang': serializer.toJson<String?>(rawLang),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WishEntry copyWith({
    String? id,
    String? gameId,
    String? accountId,
    Value<String?> externalWishId = const Value.absent(),
    DateTime? time,
    String? itemName,
    Value<String?> itemId = const Value.absent(),
    String? itemType,
    int? rarity,
    String? gachaType,
    String? bannerType,
    Value<String?> bannerId = const Value.absent(),
    Value<String?> bannerName = const Value.absent(),
    String? source,
    Value<String?> importSessionId = const Value.absent(),
    int? pity,
    String? result,
    String? radianceResolution,
    Value<String?> previousFiveStarName = const Value.absent(),
    Value<int?> wishesSincePreviousFiveStar = const Value.absent(),
    Value<String?> rawLang = const Value.absent(),
    DateTime? createdAt,
  }) => WishEntry(
    id: id ?? this.id,
    gameId: gameId ?? this.gameId,
    accountId: accountId ?? this.accountId,
    externalWishId: externalWishId.present
        ? externalWishId.value
        : this.externalWishId,
    time: time ?? this.time,
    itemName: itemName ?? this.itemName,
    itemId: itemId.present ? itemId.value : this.itemId,
    itemType: itemType ?? this.itemType,
    rarity: rarity ?? this.rarity,
    gachaType: gachaType ?? this.gachaType,
    bannerType: bannerType ?? this.bannerType,
    bannerId: bannerId.present ? bannerId.value : this.bannerId,
    bannerName: bannerName.present ? bannerName.value : this.bannerName,
    source: source ?? this.source,
    importSessionId: importSessionId.present
        ? importSessionId.value
        : this.importSessionId,
    pity: pity ?? this.pity,
    result: result ?? this.result,
    radianceResolution: radianceResolution ?? this.radianceResolution,
    previousFiveStarName: previousFiveStarName.present
        ? previousFiveStarName.value
        : this.previousFiveStarName,
    wishesSincePreviousFiveStar: wishesSincePreviousFiveStar.present
        ? wishesSincePreviousFiveStar.value
        : this.wishesSincePreviousFiveStar,
    rawLang: rawLang.present ? rawLang.value : this.rawLang,
    createdAt: createdAt ?? this.createdAt,
  );
  WishEntry copyWithCompanion(WishesTableCompanion data) {
    return WishEntry(
      id: data.id.present ? data.id.value : this.id,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      externalWishId: data.externalWishId.present
          ? data.externalWishId.value
          : this.externalWishId,
      time: data.time.present ? data.time.value : this.time,
      itemName: data.itemName.present ? data.itemName.value : this.itemName,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      rarity: data.rarity.present ? data.rarity.value : this.rarity,
      gachaType: data.gachaType.present ? data.gachaType.value : this.gachaType,
      bannerType: data.bannerType.present
          ? data.bannerType.value
          : this.bannerType,
      bannerId: data.bannerId.present ? data.bannerId.value : this.bannerId,
      bannerName: data.bannerName.present
          ? data.bannerName.value
          : this.bannerName,
      source: data.source.present ? data.source.value : this.source,
      importSessionId: data.importSessionId.present
          ? data.importSessionId.value
          : this.importSessionId,
      pity: data.pity.present ? data.pity.value : this.pity,
      result: data.result.present ? data.result.value : this.result,
      radianceResolution: data.radianceResolution.present
          ? data.radianceResolution.value
          : this.radianceResolution,
      previousFiveStarName: data.previousFiveStarName.present
          ? data.previousFiveStarName.value
          : this.previousFiveStarName,
      wishesSincePreviousFiveStar: data.wishesSincePreviousFiveStar.present
          ? data.wishesSincePreviousFiveStar.value
          : this.wishesSincePreviousFiveStar,
      rawLang: data.rawLang.present ? data.rawLang.value : this.rawLang,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WishEntry(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('accountId: $accountId, ')
          ..write('externalWishId: $externalWishId, ')
          ..write('time: $time, ')
          ..write('itemName: $itemName, ')
          ..write('itemId: $itemId, ')
          ..write('itemType: $itemType, ')
          ..write('rarity: $rarity, ')
          ..write('gachaType: $gachaType, ')
          ..write('bannerType: $bannerType, ')
          ..write('bannerId: $bannerId, ')
          ..write('bannerName: $bannerName, ')
          ..write('source: $source, ')
          ..write('importSessionId: $importSessionId, ')
          ..write('pity: $pity, ')
          ..write('result: $result, ')
          ..write('radianceResolution: $radianceResolution, ')
          ..write('previousFiveStarName: $previousFiveStarName, ')
          ..write('wishesSincePreviousFiveStar: $wishesSincePreviousFiveStar, ')
          ..write('rawLang: $rawLang, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    gameId,
    accountId,
    externalWishId,
    time,
    itemName,
    itemId,
    itemType,
    rarity,
    gachaType,
    bannerType,
    bannerId,
    bannerName,
    source,
    importSessionId,
    pity,
    result,
    radianceResolution,
    previousFiveStarName,
    wishesSincePreviousFiveStar,
    rawLang,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WishEntry &&
          other.id == this.id &&
          other.gameId == this.gameId &&
          other.accountId == this.accountId &&
          other.externalWishId == this.externalWishId &&
          other.time == this.time &&
          other.itemName == this.itemName &&
          other.itemId == this.itemId &&
          other.itemType == this.itemType &&
          other.rarity == this.rarity &&
          other.gachaType == this.gachaType &&
          other.bannerType == this.bannerType &&
          other.bannerId == this.bannerId &&
          other.bannerName == this.bannerName &&
          other.source == this.source &&
          other.importSessionId == this.importSessionId &&
          other.pity == this.pity &&
          other.result == this.result &&
          other.radianceResolution == this.radianceResolution &&
          other.previousFiveStarName == this.previousFiveStarName &&
          other.wishesSincePreviousFiveStar ==
              this.wishesSincePreviousFiveStar &&
          other.rawLang == this.rawLang &&
          other.createdAt == this.createdAt);
}

class WishesTableCompanion extends UpdateCompanion<WishEntry> {
  final Value<String> id;
  final Value<String> gameId;
  final Value<String> accountId;
  final Value<String?> externalWishId;
  final Value<DateTime> time;
  final Value<String> itemName;
  final Value<String?> itemId;
  final Value<String> itemType;
  final Value<int> rarity;
  final Value<String> gachaType;
  final Value<String> bannerType;
  final Value<String?> bannerId;
  final Value<String?> bannerName;
  final Value<String> source;
  final Value<String?> importSessionId;
  final Value<int> pity;
  final Value<String> result;
  final Value<String> radianceResolution;
  final Value<String?> previousFiveStarName;
  final Value<int?> wishesSincePreviousFiveStar;
  final Value<String?> rawLang;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const WishesTableCompanion({
    this.id = const Value.absent(),
    this.gameId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.externalWishId = const Value.absent(),
    this.time = const Value.absent(),
    this.itemName = const Value.absent(),
    this.itemId = const Value.absent(),
    this.itemType = const Value.absent(),
    this.rarity = const Value.absent(),
    this.gachaType = const Value.absent(),
    this.bannerType = const Value.absent(),
    this.bannerId = const Value.absent(),
    this.bannerName = const Value.absent(),
    this.source = const Value.absent(),
    this.importSessionId = const Value.absent(),
    this.pity = const Value.absent(),
    this.result = const Value.absent(),
    this.radianceResolution = const Value.absent(),
    this.previousFiveStarName = const Value.absent(),
    this.wishesSincePreviousFiveStar = const Value.absent(),
    this.rawLang = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WishesTableCompanion.insert({
    required String id,
    this.gameId = const Value.absent(),
    required String accountId,
    this.externalWishId = const Value.absent(),
    required DateTime time,
    required String itemName,
    this.itemId = const Value.absent(),
    required String itemType,
    required int rarity,
    required String gachaType,
    required String bannerType,
    this.bannerId = const Value.absent(),
    this.bannerName = const Value.absent(),
    required String source,
    this.importSessionId = const Value.absent(),
    this.pity = const Value.absent(),
    this.result = const Value.absent(),
    this.radianceResolution = const Value.absent(),
    this.previousFiveStarName = const Value.absent(),
    this.wishesSincePreviousFiveStar = const Value.absent(),
    this.rawLang = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       time = Value(time),
       itemName = Value(itemName),
       itemType = Value(itemType),
       rarity = Value(rarity),
       gachaType = Value(gachaType),
       bannerType = Value(bannerType),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<WishEntry> custom({
    Expression<String>? id,
    Expression<String>? gameId,
    Expression<String>? accountId,
    Expression<String>? externalWishId,
    Expression<DateTime>? time,
    Expression<String>? itemName,
    Expression<String>? itemId,
    Expression<String>? itemType,
    Expression<int>? rarity,
    Expression<String>? gachaType,
    Expression<String>? bannerType,
    Expression<String>? bannerId,
    Expression<String>? bannerName,
    Expression<String>? source,
    Expression<String>? importSessionId,
    Expression<int>? pity,
    Expression<String>? result,
    Expression<String>? radianceResolution,
    Expression<String>? previousFiveStarName,
    Expression<int>? wishesSincePreviousFiveStar,
    Expression<String>? rawLang,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameId != null) 'game_id': gameId,
      if (accountId != null) 'account_id': accountId,
      if (externalWishId != null) 'external_wish_id': externalWishId,
      if (time != null) 'time': time,
      if (itemName != null) 'item_name': itemName,
      if (itemId != null) 'item_id': itemId,
      if (itemType != null) 'item_type': itemType,
      if (rarity != null) 'rarity': rarity,
      if (gachaType != null) 'gacha_type': gachaType,
      if (bannerType != null) 'banner_type': bannerType,
      if (bannerId != null) 'banner_id': bannerId,
      if (bannerName != null) 'banner_name': bannerName,
      if (source != null) 'source': source,
      if (importSessionId != null) 'import_session_id': importSessionId,
      if (pity != null) 'pity': pity,
      if (result != null) 'result': result,
      if (radianceResolution != null) 'radiance_resolution': radianceResolution,
      if (previousFiveStarName != null)
        'previous_five_star_name': previousFiveStarName,
      if (wishesSincePreviousFiveStar != null)
        'wishes_since_previous_five_star': wishesSincePreviousFiveStar,
      if (rawLang != null) 'raw_lang': rawLang,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WishesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? gameId,
    Value<String>? accountId,
    Value<String?>? externalWishId,
    Value<DateTime>? time,
    Value<String>? itemName,
    Value<String?>? itemId,
    Value<String>? itemType,
    Value<int>? rarity,
    Value<String>? gachaType,
    Value<String>? bannerType,
    Value<String?>? bannerId,
    Value<String?>? bannerName,
    Value<String>? source,
    Value<String?>? importSessionId,
    Value<int>? pity,
    Value<String>? result,
    Value<String>? radianceResolution,
    Value<String?>? previousFiveStarName,
    Value<int?>? wishesSincePreviousFiveStar,
    Value<String?>? rawLang,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return WishesTableCompanion(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      accountId: accountId ?? this.accountId,
      externalWishId: externalWishId ?? this.externalWishId,
      time: time ?? this.time,
      itemName: itemName ?? this.itemName,
      itemId: itemId ?? this.itemId,
      itemType: itemType ?? this.itemType,
      rarity: rarity ?? this.rarity,
      gachaType: gachaType ?? this.gachaType,
      bannerType: bannerType ?? this.bannerType,
      bannerId: bannerId ?? this.bannerId,
      bannerName: bannerName ?? this.bannerName,
      source: source ?? this.source,
      importSessionId: importSessionId ?? this.importSessionId,
      pity: pity ?? this.pity,
      result: result ?? this.result,
      radianceResolution: radianceResolution ?? this.radianceResolution,
      previousFiveStarName: previousFiveStarName ?? this.previousFiveStarName,
      wishesSincePreviousFiveStar:
          wishesSincePreviousFiveStar ?? this.wishesSincePreviousFiveStar,
      rawLang: rawLang ?? this.rawLang,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (externalWishId.present) {
      map['external_wish_id'] = Variable<String>(externalWishId.value);
    }
    if (time.present) {
      map['time'] = Variable<DateTime>(time.value);
    }
    if (itemName.present) {
      map['item_name'] = Variable<String>(itemName.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (rarity.present) {
      map['rarity'] = Variable<int>(rarity.value);
    }
    if (gachaType.present) {
      map['gacha_type'] = Variable<String>(gachaType.value);
    }
    if (bannerType.present) {
      map['banner_type'] = Variable<String>(bannerType.value);
    }
    if (bannerId.present) {
      map['banner_id'] = Variable<String>(bannerId.value);
    }
    if (bannerName.present) {
      map['banner_name'] = Variable<String>(bannerName.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (importSessionId.present) {
      map['import_session_id'] = Variable<String>(importSessionId.value);
    }
    if (pity.present) {
      map['pity'] = Variable<int>(pity.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (radianceResolution.present) {
      map['radiance_resolution'] = Variable<String>(radianceResolution.value);
    }
    if (previousFiveStarName.present) {
      map['previous_five_star_name'] = Variable<String>(
        previousFiveStarName.value,
      );
    }
    if (wishesSincePreviousFiveStar.present) {
      map['wishes_since_previous_five_star'] = Variable<int>(
        wishesSincePreviousFiveStar.value,
      );
    }
    if (rawLang.present) {
      map['raw_lang'] = Variable<String>(rawLang.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WishesTableCompanion(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('accountId: $accountId, ')
          ..write('externalWishId: $externalWishId, ')
          ..write('time: $time, ')
          ..write('itemName: $itemName, ')
          ..write('itemId: $itemId, ')
          ..write('itemType: $itemType, ')
          ..write('rarity: $rarity, ')
          ..write('gachaType: $gachaType, ')
          ..write('bannerType: $bannerType, ')
          ..write('bannerId: $bannerId, ')
          ..write('bannerName: $bannerName, ')
          ..write('source: $source, ')
          ..write('importSessionId: $importSessionId, ')
          ..write('pity: $pity, ')
          ..write('result: $result, ')
          ..write('radianceResolution: $radianceResolution, ')
          ..write('previousFiveStarName: $previousFiveStarName, ')
          ..write('wishesSincePreviousFiveStar: $wishesSincePreviousFiveStar, ')
          ..write('rawLang: $rawLang, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResourcesTableTable extends ResourcesTable
    with TableInfo<$ResourcesTableTable, ResourceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResourcesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _primogemsMeta = const VerificationMeta(
    'primogems',
  );
  @override
  late final GeneratedColumn<int> primogems = GeneratedColumn<int>(
    'primogems',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _intertwinedFatesMeta = const VerificationMeta(
    'intertwinedFates',
  );
  @override
  late final GeneratedColumn<int> intertwinedFates = GeneratedColumn<int>(
    'intertwined_fates',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _acquaintFatesMeta = const VerificationMeta(
    'acquaintFates',
  );
  @override
  late final GeneratedColumn<int> acquaintFates = GeneratedColumn<int>(
    'acquaint_fates',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _starglitterMeta = const VerificationMeta(
    'starglitter',
  );
  @override
  late final GeneratedColumn<int> starglitter = GeneratedColumn<int>(
    'starglitter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _genesisCrystalsMeta = const VerificationMeta(
    'genesisCrystals',
  );
  @override
  late final GeneratedColumn<int> genesisCrystals = GeneratedColumn<int>(
    'genesis_crystals',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    primogems,
    intertwinedFates,
    acquaintFates,
    starglitter,
    genesisCrystals,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resources';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResourceEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('primogems')) {
      context.handle(
        _primogemsMeta,
        primogems.isAcceptableOrUnknown(data['primogems']!, _primogemsMeta),
      );
    }
    if (data.containsKey('intertwined_fates')) {
      context.handle(
        _intertwinedFatesMeta,
        intertwinedFates.isAcceptableOrUnknown(
          data['intertwined_fates']!,
          _intertwinedFatesMeta,
        ),
      );
    }
    if (data.containsKey('acquaint_fates')) {
      context.handle(
        _acquaintFatesMeta,
        acquaintFates.isAcceptableOrUnknown(
          data['acquaint_fates']!,
          _acquaintFatesMeta,
        ),
      );
    }
    if (data.containsKey('starglitter')) {
      context.handle(
        _starglitterMeta,
        starglitter.isAcceptableOrUnknown(
          data['starglitter']!,
          _starglitterMeta,
        ),
      );
    }
    if (data.containsKey('genesis_crystals')) {
      context.handle(
        _genesisCrystalsMeta,
        genesisCrystals.isAcceptableOrUnknown(
          data['genesis_crystals']!,
          _genesisCrystalsMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId};
  @override
  ResourceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResourceEntry(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      primogems: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}primogems'],
      )!,
      intertwinedFates: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intertwined_fates'],
      )!,
      acquaintFates: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}acquaint_fates'],
      )!,
      starglitter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}starglitter'],
      )!,
      genesisCrystals: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}genesis_crystals'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ResourcesTableTable createAlias(String alias) {
    return $ResourcesTableTable(attachedDatabase, alias);
  }
}

class ResourceEntry extends DataClass implements Insertable<ResourceEntry> {
  /// Primary key referencing the owning account
  final String accountId;
  final int primogems;
  final int intertwinedFates;
  final int acquaintFates;
  final int starglitter;
  final int genesisCrystals;
  final DateTime updatedAt;
  const ResourceEntry({
    required this.accountId,
    required this.primogems,
    required this.intertwinedFates,
    required this.acquaintFates,
    required this.starglitter,
    required this.genesisCrystals,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['primogems'] = Variable<int>(primogems);
    map['intertwined_fates'] = Variable<int>(intertwinedFates);
    map['acquaint_fates'] = Variable<int>(acquaintFates);
    map['starglitter'] = Variable<int>(starglitter);
    map['genesis_crystals'] = Variable<int>(genesisCrystals);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ResourcesTableCompanion toCompanion(bool nullToAbsent) {
    return ResourcesTableCompanion(
      accountId: Value(accountId),
      primogems: Value(primogems),
      intertwinedFates: Value(intertwinedFates),
      acquaintFates: Value(acquaintFates),
      starglitter: Value(starglitter),
      genesisCrystals: Value(genesisCrystals),
      updatedAt: Value(updatedAt),
    );
  }

  factory ResourceEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResourceEntry(
      accountId: serializer.fromJson<String>(json['accountId']),
      primogems: serializer.fromJson<int>(json['primogems']),
      intertwinedFates: serializer.fromJson<int>(json['intertwinedFates']),
      acquaintFates: serializer.fromJson<int>(json['acquaintFates']),
      starglitter: serializer.fromJson<int>(json['starglitter']),
      genesisCrystals: serializer.fromJson<int>(json['genesisCrystals']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'primogems': serializer.toJson<int>(primogems),
      'intertwinedFates': serializer.toJson<int>(intertwinedFates),
      'acquaintFates': serializer.toJson<int>(acquaintFates),
      'starglitter': serializer.toJson<int>(starglitter),
      'genesisCrystals': serializer.toJson<int>(genesisCrystals),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ResourceEntry copyWith({
    String? accountId,
    int? primogems,
    int? intertwinedFates,
    int? acquaintFates,
    int? starglitter,
    int? genesisCrystals,
    DateTime? updatedAt,
  }) => ResourceEntry(
    accountId: accountId ?? this.accountId,
    primogems: primogems ?? this.primogems,
    intertwinedFates: intertwinedFates ?? this.intertwinedFates,
    acquaintFates: acquaintFates ?? this.acquaintFates,
    starglitter: starglitter ?? this.starglitter,
    genesisCrystals: genesisCrystals ?? this.genesisCrystals,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ResourceEntry copyWithCompanion(ResourcesTableCompanion data) {
    return ResourceEntry(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      primogems: data.primogems.present ? data.primogems.value : this.primogems,
      intertwinedFates: data.intertwinedFates.present
          ? data.intertwinedFates.value
          : this.intertwinedFates,
      acquaintFates: data.acquaintFates.present
          ? data.acquaintFates.value
          : this.acquaintFates,
      starglitter: data.starglitter.present
          ? data.starglitter.value
          : this.starglitter,
      genesisCrystals: data.genesisCrystals.present
          ? data.genesisCrystals.value
          : this.genesisCrystals,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResourceEntry(')
          ..write('accountId: $accountId, ')
          ..write('primogems: $primogems, ')
          ..write('intertwinedFates: $intertwinedFates, ')
          ..write('acquaintFates: $acquaintFates, ')
          ..write('starglitter: $starglitter, ')
          ..write('genesisCrystals: $genesisCrystals, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    accountId,
    primogems,
    intertwinedFates,
    acquaintFates,
    starglitter,
    genesisCrystals,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResourceEntry &&
          other.accountId == this.accountId &&
          other.primogems == this.primogems &&
          other.intertwinedFates == this.intertwinedFates &&
          other.acquaintFates == this.acquaintFates &&
          other.starglitter == this.starglitter &&
          other.genesisCrystals == this.genesisCrystals &&
          other.updatedAt == this.updatedAt);
}

class ResourcesTableCompanion extends UpdateCompanion<ResourceEntry> {
  final Value<String> accountId;
  final Value<int> primogems;
  final Value<int> intertwinedFates;
  final Value<int> acquaintFates;
  final Value<int> starglitter;
  final Value<int> genesisCrystals;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ResourcesTableCompanion({
    this.accountId = const Value.absent(),
    this.primogems = const Value.absent(),
    this.intertwinedFates = const Value.absent(),
    this.acquaintFates = const Value.absent(),
    this.starglitter = const Value.absent(),
    this.genesisCrystals = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResourcesTableCompanion.insert({
    required String accountId,
    this.primogems = const Value.absent(),
    this.intertwinedFates = const Value.absent(),
    this.acquaintFates = const Value.absent(),
    this.starglitter = const Value.absent(),
    this.genesisCrystals = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       updatedAt = Value(updatedAt);
  static Insertable<ResourceEntry> custom({
    Expression<String>? accountId,
    Expression<int>? primogems,
    Expression<int>? intertwinedFates,
    Expression<int>? acquaintFates,
    Expression<int>? starglitter,
    Expression<int>? genesisCrystals,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (primogems != null) 'primogems': primogems,
      if (intertwinedFates != null) 'intertwined_fates': intertwinedFates,
      if (acquaintFates != null) 'acquaint_fates': acquaintFates,
      if (starglitter != null) 'starglitter': starglitter,
      if (genesisCrystals != null) 'genesis_crystals': genesisCrystals,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResourcesTableCompanion copyWith({
    Value<String>? accountId,
    Value<int>? primogems,
    Value<int>? intertwinedFates,
    Value<int>? acquaintFates,
    Value<int>? starglitter,
    Value<int>? genesisCrystals,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ResourcesTableCompanion(
      accountId: accountId ?? this.accountId,
      primogems: primogems ?? this.primogems,
      intertwinedFates: intertwinedFates ?? this.intertwinedFates,
      acquaintFates: acquaintFates ?? this.acquaintFates,
      starglitter: starglitter ?? this.starglitter,
      genesisCrystals: genesisCrystals ?? this.genesisCrystals,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (primogems.present) {
      map['primogems'] = Variable<int>(primogems.value);
    }
    if (intertwinedFates.present) {
      map['intertwined_fates'] = Variable<int>(intertwinedFates.value);
    }
    if (acquaintFates.present) {
      map['acquaint_fates'] = Variable<int>(acquaintFates.value);
    }
    if (starglitter.present) {
      map['starglitter'] = Variable<int>(starglitter.value);
    }
    if (genesisCrystals.present) {
      map['genesis_crystals'] = Variable<int>(genesisCrystals.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResourcesTableCompanion(')
          ..write('accountId: $accountId, ')
          ..write('primogems: $primogems, ')
          ..write('intertwinedFates: $intertwinedFates, ')
          ..write('acquaintFates: $acquaintFates, ')
          ..write('starglitter: $starglitter, ')
          ..write('genesisCrystals: $genesisCrystals, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlannerTargetsTableTable extends PlannerTargetsTable
    with TableInfo<$PlannerTargetsTableTable, PlannerTargetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannerTargetsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canonicalItemIdMeta = const VerificationMeta(
    'canonicalItemId',
  );
  @override
  late final GeneratedColumn<String> canonicalItemId = GeneratedColumn<String>(
    'canonical_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bannerInstanceIdMeta = const VerificationMeta(
    'bannerInstanceId',
  );
  @override
  late final GeneratedColumn<String> bannerInstanceId = GeneratedColumn<String>(
    'banner_instance_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemTypeMeta = const VerificationMeta(
    'itemType',
  );
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
    'item_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _desiredStateMeta = const VerificationMeta(
    'desiredState',
  );
  @override
  late final GeneratedColumn<String> desiredState = GeneratedColumn<String>(
    'desired_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estimatedDateMeta = const VerificationMeta(
    'estimatedDate',
  );
  @override
  late final GeneratedColumn<DateTime> estimatedDate =
      GeneratedColumn<DateTime>(
        'estimated_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _currentCopiesMeta = const VerificationMeta(
    'currentCopies',
  );
  @override
  late final GeneratedColumn<int> currentCopies = GeneratedColumn<int>(
    'current_copies',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _desiredCopiesMeta = const VerificationMeta(
    'desiredCopies',
  );
  @override
  late final GeneratedColumn<int> desiredCopies = GeneratedColumn<int>(
    'desired_copies',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _availableFromMeta = const VerificationMeta(
    'availableFrom',
  );
  @override
  late final GeneratedColumn<DateTime> availableFrom =
      GeneratedColumn<DateTime>(
        'available_from',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deadlineMeta = const VerificationMeta(
    'deadline',
  );
  @override
  late final GeneratedColumn<DateTime> deadline = GeneratedColumn<DateTime>(
    'deadline',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateSourceMeta = const VerificationMeta(
    'dateSource',
  );
  @override
  late final GeneratedColumn<String> dateSource = GeneratedColumn<String>(
    'date_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('estimated'),
  );
  static const VerificationMeta _needsReviewMeta = const VerificationMeta(
    'needsReview',
  );
  @override
  late final GeneratedColumn<bool> needsReview = GeneratedColumn<bool>(
    'needs_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    name,
    canonicalItemId,
    bannerInstanceId,
    itemType,
    desiredState,
    priority,
    estimatedDate,
    orderIndex,
    note,
    currentCopies,
    desiredCopies,
    availableFrom,
    deadline,
    dateSource,
    needsReview,
    enabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planner_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlannerTargetEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('canonical_item_id')) {
      context.handle(
        _canonicalItemIdMeta,
        canonicalItemId.isAcceptableOrUnknown(
          data['canonical_item_id']!,
          _canonicalItemIdMeta,
        ),
      );
    }
    if (data.containsKey('banner_instance_id')) {
      context.handle(
        _bannerInstanceIdMeta,
        bannerInstanceId.isAcceptableOrUnknown(
          data['banner_instance_id']!,
          _bannerInstanceIdMeta,
        ),
      );
    }
    if (data.containsKey('item_type')) {
      context.handle(
        _itemTypeMeta,
        itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_itemTypeMeta);
    }
    if (data.containsKey('desired_state')) {
      context.handle(
        _desiredStateMeta,
        desiredState.isAcceptableOrUnknown(
          data['desired_state']!,
          _desiredStateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_desiredStateMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('estimated_date')) {
      context.handle(
        _estimatedDateMeta,
        estimatedDate.isAcceptableOrUnknown(
          data['estimated_date']!,
          _estimatedDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_estimatedDateMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('current_copies')) {
      context.handle(
        _currentCopiesMeta,
        currentCopies.isAcceptableOrUnknown(
          data['current_copies']!,
          _currentCopiesMeta,
        ),
      );
    }
    if (data.containsKey('desired_copies')) {
      context.handle(
        _desiredCopiesMeta,
        desiredCopies.isAcceptableOrUnknown(
          data['desired_copies']!,
          _desiredCopiesMeta,
        ),
      );
    }
    if (data.containsKey('available_from')) {
      context.handle(
        _availableFromMeta,
        availableFrom.isAcceptableOrUnknown(
          data['available_from']!,
          _availableFromMeta,
        ),
      );
    }
    if (data.containsKey('deadline')) {
      context.handle(
        _deadlineMeta,
        deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta),
      );
    }
    if (data.containsKey('date_source')) {
      context.handle(
        _dateSourceMeta,
        dateSource.isAcceptableOrUnknown(data['date_source']!, _dateSourceMeta),
      );
    }
    if (data.containsKey('needs_review')) {
      context.handle(
        _needsReviewMeta,
        needsReview.isAcceptableOrUnknown(
          data['needs_review']!,
          _needsReviewMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlannerTargetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlannerTargetEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      canonicalItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_item_id'],
      ),
      bannerInstanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_instance_id'],
      ),
      itemType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_type'],
      )!,
      desiredState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desired_state'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      estimatedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}estimated_date'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      currentCopies: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_copies'],
      )!,
      desiredCopies: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}desired_copies'],
      )!,
      availableFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}available_from'],
      ),
      deadline: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deadline'],
      ),
      dateSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_source'],
      )!,
      needsReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_review'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlannerTargetsTableTable createAlias(String alias) {
    return $PlannerTargetsTableTable(attachedDatabase, alias);
  }
}

class PlannerTargetEntry extends DataClass
    implements Insertable<PlannerTargetEntry> {
  final String id;
  final String accountId;
  final String name;
  final String? canonicalItemId;
  final String? bannerInstanceId;

  /// 'character' or 'weapon'
  final String itemType;

  /// 'C0', 'C1', 'C2', 'R1', 'R2', etc.
  final String desiredState;

  /// 'hard_lock', 'optional', 'one_shot'
  final String priority;
  final DateTime estimatedDate;
  final int orderIndex;
  final String note;

  /// Canonical ownership copy counts:
  /// Characters: 0 = unowned, 1 = C0, 2 = C1, ..., 7 = C6
  /// Weapons: 0 = unowned, 1 = R1, 2 = R2, ..., 5 = R5
  final int currentCopies;
  final int desiredCopies;
  final DateTime? availableFrom;
  final DateTime? deadline;
  final String dateSource;
  final bool needsReview;
  final bool enabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PlannerTargetEntry({
    required this.id,
    required this.accountId,
    required this.name,
    this.canonicalItemId,
    this.bannerInstanceId,
    required this.itemType,
    required this.desiredState,
    required this.priority,
    required this.estimatedDate,
    required this.orderIndex,
    required this.note,
    required this.currentCopies,
    required this.desiredCopies,
    this.availableFrom,
    this.deadline,
    required this.dateSource,
    required this.needsReview,
    required this.enabled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || canonicalItemId != null) {
      map['canonical_item_id'] = Variable<String>(canonicalItemId);
    }
    if (!nullToAbsent || bannerInstanceId != null) {
      map['banner_instance_id'] = Variable<String>(bannerInstanceId);
    }
    map['item_type'] = Variable<String>(itemType);
    map['desired_state'] = Variable<String>(desiredState);
    map['priority'] = Variable<String>(priority);
    map['estimated_date'] = Variable<DateTime>(estimatedDate);
    map['order_index'] = Variable<int>(orderIndex);
    map['note'] = Variable<String>(note);
    map['current_copies'] = Variable<int>(currentCopies);
    map['desired_copies'] = Variable<int>(desiredCopies);
    if (!nullToAbsent || availableFrom != null) {
      map['available_from'] = Variable<DateTime>(availableFrom);
    }
    if (!nullToAbsent || deadline != null) {
      map['deadline'] = Variable<DateTime>(deadline);
    }
    map['date_source'] = Variable<String>(dateSource);
    map['needs_review'] = Variable<bool>(needsReview);
    map['enabled'] = Variable<bool>(enabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlannerTargetsTableCompanion toCompanion(bool nullToAbsent) {
    return PlannerTargetsTableCompanion(
      id: Value(id),
      accountId: Value(accountId),
      name: Value(name),
      canonicalItemId: canonicalItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(canonicalItemId),
      bannerInstanceId: bannerInstanceId == null && nullToAbsent
          ? const Value.absent()
          : Value(bannerInstanceId),
      itemType: Value(itemType),
      desiredState: Value(desiredState),
      priority: Value(priority),
      estimatedDate: Value(estimatedDate),
      orderIndex: Value(orderIndex),
      note: Value(note),
      currentCopies: Value(currentCopies),
      desiredCopies: Value(desiredCopies),
      availableFrom: availableFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(availableFrom),
      deadline: deadline == null && nullToAbsent
          ? const Value.absent()
          : Value(deadline),
      dateSource: Value(dateSource),
      needsReview: Value(needsReview),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlannerTargetEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlannerTargetEntry(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      name: serializer.fromJson<String>(json['name']),
      canonicalItemId: serializer.fromJson<String?>(json['canonicalItemId']),
      bannerInstanceId: serializer.fromJson<String?>(json['bannerInstanceId']),
      itemType: serializer.fromJson<String>(json['itemType']),
      desiredState: serializer.fromJson<String>(json['desiredState']),
      priority: serializer.fromJson<String>(json['priority']),
      estimatedDate: serializer.fromJson<DateTime>(json['estimatedDate']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      note: serializer.fromJson<String>(json['note']),
      currentCopies: serializer.fromJson<int>(json['currentCopies']),
      desiredCopies: serializer.fromJson<int>(json['desiredCopies']),
      availableFrom: serializer.fromJson<DateTime?>(json['availableFrom']),
      deadline: serializer.fromJson<DateTime?>(json['deadline']),
      dateSource: serializer.fromJson<String>(json['dateSource']),
      needsReview: serializer.fromJson<bool>(json['needsReview']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'name': serializer.toJson<String>(name),
      'canonicalItemId': serializer.toJson<String?>(canonicalItemId),
      'bannerInstanceId': serializer.toJson<String?>(bannerInstanceId),
      'itemType': serializer.toJson<String>(itemType),
      'desiredState': serializer.toJson<String>(desiredState),
      'priority': serializer.toJson<String>(priority),
      'estimatedDate': serializer.toJson<DateTime>(estimatedDate),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'note': serializer.toJson<String>(note),
      'currentCopies': serializer.toJson<int>(currentCopies),
      'desiredCopies': serializer.toJson<int>(desiredCopies),
      'availableFrom': serializer.toJson<DateTime?>(availableFrom),
      'deadline': serializer.toJson<DateTime?>(deadline),
      'dateSource': serializer.toJson<String>(dateSource),
      'needsReview': serializer.toJson<bool>(needsReview),
      'enabled': serializer.toJson<bool>(enabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlannerTargetEntry copyWith({
    String? id,
    String? accountId,
    String? name,
    Value<String?> canonicalItemId = const Value.absent(),
    Value<String?> bannerInstanceId = const Value.absent(),
    String? itemType,
    String? desiredState,
    String? priority,
    DateTime? estimatedDate,
    int? orderIndex,
    String? note,
    int? currentCopies,
    int? desiredCopies,
    Value<DateTime?> availableFrom = const Value.absent(),
    Value<DateTime?> deadline = const Value.absent(),
    String? dateSource,
    bool? needsReview,
    bool? enabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PlannerTargetEntry(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    name: name ?? this.name,
    canonicalItemId: canonicalItemId.present
        ? canonicalItemId.value
        : this.canonicalItemId,
    bannerInstanceId: bannerInstanceId.present
        ? bannerInstanceId.value
        : this.bannerInstanceId,
    itemType: itemType ?? this.itemType,
    desiredState: desiredState ?? this.desiredState,
    priority: priority ?? this.priority,
    estimatedDate: estimatedDate ?? this.estimatedDate,
    orderIndex: orderIndex ?? this.orderIndex,
    note: note ?? this.note,
    currentCopies: currentCopies ?? this.currentCopies,
    desiredCopies: desiredCopies ?? this.desiredCopies,
    availableFrom: availableFrom.present
        ? availableFrom.value
        : this.availableFrom,
    deadline: deadline.present ? deadline.value : this.deadline,
    dateSource: dateSource ?? this.dateSource,
    needsReview: needsReview ?? this.needsReview,
    enabled: enabled ?? this.enabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlannerTargetEntry copyWithCompanion(PlannerTargetsTableCompanion data) {
    return PlannerTargetEntry(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      name: data.name.present ? data.name.value : this.name,
      canonicalItemId: data.canonicalItemId.present
          ? data.canonicalItemId.value
          : this.canonicalItemId,
      bannerInstanceId: data.bannerInstanceId.present
          ? data.bannerInstanceId.value
          : this.bannerInstanceId,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      desiredState: data.desiredState.present
          ? data.desiredState.value
          : this.desiredState,
      priority: data.priority.present ? data.priority.value : this.priority,
      estimatedDate: data.estimatedDate.present
          ? data.estimatedDate.value
          : this.estimatedDate,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      note: data.note.present ? data.note.value : this.note,
      currentCopies: data.currentCopies.present
          ? data.currentCopies.value
          : this.currentCopies,
      desiredCopies: data.desiredCopies.present
          ? data.desiredCopies.value
          : this.desiredCopies,
      availableFrom: data.availableFrom.present
          ? data.availableFrom.value
          : this.availableFrom,
      deadline: data.deadline.present ? data.deadline.value : this.deadline,
      dateSource: data.dateSource.present
          ? data.dateSource.value
          : this.dateSource,
      needsReview: data.needsReview.present
          ? data.needsReview.value
          : this.needsReview,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlannerTargetEntry(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('name: $name, ')
          ..write('canonicalItemId: $canonicalItemId, ')
          ..write('bannerInstanceId: $bannerInstanceId, ')
          ..write('itemType: $itemType, ')
          ..write('desiredState: $desiredState, ')
          ..write('priority: $priority, ')
          ..write('estimatedDate: $estimatedDate, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('note: $note, ')
          ..write('currentCopies: $currentCopies, ')
          ..write('desiredCopies: $desiredCopies, ')
          ..write('availableFrom: $availableFrom, ')
          ..write('deadline: $deadline, ')
          ..write('dateSource: $dateSource, ')
          ..write('needsReview: $needsReview, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    name,
    canonicalItemId,
    bannerInstanceId,
    itemType,
    desiredState,
    priority,
    estimatedDate,
    orderIndex,
    note,
    currentCopies,
    desiredCopies,
    availableFrom,
    deadline,
    dateSource,
    needsReview,
    enabled,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlannerTargetEntry &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.name == this.name &&
          other.canonicalItemId == this.canonicalItemId &&
          other.bannerInstanceId == this.bannerInstanceId &&
          other.itemType == this.itemType &&
          other.desiredState == this.desiredState &&
          other.priority == this.priority &&
          other.estimatedDate == this.estimatedDate &&
          other.orderIndex == this.orderIndex &&
          other.note == this.note &&
          other.currentCopies == this.currentCopies &&
          other.desiredCopies == this.desiredCopies &&
          other.availableFrom == this.availableFrom &&
          other.deadline == this.deadline &&
          other.dateSource == this.dateSource &&
          other.needsReview == this.needsReview &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlannerTargetsTableCompanion extends UpdateCompanion<PlannerTargetEntry> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String> name;
  final Value<String?> canonicalItemId;
  final Value<String?> bannerInstanceId;
  final Value<String> itemType;
  final Value<String> desiredState;
  final Value<String> priority;
  final Value<DateTime> estimatedDate;
  final Value<int> orderIndex;
  final Value<String> note;
  final Value<int> currentCopies;
  final Value<int> desiredCopies;
  final Value<DateTime?> availableFrom;
  final Value<DateTime?> deadline;
  final Value<String> dateSource;
  final Value<bool> needsReview;
  final Value<bool> enabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PlannerTargetsTableCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.name = const Value.absent(),
    this.canonicalItemId = const Value.absent(),
    this.bannerInstanceId = const Value.absent(),
    this.itemType = const Value.absent(),
    this.desiredState = const Value.absent(),
    this.priority = const Value.absent(),
    this.estimatedDate = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.note = const Value.absent(),
    this.currentCopies = const Value.absent(),
    this.desiredCopies = const Value.absent(),
    this.availableFrom = const Value.absent(),
    this.deadline = const Value.absent(),
    this.dateSource = const Value.absent(),
    this.needsReview = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlannerTargetsTableCompanion.insert({
    required String id,
    required String accountId,
    required String name,
    this.canonicalItemId = const Value.absent(),
    this.bannerInstanceId = const Value.absent(),
    required String itemType,
    required String desiredState,
    required String priority,
    required DateTime estimatedDate,
    this.orderIndex = const Value.absent(),
    this.note = const Value.absent(),
    this.currentCopies = const Value.absent(),
    this.desiredCopies = const Value.absent(),
    this.availableFrom = const Value.absent(),
    this.deadline = const Value.absent(),
    this.dateSource = const Value.absent(),
    this.needsReview = const Value.absent(),
    this.enabled = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       name = Value(name),
       itemType = Value(itemType),
       desiredState = Value(desiredState),
       priority = Value(priority),
       estimatedDate = Value(estimatedDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PlannerTargetEntry> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? name,
    Expression<String>? canonicalItemId,
    Expression<String>? bannerInstanceId,
    Expression<String>? itemType,
    Expression<String>? desiredState,
    Expression<String>? priority,
    Expression<DateTime>? estimatedDate,
    Expression<int>? orderIndex,
    Expression<String>? note,
    Expression<int>? currentCopies,
    Expression<int>? desiredCopies,
    Expression<DateTime>? availableFrom,
    Expression<DateTime>? deadline,
    Expression<String>? dateSource,
    Expression<bool>? needsReview,
    Expression<bool>? enabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (name != null) 'name': name,
      if (canonicalItemId != null) 'canonical_item_id': canonicalItemId,
      if (bannerInstanceId != null) 'banner_instance_id': bannerInstanceId,
      if (itemType != null) 'item_type': itemType,
      if (desiredState != null) 'desired_state': desiredState,
      if (priority != null) 'priority': priority,
      if (estimatedDate != null) 'estimated_date': estimatedDate,
      if (orderIndex != null) 'order_index': orderIndex,
      if (note != null) 'note': note,
      if (currentCopies != null) 'current_copies': currentCopies,
      if (desiredCopies != null) 'desired_copies': desiredCopies,
      if (availableFrom != null) 'available_from': availableFrom,
      if (deadline != null) 'deadline': deadline,
      if (dateSource != null) 'date_source': dateSource,
      if (needsReview != null) 'needs_review': needsReview,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlannerTargetsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String>? name,
    Value<String?>? canonicalItemId,
    Value<String?>? bannerInstanceId,
    Value<String>? itemType,
    Value<String>? desiredState,
    Value<String>? priority,
    Value<DateTime>? estimatedDate,
    Value<int>? orderIndex,
    Value<String>? note,
    Value<int>? currentCopies,
    Value<int>? desiredCopies,
    Value<DateTime?>? availableFrom,
    Value<DateTime?>? deadline,
    Value<String>? dateSource,
    Value<bool>? needsReview,
    Value<bool>? enabled,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlannerTargetsTableCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      name: name ?? this.name,
      canonicalItemId: canonicalItemId ?? this.canonicalItemId,
      bannerInstanceId: bannerInstanceId ?? this.bannerInstanceId,
      itemType: itemType ?? this.itemType,
      desiredState: desiredState ?? this.desiredState,
      priority: priority ?? this.priority,
      estimatedDate: estimatedDate ?? this.estimatedDate,
      orderIndex: orderIndex ?? this.orderIndex,
      note: note ?? this.note,
      currentCopies: currentCopies ?? this.currentCopies,
      desiredCopies: desiredCopies ?? this.desiredCopies,
      availableFrom: availableFrom ?? this.availableFrom,
      deadline: deadline ?? this.deadline,
      dateSource: dateSource ?? this.dateSource,
      needsReview: needsReview ?? this.needsReview,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (canonicalItemId.present) {
      map['canonical_item_id'] = Variable<String>(canonicalItemId.value);
    }
    if (bannerInstanceId.present) {
      map['banner_instance_id'] = Variable<String>(bannerInstanceId.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (desiredState.present) {
      map['desired_state'] = Variable<String>(desiredState.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (estimatedDate.present) {
      map['estimated_date'] = Variable<DateTime>(estimatedDate.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (currentCopies.present) {
      map['current_copies'] = Variable<int>(currentCopies.value);
    }
    if (desiredCopies.present) {
      map['desired_copies'] = Variable<int>(desiredCopies.value);
    }
    if (availableFrom.present) {
      map['available_from'] = Variable<DateTime>(availableFrom.value);
    }
    if (deadline.present) {
      map['deadline'] = Variable<DateTime>(deadline.value);
    }
    if (dateSource.present) {
      map['date_source'] = Variable<String>(dateSource.value);
    }
    if (needsReview.present) {
      map['needs_review'] = Variable<bool>(needsReview.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannerTargetsTableCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('name: $name, ')
          ..write('canonicalItemId: $canonicalItemId, ')
          ..write('bannerInstanceId: $bannerInstanceId, ')
          ..write('itemType: $itemType, ')
          ..write('desiredState: $desiredState, ')
          ..write('priority: $priority, ')
          ..write('estimatedDate: $estimatedDate, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('note: $note, ')
          ..write('currentCopies: $currentCopies, ')
          ..write('desiredCopies: $desiredCopies, ')
          ..write('availableFrom: $availableFrom, ')
          ..write('deadline: $deadline, ')
          ..write('dateSource: $dateSource, ')
          ..write('needsReview: $needsReview, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IncomeSourcesTableTable extends IncomeSourcesTable
    with TableInfo<$IncomeSourcesTableTable, IncomeSourceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncomeSourcesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('General'),
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<String> confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('recurring_user_enabled'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    name,
    amount,
    frequency,
    startDate,
    endDate,
    isEnabled,
    category,
    confidence,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'income_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncomeSourceEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IncomeSourceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncomeSourceEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $IncomeSourcesTableTable createAlias(String alias) {
    return $IncomeSourcesTableTable(attachedDatabase, alias);
  }
}

class IncomeSourceEntry extends DataClass
    implements Insertable<IncomeSourceEntry> {
  final String id;
  final String accountId;
  final String name;
  final int amount;

  /// 'daily', 'per_patch', 'one_time'
  final String frequency;
  final DateTime startDate;
  final DateTime endDate;
  final bool isEnabled;
  final String category;

  /// 'fixed_manual', 'recurring_user_enabled', 'estimated'
  final String confidence;
  final DateTime createdAt;
  final DateTime updatedAt;
  const IncomeSourceEntry({
    required this.id,
    required this.accountId,
    required this.name,
    required this.amount,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.isEnabled,
    required this.category,
    required this.confidence,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<int>(amount);
    map['frequency'] = Variable<String>(frequency);
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['category'] = Variable<String>(category);
    map['confidence'] = Variable<String>(confidence);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  IncomeSourcesTableCompanion toCompanion(bool nullToAbsent) {
    return IncomeSourcesTableCompanion(
      id: Value(id),
      accountId: Value(accountId),
      name: Value(name),
      amount: Value(amount),
      frequency: Value(frequency),
      startDate: Value(startDate),
      endDate: Value(endDate),
      isEnabled: Value(isEnabled),
      category: Value(category),
      confidence: Value(confidence),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory IncomeSourceEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncomeSourceEntry(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<int>(json['amount']),
      frequency: serializer.fromJson<String>(json['frequency']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      category: serializer.fromJson<String>(json['category']),
      confidence: serializer.fromJson<String>(json['confidence']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<int>(amount),
      'frequency': serializer.toJson<String>(frequency),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'category': serializer.toJson<String>(category),
      'confidence': serializer.toJson<String>(confidence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  IncomeSourceEntry copyWith({
    String? id,
    String? accountId,
    String? name,
    int? amount,
    String? frequency,
    DateTime? startDate,
    DateTime? endDate,
    bool? isEnabled,
    String? category,
    String? confidence,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => IncomeSourceEntry(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    frequency: frequency ?? this.frequency,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    isEnabled: isEnabled ?? this.isEnabled,
    category: category ?? this.category,
    confidence: confidence ?? this.confidence,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  IncomeSourceEntry copyWithCompanion(IncomeSourcesTableCompanion data) {
    return IncomeSourceEntry(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      category: data.category.present ? data.category.value : this.category,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncomeSourceEntry(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('frequency: $frequency, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('category: $category, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    name,
    amount,
    frequency,
    startDate,
    endDate,
    isEnabled,
    category,
    confidence,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncomeSourceEntry &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.frequency == this.frequency &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.isEnabled == this.isEnabled &&
          other.category == this.category &&
          other.confidence == this.confidence &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class IncomeSourcesTableCompanion extends UpdateCompanion<IncomeSourceEntry> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String> name;
  final Value<int> amount;
  final Value<String> frequency;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<bool> isEnabled;
  final Value<String> category;
  final Value<String> confidence;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const IncomeSourcesTableCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.frequency = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.category = const Value.absent(),
    this.confidence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IncomeSourcesTableCompanion.insert({
    required String id,
    required String accountId,
    required String name,
    required int amount,
    required String frequency,
    required DateTime startDate,
    required DateTime endDate,
    this.isEnabled = const Value.absent(),
    this.category = const Value.absent(),
    this.confidence = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       name = Value(name),
       amount = Value(amount),
       frequency = Value(frequency),
       startDate = Value(startDate),
       endDate = Value(endDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<IncomeSourceEntry> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? name,
    Expression<int>? amount,
    Expression<String>? frequency,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<bool>? isEnabled,
    Expression<String>? category,
    Expression<String>? confidence,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (frequency != null) 'frequency': frequency,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (category != null) 'category': category,
      if (confidence != null) 'confidence': confidence,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IncomeSourcesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String>? name,
    Value<int>? amount,
    Value<String>? frequency,
    Value<DateTime>? startDate,
    Value<DateTime>? endDate,
    Value<bool>? isEnabled,
    Value<String>? category,
    Value<String>? confidence,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return IncomeSourcesTableCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isEnabled: isEnabled ?? this.isEnabled,
      category: category ?? this.category,
      confidence: confidence ?? this.confidence,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(confidence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncomeSourcesTableCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('frequency: $frequency, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('category: $category, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportSessionsTableTable extends ImportSessionsTable
    with TableInfo<$ImportSessionsTableTable, ImportSessionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportSessionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceLangMeta = const VerificationMeta(
    'sourceLang',
  );
  @override
  late final GeneratedColumn<String> sourceLang = GeneratedColumn<String>(
    'source_lang',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordsDetectedMeta = const VerificationMeta(
    'recordsDetected',
  );
  @override
  late final GeneratedColumn<int> recordsDetected = GeneratedColumn<int>(
    'records_detected',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _recordsAddedMeta = const VerificationMeta(
    'recordsAdded',
  );
  @override
  late final GeneratedColumn<int> recordsAdded = GeneratedColumn<int>(
    'records_added',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _duplicatesMeta = const VerificationMeta(
    'duplicates',
  );
  @override
  late final GeneratedColumn<int> duplicates = GeneratedColumn<int>(
    'duplicates',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _conflictsMeta = const VerificationMeta(
    'conflicts',
  );
  @override
  late final GeneratedColumn<int> conflicts = GeneratedColumn<int>(
    'conflicts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('completed'),
  );
  static const VerificationMeta _errorSummaryMeta = const VerificationMeta(
    'errorSummary',
  );
  @override
  late final GeneratedColumn<String> errorSummary = GeneratedColumn<String>(
    'error_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    source,
    sourceLang,
    startedAt,
    completedAt,
    recordsDetected,
    recordsAdded,
    duplicates,
    conflicts,
    status,
    errorSummary,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportSessionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_lang')) {
      context.handle(
        _sourceLangMeta,
        sourceLang.isAcceptableOrUnknown(data['source_lang']!, _sourceLangMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('records_detected')) {
      context.handle(
        _recordsDetectedMeta,
        recordsDetected.isAcceptableOrUnknown(
          data['records_detected']!,
          _recordsDetectedMeta,
        ),
      );
    }
    if (data.containsKey('records_added')) {
      context.handle(
        _recordsAddedMeta,
        recordsAdded.isAcceptableOrUnknown(
          data['records_added']!,
          _recordsAddedMeta,
        ),
      );
    }
    if (data.containsKey('duplicates')) {
      context.handle(
        _duplicatesMeta,
        duplicates.isAcceptableOrUnknown(data['duplicates']!, _duplicatesMeta),
      );
    }
    if (data.containsKey('conflicts')) {
      context.handle(
        _conflictsMeta,
        conflicts.isAcceptableOrUnknown(data['conflicts']!, _conflictsMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('error_summary')) {
      context.handle(
        _errorSummaryMeta,
        errorSummary.isAcceptableOrUnknown(
          data['error_summary']!,
          _errorSummaryMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportSessionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportSessionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sourceLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_lang'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      recordsDetected: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}records_detected'],
      )!,
      recordsAdded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}records_added'],
      )!,
      duplicates: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duplicates'],
      )!,
      conflicts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conflicts'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      errorSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_summary'],
      ),
    );
  }

  @override
  $ImportSessionsTableTable createAlias(String alias) {
    return $ImportSessionsTableTable(attachedDatabase, alias);
  }
}

class ImportSessionEntry extends DataClass
    implements Insertable<ImportSessionEntry> {
  final String id;
  final String accountId;

  /// Source of the import ('automatic', 'uigf', 'paimon_backup', 'manual', 'app_backup')
  final String source;

  /// Language code of the import source if known (e.g. 'es', 'en')
  final String? sourceLang;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int recordsDetected;
  final int recordsAdded;
  final int duplicates;
  final int conflicts;
  final String status;
  final String? errorSummary;
  const ImportSessionEntry({
    required this.id,
    required this.accountId,
    required this.source,
    this.sourceLang,
    required this.startedAt,
    this.completedAt,
    required this.recordsDetected,
    required this.recordsAdded,
    required this.duplicates,
    required this.conflicts,
    required this.status,
    this.errorSummary,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || sourceLang != null) {
      map['source_lang'] = Variable<String>(sourceLang);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['records_detected'] = Variable<int>(recordsDetected);
    map['records_added'] = Variable<int>(recordsAdded);
    map['duplicates'] = Variable<int>(duplicates);
    map['conflicts'] = Variable<int>(conflicts);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || errorSummary != null) {
      map['error_summary'] = Variable<String>(errorSummary);
    }
    return map;
  }

  ImportSessionsTableCompanion toCompanion(bool nullToAbsent) {
    return ImportSessionsTableCompanion(
      id: Value(id),
      accountId: Value(accountId),
      source: Value(source),
      sourceLang: sourceLang == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceLang),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      recordsDetected: Value(recordsDetected),
      recordsAdded: Value(recordsAdded),
      duplicates: Value(duplicates),
      conflicts: Value(conflicts),
      status: Value(status),
      errorSummary: errorSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(errorSummary),
    );
  }

  factory ImportSessionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportSessionEntry(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      source: serializer.fromJson<String>(json['source']),
      sourceLang: serializer.fromJson<String?>(json['sourceLang']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      recordsDetected: serializer.fromJson<int>(json['recordsDetected']),
      recordsAdded: serializer.fromJson<int>(json['recordsAdded']),
      duplicates: serializer.fromJson<int>(json['duplicates']),
      conflicts: serializer.fromJson<int>(json['conflicts']),
      status: serializer.fromJson<String>(json['status']),
      errorSummary: serializer.fromJson<String?>(json['errorSummary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'source': serializer.toJson<String>(source),
      'sourceLang': serializer.toJson<String?>(sourceLang),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'recordsDetected': serializer.toJson<int>(recordsDetected),
      'recordsAdded': serializer.toJson<int>(recordsAdded),
      'duplicates': serializer.toJson<int>(duplicates),
      'conflicts': serializer.toJson<int>(conflicts),
      'status': serializer.toJson<String>(status),
      'errorSummary': serializer.toJson<String?>(errorSummary),
    };
  }

  ImportSessionEntry copyWith({
    String? id,
    String? accountId,
    String? source,
    Value<String?> sourceLang = const Value.absent(),
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    int? recordsDetected,
    int? recordsAdded,
    int? duplicates,
    int? conflicts,
    String? status,
    Value<String?> errorSummary = const Value.absent(),
  }) => ImportSessionEntry(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    source: source ?? this.source,
    sourceLang: sourceLang.present ? sourceLang.value : this.sourceLang,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    recordsDetected: recordsDetected ?? this.recordsDetected,
    recordsAdded: recordsAdded ?? this.recordsAdded,
    duplicates: duplicates ?? this.duplicates,
    conflicts: conflicts ?? this.conflicts,
    status: status ?? this.status,
    errorSummary: errorSummary.present ? errorSummary.value : this.errorSummary,
  );
  ImportSessionEntry copyWithCompanion(ImportSessionsTableCompanion data) {
    return ImportSessionEntry(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      source: data.source.present ? data.source.value : this.source,
      sourceLang: data.sourceLang.present
          ? data.sourceLang.value
          : this.sourceLang,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      recordsDetected: data.recordsDetected.present
          ? data.recordsDetected.value
          : this.recordsDetected,
      recordsAdded: data.recordsAdded.present
          ? data.recordsAdded.value
          : this.recordsAdded,
      duplicates: data.duplicates.present
          ? data.duplicates.value
          : this.duplicates,
      conflicts: data.conflicts.present ? data.conflicts.value : this.conflicts,
      status: data.status.present ? data.status.value : this.status,
      errorSummary: data.errorSummary.present
          ? data.errorSummary.value
          : this.errorSummary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportSessionEntry(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('source: $source, ')
          ..write('sourceLang: $sourceLang, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('recordsDetected: $recordsDetected, ')
          ..write('recordsAdded: $recordsAdded, ')
          ..write('duplicates: $duplicates, ')
          ..write('conflicts: $conflicts, ')
          ..write('status: $status, ')
          ..write('errorSummary: $errorSummary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    source,
    sourceLang,
    startedAt,
    completedAt,
    recordsDetected,
    recordsAdded,
    duplicates,
    conflicts,
    status,
    errorSummary,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportSessionEntry &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.source == this.source &&
          other.sourceLang == this.sourceLang &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.recordsDetected == this.recordsDetected &&
          other.recordsAdded == this.recordsAdded &&
          other.duplicates == this.duplicates &&
          other.conflicts == this.conflicts &&
          other.status == this.status &&
          other.errorSummary == this.errorSummary);
}

class ImportSessionsTableCompanion extends UpdateCompanion<ImportSessionEntry> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String> source;
  final Value<String?> sourceLang;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<int> recordsDetected;
  final Value<int> recordsAdded;
  final Value<int> duplicates;
  final Value<int> conflicts;
  final Value<String> status;
  final Value<String?> errorSummary;
  final Value<int> rowid;
  const ImportSessionsTableCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceLang = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.recordsDetected = const Value.absent(),
    this.recordsAdded = const Value.absent(),
    this.duplicates = const Value.absent(),
    this.conflicts = const Value.absent(),
    this.status = const Value.absent(),
    this.errorSummary = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportSessionsTableCompanion.insert({
    required String id,
    required String accountId,
    required String source,
    this.sourceLang = const Value.absent(),
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    this.recordsDetected = const Value.absent(),
    this.recordsAdded = const Value.absent(),
    this.duplicates = const Value.absent(),
    this.conflicts = const Value.absent(),
    this.status = const Value.absent(),
    this.errorSummary = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       source = Value(source),
       startedAt = Value(startedAt);
  static Insertable<ImportSessionEntry> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? source,
    Expression<String>? sourceLang,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<int>? recordsDetected,
    Expression<int>? recordsAdded,
    Expression<int>? duplicates,
    Expression<int>? conflicts,
    Expression<String>? status,
    Expression<String>? errorSummary,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (source != null) 'source': source,
      if (sourceLang != null) 'source_lang': sourceLang,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (recordsDetected != null) 'records_detected': recordsDetected,
      if (recordsAdded != null) 'records_added': recordsAdded,
      if (duplicates != null) 'duplicates': duplicates,
      if (conflicts != null) 'conflicts': conflicts,
      if (status != null) 'status': status,
      if (errorSummary != null) 'error_summary': errorSummary,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportSessionsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String>? source,
    Value<String?>? sourceLang,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<int>? recordsDetected,
    Value<int>? recordsAdded,
    Value<int>? duplicates,
    Value<int>? conflicts,
    Value<String>? status,
    Value<String?>? errorSummary,
    Value<int>? rowid,
  }) {
    return ImportSessionsTableCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      source: source ?? this.source,
      sourceLang: sourceLang ?? this.sourceLang,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      recordsDetected: recordsDetected ?? this.recordsDetected,
      recordsAdded: recordsAdded ?? this.recordsAdded,
      duplicates: duplicates ?? this.duplicates,
      conflicts: conflicts ?? this.conflicts,
      status: status ?? this.status,
      errorSummary: errorSummary ?? this.errorSummary,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceLang.present) {
      map['source_lang'] = Variable<String>(sourceLang.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (recordsDetected.present) {
      map['records_detected'] = Variable<int>(recordsDetected.value);
    }
    if (recordsAdded.present) {
      map['records_added'] = Variable<int>(recordsAdded.value);
    }
    if (duplicates.present) {
      map['duplicates'] = Variable<int>(duplicates.value);
    }
    if (conflicts.present) {
      map['conflicts'] = Variable<int>(conflicts.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (errorSummary.present) {
      map['error_summary'] = Variable<String>(errorSummary.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportSessionsTableCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('source: $source, ')
          ..write('sourceLang: $sourceLang, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('recordsDetected: $recordsDetected, ')
          ..write('recordsAdded: $recordsAdded, ')
          ..write('duplicates: $duplicates, ')
          ..write('conflicts: $conflicts, ')
          ..write('status: $status, ')
          ..write('errorSummary: $errorSummary, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, SettingsEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('global'),
  );
  static const VerificationMeta _isDarkModeMeta = const VerificationMeta(
    'isDarkMode',
  );
  @override
  late final GeneratedColumn<bool> isDarkMode = GeneratedColumn<bool>(
    'is_dark_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dark_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _customGenshinPathMeta = const VerificationMeta(
    'customGenshinPath',
  );
  @override
  late final GeneratedColumn<String> customGenshinPath =
      GeneratedColumn<String>(
        'custom_genshin_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isAutoBackupEnabledMeta =
      const VerificationMeta('isAutoBackupEnabled');
  @override
  late final GeneratedColumn<bool> isAutoBackupEnabled = GeneratedColumn<bool>(
    'is_auto_backup_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_auto_backup_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _maxManualSnapshotsMeta =
      const VerificationMeta('maxManualSnapshots');
  @override
  late final GeneratedColumn<int> maxManualSnapshots = GeneratedColumn<int>(
    'max_manual_snapshots',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _isWatchModeEnabledMeta =
      const VerificationMeta('isWatchModeEnabled');
  @override
  late final GeneratedColumn<bool> isWatchModeEnabled = GeneratedColumn<bool>(
    'is_watch_mode_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_watch_mode_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _showRadiancePredictionsMeta =
      const VerificationMeta('showRadiancePredictions');
  @override
  late final GeneratedColumn<bool> showRadiancePredictions =
      GeneratedColumn<bool>(
        'show_radiance_predictions',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("show_radiance_predictions" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _collapseSidebarMeta = const VerificationMeta(
    'collapseSidebar',
  );
  @override
  late final GeneratedColumn<bool> collapseSidebar = GeneratedColumn<bool>(
    'collapse_sidebar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("collapse_sidebar" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastActiveAccountIdMeta =
      const VerificationMeta('lastActiveAccountId');
  @override
  late final GeneratedColumn<String> lastActiveAccountId =
      GeneratedColumn<String>(
        'last_active_account_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    isDarkMode,
    themeMode,
    language,
    customGenshinPath,
    isAutoBackupEnabled,
    maxManualSnapshots,
    isWatchModeEnabled,
    showRadiancePredictions,
    collapseSidebar,
    lastActiveAccountId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('is_dark_mode')) {
      context.handle(
        _isDarkModeMeta,
        isDarkMode.isAcceptableOrUnknown(
          data['is_dark_mode']!,
          _isDarkModeMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('custom_genshin_path')) {
      context.handle(
        _customGenshinPathMeta,
        customGenshinPath.isAcceptableOrUnknown(
          data['custom_genshin_path']!,
          _customGenshinPathMeta,
        ),
      );
    }
    if (data.containsKey('is_auto_backup_enabled')) {
      context.handle(
        _isAutoBackupEnabledMeta,
        isAutoBackupEnabled.isAcceptableOrUnknown(
          data['is_auto_backup_enabled']!,
          _isAutoBackupEnabledMeta,
        ),
      );
    }
    if (data.containsKey('max_manual_snapshots')) {
      context.handle(
        _maxManualSnapshotsMeta,
        maxManualSnapshots.isAcceptableOrUnknown(
          data['max_manual_snapshots']!,
          _maxManualSnapshotsMeta,
        ),
      );
    }
    if (data.containsKey('is_watch_mode_enabled')) {
      context.handle(
        _isWatchModeEnabledMeta,
        isWatchModeEnabled.isAcceptableOrUnknown(
          data['is_watch_mode_enabled']!,
          _isWatchModeEnabledMeta,
        ),
      );
    }
    if (data.containsKey('show_radiance_predictions')) {
      context.handle(
        _showRadiancePredictionsMeta,
        showRadiancePredictions.isAcceptableOrUnknown(
          data['show_radiance_predictions']!,
          _showRadiancePredictionsMeta,
        ),
      );
    }
    if (data.containsKey('collapse_sidebar')) {
      context.handle(
        _collapseSidebarMeta,
        collapseSidebar.isAcceptableOrUnknown(
          data['collapse_sidebar']!,
          _collapseSidebarMeta,
        ),
      );
    }
    if (data.containsKey('last_active_account_id')) {
      context.handle(
        _lastActiveAccountIdMeta,
        lastActiveAccountId.isAcceptableOrUnknown(
          data['last_active_account_id']!,
          _lastActiveAccountIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      isDarkMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dark_mode'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      customGenshinPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_genshin_path'],
      ),
      isAutoBackupEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_auto_backup_enabled'],
      )!,
      maxManualSnapshots: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_manual_snapshots'],
      )!,
      isWatchModeEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_watch_mode_enabled'],
      )!,
      showRadiancePredictions: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_radiance_predictions'],
      )!,
      collapseSidebar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}collapse_sidebar'],
      )!,
      lastActiveAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_active_account_id'],
      ),
    );
  }

  @override
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }
}

class SettingsEntry extends DataClass implements Insertable<SettingsEntry> {
  final String id;
  final bool isDarkMode;
  final String themeMode;

  /// 'en' or 'es'
  final String language;
  final String? customGenshinPath;
  final bool isAutoBackupEnabled;
  final int maxManualSnapshots;
  final bool isWatchModeEnabled;
  final bool showRadiancePredictions;
  final bool collapseSidebar;
  final String? lastActiveAccountId;
  const SettingsEntry({
    required this.id,
    required this.isDarkMode,
    required this.themeMode,
    required this.language,
    this.customGenshinPath,
    required this.isAutoBackupEnabled,
    required this.maxManualSnapshots,
    required this.isWatchModeEnabled,
    required this.showRadiancePredictions,
    required this.collapseSidebar,
    this.lastActiveAccountId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['is_dark_mode'] = Variable<bool>(isDarkMode);
    map['theme_mode'] = Variable<String>(themeMode);
    map['language'] = Variable<String>(language);
    if (!nullToAbsent || customGenshinPath != null) {
      map['custom_genshin_path'] = Variable<String>(customGenshinPath);
    }
    map['is_auto_backup_enabled'] = Variable<bool>(isAutoBackupEnabled);
    map['max_manual_snapshots'] = Variable<int>(maxManualSnapshots);
    map['is_watch_mode_enabled'] = Variable<bool>(isWatchModeEnabled);
    map['show_radiance_predictions'] = Variable<bool>(showRadiancePredictions);
    map['collapse_sidebar'] = Variable<bool>(collapseSidebar);
    if (!nullToAbsent || lastActiveAccountId != null) {
      map['last_active_account_id'] = Variable<String>(lastActiveAccountId);
    }
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(
      id: Value(id),
      isDarkMode: Value(isDarkMode),
      themeMode: Value(themeMode),
      language: Value(language),
      customGenshinPath: customGenshinPath == null && nullToAbsent
          ? const Value.absent()
          : Value(customGenshinPath),
      isAutoBackupEnabled: Value(isAutoBackupEnabled),
      maxManualSnapshots: Value(maxManualSnapshots),
      isWatchModeEnabled: Value(isWatchModeEnabled),
      showRadiancePredictions: Value(showRadiancePredictions),
      collapseSidebar: Value(collapseSidebar),
      lastActiveAccountId: lastActiveAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastActiveAccountId),
    );
  }

  factory SettingsEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsEntry(
      id: serializer.fromJson<String>(json['id']),
      isDarkMode: serializer.fromJson<bool>(json['isDarkMode']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      language: serializer.fromJson<String>(json['language']),
      customGenshinPath: serializer.fromJson<String?>(
        json['customGenshinPath'],
      ),
      isAutoBackupEnabled: serializer.fromJson<bool>(
        json['isAutoBackupEnabled'],
      ),
      maxManualSnapshots: serializer.fromJson<int>(json['maxManualSnapshots']),
      isWatchModeEnabled: serializer.fromJson<bool>(json['isWatchModeEnabled']),
      showRadiancePredictions: serializer.fromJson<bool>(
        json['showRadiancePredictions'],
      ),
      collapseSidebar: serializer.fromJson<bool>(json['collapseSidebar']),
      lastActiveAccountId: serializer.fromJson<String?>(
        json['lastActiveAccountId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'isDarkMode': serializer.toJson<bool>(isDarkMode),
      'themeMode': serializer.toJson<String>(themeMode),
      'language': serializer.toJson<String>(language),
      'customGenshinPath': serializer.toJson<String?>(customGenshinPath),
      'isAutoBackupEnabled': serializer.toJson<bool>(isAutoBackupEnabled),
      'maxManualSnapshots': serializer.toJson<int>(maxManualSnapshots),
      'isWatchModeEnabled': serializer.toJson<bool>(isWatchModeEnabled),
      'showRadiancePredictions': serializer.toJson<bool>(
        showRadiancePredictions,
      ),
      'collapseSidebar': serializer.toJson<bool>(collapseSidebar),
      'lastActiveAccountId': serializer.toJson<String?>(lastActiveAccountId),
    };
  }

  SettingsEntry copyWith({
    String? id,
    bool? isDarkMode,
    String? themeMode,
    String? language,
    Value<String?> customGenshinPath = const Value.absent(),
    bool? isAutoBackupEnabled,
    int? maxManualSnapshots,
    bool? isWatchModeEnabled,
    bool? showRadiancePredictions,
    bool? collapseSidebar,
    Value<String?> lastActiveAccountId = const Value.absent(),
  }) => SettingsEntry(
    id: id ?? this.id,
    isDarkMode: isDarkMode ?? this.isDarkMode,
    themeMode: themeMode ?? this.themeMode,
    language: language ?? this.language,
    customGenshinPath: customGenshinPath.present
        ? customGenshinPath.value
        : this.customGenshinPath,
    isAutoBackupEnabled: isAutoBackupEnabled ?? this.isAutoBackupEnabled,
    maxManualSnapshots: maxManualSnapshots ?? this.maxManualSnapshots,
    isWatchModeEnabled: isWatchModeEnabled ?? this.isWatchModeEnabled,
    showRadiancePredictions:
        showRadiancePredictions ?? this.showRadiancePredictions,
    collapseSidebar: collapseSidebar ?? this.collapseSidebar,
    lastActiveAccountId: lastActiveAccountId.present
        ? lastActiveAccountId.value
        : this.lastActiveAccountId,
  );
  SettingsEntry copyWithCompanion(SettingsTableCompanion data) {
    return SettingsEntry(
      id: data.id.present ? data.id.value : this.id,
      isDarkMode: data.isDarkMode.present
          ? data.isDarkMode.value
          : this.isDarkMode,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      language: data.language.present ? data.language.value : this.language,
      customGenshinPath: data.customGenshinPath.present
          ? data.customGenshinPath.value
          : this.customGenshinPath,
      isAutoBackupEnabled: data.isAutoBackupEnabled.present
          ? data.isAutoBackupEnabled.value
          : this.isAutoBackupEnabled,
      maxManualSnapshots: data.maxManualSnapshots.present
          ? data.maxManualSnapshots.value
          : this.maxManualSnapshots,
      isWatchModeEnabled: data.isWatchModeEnabled.present
          ? data.isWatchModeEnabled.value
          : this.isWatchModeEnabled,
      showRadiancePredictions: data.showRadiancePredictions.present
          ? data.showRadiancePredictions.value
          : this.showRadiancePredictions,
      collapseSidebar: data.collapseSidebar.present
          ? data.collapseSidebar.value
          : this.collapseSidebar,
      lastActiveAccountId: data.lastActiveAccountId.present
          ? data.lastActiveAccountId.value
          : this.lastActiveAccountId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsEntry(')
          ..write('id: $id, ')
          ..write('isDarkMode: $isDarkMode, ')
          ..write('themeMode: $themeMode, ')
          ..write('language: $language, ')
          ..write('customGenshinPath: $customGenshinPath, ')
          ..write('isAutoBackupEnabled: $isAutoBackupEnabled, ')
          ..write('maxManualSnapshots: $maxManualSnapshots, ')
          ..write('isWatchModeEnabled: $isWatchModeEnabled, ')
          ..write('showRadiancePredictions: $showRadiancePredictions, ')
          ..write('collapseSidebar: $collapseSidebar, ')
          ..write('lastActiveAccountId: $lastActiveAccountId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    isDarkMode,
    themeMode,
    language,
    customGenshinPath,
    isAutoBackupEnabled,
    maxManualSnapshots,
    isWatchModeEnabled,
    showRadiancePredictions,
    collapseSidebar,
    lastActiveAccountId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsEntry &&
          other.id == this.id &&
          other.isDarkMode == this.isDarkMode &&
          other.themeMode == this.themeMode &&
          other.language == this.language &&
          other.customGenshinPath == this.customGenshinPath &&
          other.isAutoBackupEnabled == this.isAutoBackupEnabled &&
          other.maxManualSnapshots == this.maxManualSnapshots &&
          other.isWatchModeEnabled == this.isWatchModeEnabled &&
          other.showRadiancePredictions == this.showRadiancePredictions &&
          other.collapseSidebar == this.collapseSidebar &&
          other.lastActiveAccountId == this.lastActiveAccountId);
}

class SettingsTableCompanion extends UpdateCompanion<SettingsEntry> {
  final Value<String> id;
  final Value<bool> isDarkMode;
  final Value<String> themeMode;
  final Value<String> language;
  final Value<String?> customGenshinPath;
  final Value<bool> isAutoBackupEnabled;
  final Value<int> maxManualSnapshots;
  final Value<bool> isWatchModeEnabled;
  final Value<bool> showRadiancePredictions;
  final Value<bool> collapseSidebar;
  final Value<String?> lastActiveAccountId;
  final Value<int> rowid;
  const SettingsTableCompanion({
    this.id = const Value.absent(),
    this.isDarkMode = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.language = const Value.absent(),
    this.customGenshinPath = const Value.absent(),
    this.isAutoBackupEnabled = const Value.absent(),
    this.maxManualSnapshots = const Value.absent(),
    this.isWatchModeEnabled = const Value.absent(),
    this.showRadiancePredictions = const Value.absent(),
    this.collapseSidebar = const Value.absent(),
    this.lastActiveAccountId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.isDarkMode = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.language = const Value.absent(),
    this.customGenshinPath = const Value.absent(),
    this.isAutoBackupEnabled = const Value.absent(),
    this.maxManualSnapshots = const Value.absent(),
    this.isWatchModeEnabled = const Value.absent(),
    this.showRadiancePredictions = const Value.absent(),
    this.collapseSidebar = const Value.absent(),
    this.lastActiveAccountId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<SettingsEntry> custom({
    Expression<String>? id,
    Expression<bool>? isDarkMode,
    Expression<String>? themeMode,
    Expression<String>? language,
    Expression<String>? customGenshinPath,
    Expression<bool>? isAutoBackupEnabled,
    Expression<int>? maxManualSnapshots,
    Expression<bool>? isWatchModeEnabled,
    Expression<bool>? showRadiancePredictions,
    Expression<bool>? collapseSidebar,
    Expression<String>? lastActiveAccountId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (isDarkMode != null) 'is_dark_mode': isDarkMode,
      if (themeMode != null) 'theme_mode': themeMode,
      if (language != null) 'language': language,
      if (customGenshinPath != null) 'custom_genshin_path': customGenshinPath,
      if (isAutoBackupEnabled != null)
        'is_auto_backup_enabled': isAutoBackupEnabled,
      if (maxManualSnapshots != null)
        'max_manual_snapshots': maxManualSnapshots,
      if (isWatchModeEnabled != null)
        'is_watch_mode_enabled': isWatchModeEnabled,
      if (showRadiancePredictions != null)
        'show_radiance_predictions': showRadiancePredictions,
      if (collapseSidebar != null) 'collapse_sidebar': collapseSidebar,
      if (lastActiveAccountId != null)
        'last_active_account_id': lastActiveAccountId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsTableCompanion copyWith({
    Value<String>? id,
    Value<bool>? isDarkMode,
    Value<String>? themeMode,
    Value<String>? language,
    Value<String?>? customGenshinPath,
    Value<bool>? isAutoBackupEnabled,
    Value<int>? maxManualSnapshots,
    Value<bool>? isWatchModeEnabled,
    Value<bool>? showRadiancePredictions,
    Value<bool>? collapseSidebar,
    Value<String?>? lastActiveAccountId,
    Value<int>? rowid,
  }) {
    return SettingsTableCompanion(
      id: id ?? this.id,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      customGenshinPath: customGenshinPath ?? this.customGenshinPath,
      isAutoBackupEnabled: isAutoBackupEnabled ?? this.isAutoBackupEnabled,
      maxManualSnapshots: maxManualSnapshots ?? this.maxManualSnapshots,
      isWatchModeEnabled: isWatchModeEnabled ?? this.isWatchModeEnabled,
      showRadiancePredictions:
          showRadiancePredictions ?? this.showRadiancePredictions,
      collapseSidebar: collapseSidebar ?? this.collapseSidebar,
      lastActiveAccountId: lastActiveAccountId ?? this.lastActiveAccountId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (isDarkMode.present) {
      map['is_dark_mode'] = Variable<bool>(isDarkMode.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (customGenshinPath.present) {
      map['custom_genshin_path'] = Variable<String>(customGenshinPath.value);
    }
    if (isAutoBackupEnabled.present) {
      map['is_auto_backup_enabled'] = Variable<bool>(isAutoBackupEnabled.value);
    }
    if (maxManualSnapshots.present) {
      map['max_manual_snapshots'] = Variable<int>(maxManualSnapshots.value);
    }
    if (isWatchModeEnabled.present) {
      map['is_watch_mode_enabled'] = Variable<bool>(isWatchModeEnabled.value);
    }
    if (showRadiancePredictions.present) {
      map['show_radiance_predictions'] = Variable<bool>(
        showRadiancePredictions.value,
      );
    }
    if (collapseSidebar.present) {
      map['collapse_sidebar'] = Variable<bool>(collapseSidebar.value);
    }
    if (lastActiveAccountId.present) {
      map['last_active_account_id'] = Variable<String>(
        lastActiveAccountId.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('isDarkMode: $isDarkMode, ')
          ..write('themeMode: $themeMode, ')
          ..write('language: $language, ')
          ..write('customGenshinPath: $customGenshinPath, ')
          ..write('isAutoBackupEnabled: $isAutoBackupEnabled, ')
          ..write('maxManualSnapshots: $maxManualSnapshots, ')
          ..write('isWatchModeEnabled: $isWatchModeEnabled, ')
          ..write('showRadiancePredictions: $showRadiancePredictions, ')
          ..write('collapseSidebar: $collapseSidebar, ')
          ..write('lastActiveAccountId: $lastActiveAccountId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BackupRecordsTableTable extends BackupRecordsTable
    with TableInfo<$BackupRecordsTableTable, BackupRecordEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BackupRecordsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountsCountMeta = const VerificationMeta(
    'accountsCount',
  );
  @override
  late final GeneratedColumn<int> accountsCount = GeneratedColumn<int>(
    'accounts_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wishesCountMeta = const VerificationMeta(
    'wishesCount',
  );
  @override
  late final GeneratedColumn<int> wishesCount = GeneratedColumn<int>(
    'wishes_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    type,
    accountsCount,
    wishesCount,
    fileSizeBytes,
    note,
    filePath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'backup_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<BackupRecordEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('accounts_count')) {
      context.handle(
        _accountsCountMeta,
        accountsCount.isAcceptableOrUnknown(
          data['accounts_count']!,
          _accountsCountMeta,
        ),
      );
    }
    if (data.containsKey('wishes_count')) {
      context.handle(
        _wishesCountMeta,
        wishesCount.isAcceptableOrUnknown(
          data['wishes_count']!,
          _wishesCountMeta,
        ),
      );
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BackupRecordEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BackupRecordEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      accountsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accounts_count'],
      )!,
      wishesCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wishes_count'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
    );
  }

  @override
  $BackupRecordsTableTable createAlias(String alias) {
    return $BackupRecordsTableTable(attachedDatabase, alias);
  }
}

class BackupRecordEntry extends DataClass
    implements Insertable<BackupRecordEntry> {
  final String id;
  final DateTime timestamp;

  /// 'auto_snapshot', 'before_import', 'after_import', 'before_restore',
  /// 'manual', 'cloud'
  final String type;
  final int accountsCount;
  final int wishesCount;
  final int fileSizeBytes;
  final String? note;
  final String? filePath;
  const BackupRecordEntry({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.accountsCount,
    required this.wishesCount,
    required this.fileSizeBytes,
    this.note,
    this.filePath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['type'] = Variable<String>(type);
    map['accounts_count'] = Variable<int>(accountsCount);
    map['wishes_count'] = Variable<int>(wishesCount);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    return map;
  }

  BackupRecordsTableCompanion toCompanion(bool nullToAbsent) {
    return BackupRecordsTableCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      type: Value(type),
      accountsCount: Value(accountsCount),
      wishesCount: Value(wishesCount),
      fileSizeBytes: Value(fileSizeBytes),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
    );
  }

  factory BackupRecordEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BackupRecordEntry(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      type: serializer.fromJson<String>(json['type']),
      accountsCount: serializer.fromJson<int>(json['accountsCount']),
      wishesCount: serializer.fromJson<int>(json['wishesCount']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      note: serializer.fromJson<String?>(json['note']),
      filePath: serializer.fromJson<String?>(json['filePath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'type': serializer.toJson<String>(type),
      'accountsCount': serializer.toJson<int>(accountsCount),
      'wishesCount': serializer.toJson<int>(wishesCount),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'note': serializer.toJson<String?>(note),
      'filePath': serializer.toJson<String?>(filePath),
    };
  }

  BackupRecordEntry copyWith({
    String? id,
    DateTime? timestamp,
    String? type,
    int? accountsCount,
    int? wishesCount,
    int? fileSizeBytes,
    Value<String?> note = const Value.absent(),
    Value<String?> filePath = const Value.absent(),
  }) => BackupRecordEntry(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    type: type ?? this.type,
    accountsCount: accountsCount ?? this.accountsCount,
    wishesCount: wishesCount ?? this.wishesCount,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    note: note.present ? note.value : this.note,
    filePath: filePath.present ? filePath.value : this.filePath,
  );
  BackupRecordEntry copyWithCompanion(BackupRecordsTableCompanion data) {
    return BackupRecordEntry(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      type: data.type.present ? data.type.value : this.type,
      accountsCount: data.accountsCount.present
          ? data.accountsCount.value
          : this.accountsCount,
      wishesCount: data.wishesCount.present
          ? data.wishesCount.value
          : this.wishesCount,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      note: data.note.present ? data.note.value : this.note,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BackupRecordEntry(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('type: $type, ')
          ..write('accountsCount: $accountsCount, ')
          ..write('wishesCount: $wishesCount, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('note: $note, ')
          ..write('filePath: $filePath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    timestamp,
    type,
    accountsCount,
    wishesCount,
    fileSizeBytes,
    note,
    filePath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BackupRecordEntry &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.type == this.type &&
          other.accountsCount == this.accountsCount &&
          other.wishesCount == this.wishesCount &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.note == this.note &&
          other.filePath == this.filePath);
}

class BackupRecordsTableCompanion extends UpdateCompanion<BackupRecordEntry> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<String> type;
  final Value<int> accountsCount;
  final Value<int> wishesCount;
  final Value<int> fileSizeBytes;
  final Value<String?> note;
  final Value<String?> filePath;
  final Value<int> rowid;
  const BackupRecordsTableCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.type = const Value.absent(),
    this.accountsCount = const Value.absent(),
    this.wishesCount = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.note = const Value.absent(),
    this.filePath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BackupRecordsTableCompanion.insert({
    required String id,
    required DateTime timestamp,
    required String type,
    this.accountsCount = const Value.absent(),
    this.wishesCount = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.note = const Value.absent(),
    this.filePath = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       type = Value(type);
  static Insertable<BackupRecordEntry> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? type,
    Expression<int>? accountsCount,
    Expression<int>? wishesCount,
    Expression<int>? fileSizeBytes,
    Expression<String>? note,
    Expression<String>? filePath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (type != null) 'type': type,
      if (accountsCount != null) 'accounts_count': accountsCount,
      if (wishesCount != null) 'wishes_count': wishesCount,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (note != null) 'note': note,
      if (filePath != null) 'file_path': filePath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BackupRecordsTableCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<String>? type,
    Value<int>? accountsCount,
    Value<int>? wishesCount,
    Value<int>? fileSizeBytes,
    Value<String?>? note,
    Value<String?>? filePath,
    Value<int>? rowid,
  }) {
    return BackupRecordsTableCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      accountsCount: accountsCount ?? this.accountsCount,
      wishesCount: wishesCount ?? this.wishesCount,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      note: note ?? this.note,
      filePath: filePath ?? this.filePath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (accountsCount.present) {
      map['accounts_count'] = Variable<int>(accountsCount.value);
    }
    if (wishesCount.present) {
      map['wishes_count'] = Variable<int>(wishesCount.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BackupRecordsTableCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('type: $type, ')
          ..write('accountsCount: $accountsCount, ')
          ..write('wishesCount: $wishesCount, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('note: $note, ')
          ..write('filePath: $filePath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UgcRecordsTableTable extends UgcRecordsTable
    with TableInfo<$UgcRecordsTableTable, UgcRecordEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UgcRecordsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<String> scheduleId = GeneratedColumn<String>(
    'schedule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemTypeMeta = const VerificationMeta(
    'itemType',
  );
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
    'item_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemNameMeta = const VerificationMeta(
    'itemName',
  );
  @override
  late final GeneratedColumn<String> itemName = GeneratedColumn<String>(
    'item_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rankTypeMeta = const VerificationMeta(
    'rankType',
  );
  @override
  late final GeneratedColumn<String> rankType = GeneratedColumn<String>(
    'rank_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeUtcMeta = const VerificationMeta(
    'timeUtc',
  );
  @override
  late final GeneratedColumn<DateTime> timeUtc = GeneratedColumn<DateTime>(
    'time_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalLocalTimeMeta = const VerificationMeta(
    'originalLocalTime',
  );
  @override
  late final GeneratedColumn<String> originalLocalTime =
      GeneratedColumn<String>(
        'original_local_time',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _opGachaTypeMeta = const VerificationMeta(
    'opGachaType',
  );
  @override
  late final GeneratedColumn<String> opGachaType = GeneratedColumn<String>(
    'op_gacha_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<int> timezone = GeneratedColumn<int>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _langMeta = const VerificationMeta('lang');
  @override
  late final GeneratedColumn<String> lang = GeneratedColumn<String>(
    'lang',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawExtensionsJsonMeta = const VerificationMeta(
    'rawExtensionsJson',
  );
  @override
  late final GeneratedColumn<String> rawExtensionsJson =
      GeneratedColumn<String>(
        'raw_extensions_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uid,
    scheduleId,
    itemType,
    itemId,
    itemName,
    rankType,
    timeUtc,
    originalLocalTime,
    opGachaType,
    timezone,
    lang,
    rawExtensionsJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ugc_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<UgcRecordEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scheduleIdMeta);
    }
    if (data.containsKey('item_type')) {
      context.handle(
        _itemTypeMeta,
        itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_itemTypeMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('item_name')) {
      context.handle(
        _itemNameMeta,
        itemName.isAcceptableOrUnknown(data['item_name']!, _itemNameMeta),
      );
    } else if (isInserting) {
      context.missing(_itemNameMeta);
    }
    if (data.containsKey('rank_type')) {
      context.handle(
        _rankTypeMeta,
        rankType.isAcceptableOrUnknown(data['rank_type']!, _rankTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_rankTypeMeta);
    }
    if (data.containsKey('time_utc')) {
      context.handle(
        _timeUtcMeta,
        timeUtc.isAcceptableOrUnknown(data['time_utc']!, _timeUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_timeUtcMeta);
    }
    if (data.containsKey('original_local_time')) {
      context.handle(
        _originalLocalTimeMeta,
        originalLocalTime.isAcceptableOrUnknown(
          data['original_local_time']!,
          _originalLocalTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalLocalTimeMeta);
    }
    if (data.containsKey('op_gacha_type')) {
      context.handle(
        _opGachaTypeMeta,
        opGachaType.isAcceptableOrUnknown(
          data['op_gacha_type']!,
          _opGachaTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_opGachaTypeMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('lang')) {
      context.handle(
        _langMeta,
        lang.isAcceptableOrUnknown(data['lang']!, _langMeta),
      );
    }
    if (data.containsKey('raw_extensions_json')) {
      context.handle(
        _rawExtensionsJsonMeta,
        rawExtensionsJson.isAcceptableOrUnknown(
          data['raw_extensions_json']!,
          _rawExtensionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UgcRecordEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UgcRecordEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_id'],
      )!,
      itemType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_type'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      itemName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_name'],
      )!,
      rankType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rank_type'],
      )!,
      timeUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}time_utc'],
      )!,
      originalLocalTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_local_time'],
      )!,
      opGachaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_gacha_type'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timezone'],
      )!,
      lang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang'],
      ),
      rawExtensionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_extensions_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UgcRecordsTableTable createAlias(String alias) {
    return $UgcRecordsTableTable(attachedDatabase, alias);
  }
}

class UgcRecordEntry extends DataClass implements Insertable<UgcRecordEntry> {
  final String id;
  final String uid;
  final String scheduleId;
  final String itemType;
  final String itemId;
  final String itemName;
  final String rankType;
  final DateTime timeUtc;
  final String originalLocalTime;
  final String opGachaType;
  final int timezone;
  final String? lang;
  final String? rawExtensionsJson;
  final DateTime createdAt;
  const UgcRecordEntry({
    required this.id,
    required this.uid,
    required this.scheduleId,
    required this.itemType,
    required this.itemId,
    required this.itemName,
    required this.rankType,
    required this.timeUtc,
    required this.originalLocalTime,
    required this.opGachaType,
    required this.timezone,
    this.lang,
    this.rawExtensionsJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['uid'] = Variable<String>(uid);
    map['schedule_id'] = Variable<String>(scheduleId);
    map['item_type'] = Variable<String>(itemType);
    map['item_id'] = Variable<String>(itemId);
    map['item_name'] = Variable<String>(itemName);
    map['rank_type'] = Variable<String>(rankType);
    map['time_utc'] = Variable<DateTime>(timeUtc);
    map['original_local_time'] = Variable<String>(originalLocalTime);
    map['op_gacha_type'] = Variable<String>(opGachaType);
    map['timezone'] = Variable<int>(timezone);
    if (!nullToAbsent || lang != null) {
      map['lang'] = Variable<String>(lang);
    }
    if (!nullToAbsent || rawExtensionsJson != null) {
      map['raw_extensions_json'] = Variable<String>(rawExtensionsJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UgcRecordsTableCompanion toCompanion(bool nullToAbsent) {
    return UgcRecordsTableCompanion(
      id: Value(id),
      uid: Value(uid),
      scheduleId: Value(scheduleId),
      itemType: Value(itemType),
      itemId: Value(itemId),
      itemName: Value(itemName),
      rankType: Value(rankType),
      timeUtc: Value(timeUtc),
      originalLocalTime: Value(originalLocalTime),
      opGachaType: Value(opGachaType),
      timezone: Value(timezone),
      lang: lang == null && nullToAbsent ? const Value.absent() : Value(lang),
      rawExtensionsJson: rawExtensionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(rawExtensionsJson),
      createdAt: Value(createdAt),
    );
  }

  factory UgcRecordEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UgcRecordEntry(
      id: serializer.fromJson<String>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      scheduleId: serializer.fromJson<String>(json['scheduleId']),
      itemType: serializer.fromJson<String>(json['itemType']),
      itemId: serializer.fromJson<String>(json['itemId']),
      itemName: serializer.fromJson<String>(json['itemName']),
      rankType: serializer.fromJson<String>(json['rankType']),
      timeUtc: serializer.fromJson<DateTime>(json['timeUtc']),
      originalLocalTime: serializer.fromJson<String>(json['originalLocalTime']),
      opGachaType: serializer.fromJson<String>(json['opGachaType']),
      timezone: serializer.fromJson<int>(json['timezone']),
      lang: serializer.fromJson<String?>(json['lang']),
      rawExtensionsJson: serializer.fromJson<String?>(
        json['rawExtensionsJson'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'uid': serializer.toJson<String>(uid),
      'scheduleId': serializer.toJson<String>(scheduleId),
      'itemType': serializer.toJson<String>(itemType),
      'itemId': serializer.toJson<String>(itemId),
      'itemName': serializer.toJson<String>(itemName),
      'rankType': serializer.toJson<String>(rankType),
      'timeUtc': serializer.toJson<DateTime>(timeUtc),
      'originalLocalTime': serializer.toJson<String>(originalLocalTime),
      'opGachaType': serializer.toJson<String>(opGachaType),
      'timezone': serializer.toJson<int>(timezone),
      'lang': serializer.toJson<String?>(lang),
      'rawExtensionsJson': serializer.toJson<String?>(rawExtensionsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UgcRecordEntry copyWith({
    String? id,
    String? uid,
    String? scheduleId,
    String? itemType,
    String? itemId,
    String? itemName,
    String? rankType,
    DateTime? timeUtc,
    String? originalLocalTime,
    String? opGachaType,
    int? timezone,
    Value<String?> lang = const Value.absent(),
    Value<String?> rawExtensionsJson = const Value.absent(),
    DateTime? createdAt,
  }) => UgcRecordEntry(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    scheduleId: scheduleId ?? this.scheduleId,
    itemType: itemType ?? this.itemType,
    itemId: itemId ?? this.itemId,
    itemName: itemName ?? this.itemName,
    rankType: rankType ?? this.rankType,
    timeUtc: timeUtc ?? this.timeUtc,
    originalLocalTime: originalLocalTime ?? this.originalLocalTime,
    opGachaType: opGachaType ?? this.opGachaType,
    timezone: timezone ?? this.timezone,
    lang: lang.present ? lang.value : this.lang,
    rawExtensionsJson: rawExtensionsJson.present
        ? rawExtensionsJson.value
        : this.rawExtensionsJson,
    createdAt: createdAt ?? this.createdAt,
  );
  UgcRecordEntry copyWithCompanion(UgcRecordsTableCompanion data) {
    return UgcRecordEntry(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      itemName: data.itemName.present ? data.itemName.value : this.itemName,
      rankType: data.rankType.present ? data.rankType.value : this.rankType,
      timeUtc: data.timeUtc.present ? data.timeUtc.value : this.timeUtc,
      originalLocalTime: data.originalLocalTime.present
          ? data.originalLocalTime.value
          : this.originalLocalTime,
      opGachaType: data.opGachaType.present
          ? data.opGachaType.value
          : this.opGachaType,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      lang: data.lang.present ? data.lang.value : this.lang,
      rawExtensionsJson: data.rawExtensionsJson.present
          ? data.rawExtensionsJson.value
          : this.rawExtensionsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UgcRecordEntry(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('itemType: $itemType, ')
          ..write('itemId: $itemId, ')
          ..write('itemName: $itemName, ')
          ..write('rankType: $rankType, ')
          ..write('timeUtc: $timeUtc, ')
          ..write('originalLocalTime: $originalLocalTime, ')
          ..write('opGachaType: $opGachaType, ')
          ..write('timezone: $timezone, ')
          ..write('lang: $lang, ')
          ..write('rawExtensionsJson: $rawExtensionsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uid,
    scheduleId,
    itemType,
    itemId,
    itemName,
    rankType,
    timeUtc,
    originalLocalTime,
    opGachaType,
    timezone,
    lang,
    rawExtensionsJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UgcRecordEntry &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.scheduleId == this.scheduleId &&
          other.itemType == this.itemType &&
          other.itemId == this.itemId &&
          other.itemName == this.itemName &&
          other.rankType == this.rankType &&
          other.timeUtc == this.timeUtc &&
          other.originalLocalTime == this.originalLocalTime &&
          other.opGachaType == this.opGachaType &&
          other.timezone == this.timezone &&
          other.lang == this.lang &&
          other.rawExtensionsJson == this.rawExtensionsJson &&
          other.createdAt == this.createdAt);
}

class UgcRecordsTableCompanion extends UpdateCompanion<UgcRecordEntry> {
  final Value<String> id;
  final Value<String> uid;
  final Value<String> scheduleId;
  final Value<String> itemType;
  final Value<String> itemId;
  final Value<String> itemName;
  final Value<String> rankType;
  final Value<DateTime> timeUtc;
  final Value<String> originalLocalTime;
  final Value<String> opGachaType;
  final Value<int> timezone;
  final Value<String?> lang;
  final Value<String?> rawExtensionsJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const UgcRecordsTableCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.itemType = const Value.absent(),
    this.itemId = const Value.absent(),
    this.itemName = const Value.absent(),
    this.rankType = const Value.absent(),
    this.timeUtc = const Value.absent(),
    this.originalLocalTime = const Value.absent(),
    this.opGachaType = const Value.absent(),
    this.timezone = const Value.absent(),
    this.lang = const Value.absent(),
    this.rawExtensionsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UgcRecordsTableCompanion.insert({
    required String id,
    required String uid,
    required String scheduleId,
    required String itemType,
    required String itemId,
    required String itemName,
    required String rankType,
    required DateTime timeUtc,
    required String originalLocalTime,
    required String opGachaType,
    required int timezone,
    this.lang = const Value.absent(),
    this.rawExtensionsJson = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       uid = Value(uid),
       scheduleId = Value(scheduleId),
       itemType = Value(itemType),
       itemId = Value(itemId),
       itemName = Value(itemName),
       rankType = Value(rankType),
       timeUtc = Value(timeUtc),
       originalLocalTime = Value(originalLocalTime),
       opGachaType = Value(opGachaType),
       timezone = Value(timezone),
       createdAt = Value(createdAt);
  static Insertable<UgcRecordEntry> custom({
    Expression<String>? id,
    Expression<String>? uid,
    Expression<String>? scheduleId,
    Expression<String>? itemType,
    Expression<String>? itemId,
    Expression<String>? itemName,
    Expression<String>? rankType,
    Expression<DateTime>? timeUtc,
    Expression<String>? originalLocalTime,
    Expression<String>? opGachaType,
    Expression<int>? timezone,
    Expression<String>? lang,
    Expression<String>? rawExtensionsJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (itemType != null) 'item_type': itemType,
      if (itemId != null) 'item_id': itemId,
      if (itemName != null) 'item_name': itemName,
      if (rankType != null) 'rank_type': rankType,
      if (timeUtc != null) 'time_utc': timeUtc,
      if (originalLocalTime != null) 'original_local_time': originalLocalTime,
      if (opGachaType != null) 'op_gacha_type': opGachaType,
      if (timezone != null) 'timezone': timezone,
      if (lang != null) 'lang': lang,
      if (rawExtensionsJson != null) 'raw_extensions_json': rawExtensionsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UgcRecordsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? uid,
    Value<String>? scheduleId,
    Value<String>? itemType,
    Value<String>? itemId,
    Value<String>? itemName,
    Value<String>? rankType,
    Value<DateTime>? timeUtc,
    Value<String>? originalLocalTime,
    Value<String>? opGachaType,
    Value<int>? timezone,
    Value<String?>? lang,
    Value<String?>? rawExtensionsJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return UgcRecordsTableCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      scheduleId: scheduleId ?? this.scheduleId,
      itemType: itemType ?? this.itemType,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      rankType: rankType ?? this.rankType,
      timeUtc: timeUtc ?? this.timeUtc,
      originalLocalTime: originalLocalTime ?? this.originalLocalTime,
      opGachaType: opGachaType ?? this.opGachaType,
      timezone: timezone ?? this.timezone,
      lang: lang ?? this.lang,
      rawExtensionsJson: rawExtensionsJson ?? this.rawExtensionsJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<String>(scheduleId.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (itemName.present) {
      map['item_name'] = Variable<String>(itemName.value);
    }
    if (rankType.present) {
      map['rank_type'] = Variable<String>(rankType.value);
    }
    if (timeUtc.present) {
      map['time_utc'] = Variable<DateTime>(timeUtc.value);
    }
    if (originalLocalTime.present) {
      map['original_local_time'] = Variable<String>(originalLocalTime.value);
    }
    if (opGachaType.present) {
      map['op_gacha_type'] = Variable<String>(opGachaType.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<int>(timezone.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(lang.value);
    }
    if (rawExtensionsJson.present) {
      map['raw_extensions_json'] = Variable<String>(rawExtensionsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UgcRecordsTableCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('itemType: $itemType, ')
          ..write('itemId: $itemId, ')
          ..write('itemName: $itemName, ')
          ..write('rankType: $rankType, ')
          ..write('timeUtc: $timeUtc, ')
          ..write('originalLocalTime: $originalLocalTime, ')
          ..write('opGachaType: $opGachaType, ')
          ..write('timezone: $timezone, ')
          ..write('lang: $lang, ')
          ..write('rawExtensionsJson: $rawExtensionsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeaponFateStatesTableTable extends WeaponFateStatesTable
    with TableInfo<$WeaponFateStatesTableTable, WeaponFateStateEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeaponFateStatesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _bannerIdMeta = const VerificationMeta(
    'bannerId',
  );
  @override
  late final GeneratedColumn<String> bannerId = GeneratedColumn<String>(
    'banner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatePointsMeta = const VerificationMeta(
    'fatePoints',
  );
  @override
  late final GeneratedColumn<int> fatePoints = GeneratedColumn<int>(
    'fate_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedWeaponItemIdMeta =
      const VerificationMeta('selectedWeaponItemId');
  @override
  late final GeneratedColumn<String> selectedWeaponItemId =
      GeneratedColumn<String>(
        'selected_weapon_item_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    bannerId,
    fatePoints,
    selectedWeaponItemId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weapon_fate_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeaponFateStateEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('banner_id')) {
      context.handle(
        _bannerIdMeta,
        bannerId.isAcceptableOrUnknown(data['banner_id']!, _bannerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bannerIdMeta);
    }
    if (data.containsKey('fate_points')) {
      context.handle(
        _fatePointsMeta,
        fatePoints.isAcceptableOrUnknown(data['fate_points']!, _fatePointsMeta),
      );
    } else if (isInserting) {
      context.missing(_fatePointsMeta);
    }
    if (data.containsKey('selected_weapon_item_id')) {
      context.handle(
        _selectedWeaponItemIdMeta,
        selectedWeaponItemId.isAcceptableOrUnknown(
          data['selected_weapon_item_id']!,
          _selectedWeaponItemIdMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, bannerId};
  @override
  WeaponFateStateEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeaponFateStateEntry(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      bannerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_id'],
      )!,
      fatePoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fate_points'],
      )!,
      selectedWeaponItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_weapon_item_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WeaponFateStatesTableTable createAlias(String alias) {
    return $WeaponFateStatesTableTable(attachedDatabase, alias);
  }
}

class WeaponFateStateEntry extends DataClass
    implements Insertable<WeaponFateStateEntry> {
  final String accountId;
  final String bannerId;
  final int fatePoints;
  final String? selectedWeaponItemId;
  final DateTime updatedAt;
  const WeaponFateStateEntry({
    required this.accountId,
    required this.bannerId,
    required this.fatePoints,
    this.selectedWeaponItemId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['banner_id'] = Variable<String>(bannerId);
    map['fate_points'] = Variable<int>(fatePoints);
    if (!nullToAbsent || selectedWeaponItemId != null) {
      map['selected_weapon_item_id'] = Variable<String>(selectedWeaponItemId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WeaponFateStatesTableCompanion toCompanion(bool nullToAbsent) {
    return WeaponFateStatesTableCompanion(
      accountId: Value(accountId),
      bannerId: Value(bannerId),
      fatePoints: Value(fatePoints),
      selectedWeaponItemId: selectedWeaponItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedWeaponItemId),
      updatedAt: Value(updatedAt),
    );
  }

  factory WeaponFateStateEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeaponFateStateEntry(
      accountId: serializer.fromJson<String>(json['accountId']),
      bannerId: serializer.fromJson<String>(json['bannerId']),
      fatePoints: serializer.fromJson<int>(json['fatePoints']),
      selectedWeaponItemId: serializer.fromJson<String?>(
        json['selectedWeaponItemId'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'bannerId': serializer.toJson<String>(bannerId),
      'fatePoints': serializer.toJson<int>(fatePoints),
      'selectedWeaponItemId': serializer.toJson<String?>(selectedWeaponItemId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WeaponFateStateEntry copyWith({
    String? accountId,
    String? bannerId,
    int? fatePoints,
    Value<String?> selectedWeaponItemId = const Value.absent(),
    DateTime? updatedAt,
  }) => WeaponFateStateEntry(
    accountId: accountId ?? this.accountId,
    bannerId: bannerId ?? this.bannerId,
    fatePoints: fatePoints ?? this.fatePoints,
    selectedWeaponItemId: selectedWeaponItemId.present
        ? selectedWeaponItemId.value
        : this.selectedWeaponItemId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WeaponFateStateEntry copyWithCompanion(WeaponFateStatesTableCompanion data) {
    return WeaponFateStateEntry(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      bannerId: data.bannerId.present ? data.bannerId.value : this.bannerId,
      fatePoints: data.fatePoints.present
          ? data.fatePoints.value
          : this.fatePoints,
      selectedWeaponItemId: data.selectedWeaponItemId.present
          ? data.selectedWeaponItemId.value
          : this.selectedWeaponItemId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeaponFateStateEntry(')
          ..write('accountId: $accountId, ')
          ..write('bannerId: $bannerId, ')
          ..write('fatePoints: $fatePoints, ')
          ..write('selectedWeaponItemId: $selectedWeaponItemId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    accountId,
    bannerId,
    fatePoints,
    selectedWeaponItemId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeaponFateStateEntry &&
          other.accountId == this.accountId &&
          other.bannerId == this.bannerId &&
          other.fatePoints == this.fatePoints &&
          other.selectedWeaponItemId == this.selectedWeaponItemId &&
          other.updatedAt == this.updatedAt);
}

class WeaponFateStatesTableCompanion
    extends UpdateCompanion<WeaponFateStateEntry> {
  final Value<String> accountId;
  final Value<String> bannerId;
  final Value<int> fatePoints;
  final Value<String?> selectedWeaponItemId;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WeaponFateStatesTableCompanion({
    this.accountId = const Value.absent(),
    this.bannerId = const Value.absent(),
    this.fatePoints = const Value.absent(),
    this.selectedWeaponItemId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeaponFateStatesTableCompanion.insert({
    required String accountId,
    required String bannerId,
    required int fatePoints,
    this.selectedWeaponItemId = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       bannerId = Value(bannerId),
       fatePoints = Value(fatePoints),
       updatedAt = Value(updatedAt);
  static Insertable<WeaponFateStateEntry> custom({
    Expression<String>? accountId,
    Expression<String>? bannerId,
    Expression<int>? fatePoints,
    Expression<String>? selectedWeaponItemId,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (bannerId != null) 'banner_id': bannerId,
      if (fatePoints != null) 'fate_points': fatePoints,
      if (selectedWeaponItemId != null)
        'selected_weapon_item_id': selectedWeaponItemId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeaponFateStatesTableCompanion copyWith({
    Value<String>? accountId,
    Value<String>? bannerId,
    Value<int>? fatePoints,
    Value<String?>? selectedWeaponItemId,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WeaponFateStatesTableCompanion(
      accountId: accountId ?? this.accountId,
      bannerId: bannerId ?? this.bannerId,
      fatePoints: fatePoints ?? this.fatePoints,
      selectedWeaponItemId: selectedWeaponItemId ?? this.selectedWeaponItemId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (bannerId.present) {
      map['banner_id'] = Variable<String>(bannerId.value);
    }
    if (fatePoints.present) {
      map['fate_points'] = Variable<int>(fatePoints.value);
    }
    if (selectedWeaponItemId.present) {
      map['selected_weapon_item_id'] = Variable<String>(
        selectedWeaponItemId.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeaponFateStatesTableCompanion(')
          ..write('accountId: $accountId, ')
          ..write('bannerId: $bannerId, ')
          ..write('fatePoints: $fatePoints, ')
          ..write('selectedWeaponItemId: $selectedWeaponItemId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WishSyncCheckpointsTableTable extends WishSyncCheckpointsTable
    with TableInfo<$WishSyncCheckpointsTableTable, WishSyncCheckpointEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WishSyncCheckpointsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _gachaTypeMeta = const VerificationMeta(
    'gachaType',
  );
  @override
  late final GeneratedColumn<String> gachaType = GeneratedColumn<String>(
    'gacha_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anchorWishIdMeta = const VerificationMeta(
    'anchorWishId',
  );
  @override
  late final GeneratedColumn<String> anchorWishId = GeneratedColumn<String>(
    'anchor_wish_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anchorWishTimeMeta = const VerificationMeta(
    'anchorWishTime',
  );
  @override
  late final GeneratedColumn<DateTime> anchorWishTime =
      GeneratedColumn<DateTime>(
        'anchor_wish_time',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _oldestRemoteWishIdMeta =
      const VerificationMeta('oldestRemoteWishId');
  @override
  late final GeneratedColumn<String> oldestRemoteWishId =
      GeneratedColumn<String>(
        'oldest_remote_wish_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _oldestRemoteWishTimeMeta =
      const VerificationMeta('oldestRemoteWishTime');
  @override
  late final GeneratedColumn<DateTime> oldestRemoteWishTime =
      GeneratedColumn<DateTime>(
        'oldest_remote_wish_time',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastSuccessfulSyncAtMeta =
      const VerificationMeta('lastSuccessfulSyncAt');
  @override
  late final GeneratedColumn<DateTime> lastSuccessfulSyncAt =
      GeneratedColumn<DateTime>(
        'last_successful_sync_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastFullScanAtMeta = const VerificationMeta(
    'lastFullScanAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastFullScanAt =
      GeneratedColumn<DateTime>(
        'last_full_scan_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _remoteWindowExhaustedMeta =
      const VerificationMeta('remoteWindowExhausted');
  @override
  late final GeneratedColumn<bool> remoteWindowExhausted =
      GeneratedColumn<bool>(
        'remote_window_exhausted',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("remote_window_exhausted" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _knownRemoteCountMeta = const VerificationMeta(
    'knownRemoteCount',
  );
  @override
  late final GeneratedColumn<int> knownRemoteCount = GeneratedColumn<int>(
    'known_remote_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _manifestDigestMeta = const VerificationMeta(
    'manifestDigest',
  );
  @override
  late final GeneratedColumn<String> manifestDigest = GeneratedColumn<String>(
    'manifest_digest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incrementalRunsMeta = const VerificationMeta(
    'incrementalRuns',
  );
  @override
  late final GeneratedColumn<int> incrementalRuns = GeneratedColumn<int>(
    'incremental_runs',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unresolvedGapDigestMeta =
      const VerificationMeta('unresolvedGapDigest');
  @override
  late final GeneratedColumn<String> unresolvedGapDigest =
      GeneratedColumn<String>(
        'unresolved_gap_digest',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _unresolvedGapCountMeta =
      const VerificationMeta('unresolvedGapCount');
  @override
  late final GeneratedColumn<int> unresolvedGapCount = GeneratedColumn<int>(
    'unresolved_gap_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    gachaType,
    anchorWishId,
    anchorWishTime,
    oldestRemoteWishId,
    oldestRemoteWishTime,
    lastSuccessfulSyncAt,
    lastFullScanAt,
    remoteWindowExhausted,
    knownRemoteCount,
    manifestDigest,
    incrementalRuns,
    unresolvedGapDigest,
    unresolvedGapCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wish_sync_checkpoints';
  @override
  VerificationContext validateIntegrity(
    Insertable<WishSyncCheckpointEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('gacha_type')) {
      context.handle(
        _gachaTypeMeta,
        gachaType.isAcceptableOrUnknown(data['gacha_type']!, _gachaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_gachaTypeMeta);
    }
    if (data.containsKey('anchor_wish_id')) {
      context.handle(
        _anchorWishIdMeta,
        anchorWishId.isAcceptableOrUnknown(
          data['anchor_wish_id']!,
          _anchorWishIdMeta,
        ),
      );
    }
    if (data.containsKey('anchor_wish_time')) {
      context.handle(
        _anchorWishTimeMeta,
        anchorWishTime.isAcceptableOrUnknown(
          data['anchor_wish_time']!,
          _anchorWishTimeMeta,
        ),
      );
    }
    if (data.containsKey('oldest_remote_wish_id')) {
      context.handle(
        _oldestRemoteWishIdMeta,
        oldestRemoteWishId.isAcceptableOrUnknown(
          data['oldest_remote_wish_id']!,
          _oldestRemoteWishIdMeta,
        ),
      );
    }
    if (data.containsKey('oldest_remote_wish_time')) {
      context.handle(
        _oldestRemoteWishTimeMeta,
        oldestRemoteWishTime.isAcceptableOrUnknown(
          data['oldest_remote_wish_time']!,
          _oldestRemoteWishTimeMeta,
        ),
      );
    }
    if (data.containsKey('last_successful_sync_at')) {
      context.handle(
        _lastSuccessfulSyncAtMeta,
        lastSuccessfulSyncAt.isAcceptableOrUnknown(
          data['last_successful_sync_at']!,
          _lastSuccessfulSyncAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSuccessfulSyncAtMeta);
    }
    if (data.containsKey('last_full_scan_at')) {
      context.handle(
        _lastFullScanAtMeta,
        lastFullScanAt.isAcceptableOrUnknown(
          data['last_full_scan_at']!,
          _lastFullScanAtMeta,
        ),
      );
    }
    if (data.containsKey('remote_window_exhausted')) {
      context.handle(
        _remoteWindowExhaustedMeta,
        remoteWindowExhausted.isAcceptableOrUnknown(
          data['remote_window_exhausted']!,
          _remoteWindowExhaustedMeta,
        ),
      );
    }
    if (data.containsKey('known_remote_count')) {
      context.handle(
        _knownRemoteCountMeta,
        knownRemoteCount.isAcceptableOrUnknown(
          data['known_remote_count']!,
          _knownRemoteCountMeta,
        ),
      );
    }
    if (data.containsKey('manifest_digest')) {
      context.handle(
        _manifestDigestMeta,
        manifestDigest.isAcceptableOrUnknown(
          data['manifest_digest']!,
          _manifestDigestMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_manifestDigestMeta);
    }
    if (data.containsKey('incremental_runs')) {
      context.handle(
        _incrementalRunsMeta,
        incrementalRuns.isAcceptableOrUnknown(
          data['incremental_runs']!,
          _incrementalRunsMeta,
        ),
      );
    }
    if (data.containsKey('unresolved_gap_digest')) {
      context.handle(
        _unresolvedGapDigestMeta,
        unresolvedGapDigest.isAcceptableOrUnknown(
          data['unresolved_gap_digest']!,
          _unresolvedGapDigestMeta,
        ),
      );
    }
    if (data.containsKey('unresolved_gap_count')) {
      context.handle(
        _unresolvedGapCountMeta,
        unresolvedGapCount.isAcceptableOrUnknown(
          data['unresolved_gap_count']!,
          _unresolvedGapCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, gachaType};
  @override
  WishSyncCheckpointEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WishSyncCheckpointEntry(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      gachaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gacha_type'],
      )!,
      anchorWishId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_wish_id'],
      ),
      anchorWishTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}anchor_wish_time'],
      ),
      oldestRemoteWishId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oldest_remote_wish_id'],
      ),
      oldestRemoteWishTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}oldest_remote_wish_time'],
      ),
      lastSuccessfulSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_successful_sync_at'],
      )!,
      lastFullScanAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_full_scan_at'],
      ),
      remoteWindowExhausted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}remote_window_exhausted'],
      )!,
      knownRemoteCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}known_remote_count'],
      )!,
      manifestDigest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manifest_digest'],
      )!,
      incrementalRuns: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}incremental_runs'],
      )!,
      unresolvedGapDigest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unresolved_gap_digest'],
      ),
      unresolvedGapCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unresolved_gap_count'],
      )!,
    );
  }

  @override
  $WishSyncCheckpointsTableTable createAlias(String alias) {
    return $WishSyncCheckpointsTableTable(attachedDatabase, alias);
  }
}

class WishSyncCheckpointEntry extends DataClass
    implements Insertable<WishSyncCheckpointEntry> {
  final String accountId;
  final String gachaType;

  /// Newest remote wish observed after the last successful sync.
  final String? anchorWishId;
  final DateTime? anchorWishTime;

  /// Oldest record returned when the remote window was last exhausted.
  final String? oldestRemoteWishId;
  final DateTime? oldestRemoteWishTime;
  final DateTime lastSuccessfulSyncAt;
  final DateTime? lastFullScanAt;
  final bool remoteWindowExhausted;
  final int knownRemoteCount;
  final String manifestDigest;
  final int incrementalRuns;

  /// Digest of gaps proven unavailable after the last complete remote scan.
  /// Matching gaps remain visible to the user without forcing a full scan on
  /// every launch; any change invalidates the fast path.
  final String? unresolvedGapDigest;
  final int unresolvedGapCount;
  const WishSyncCheckpointEntry({
    required this.accountId,
    required this.gachaType,
    this.anchorWishId,
    this.anchorWishTime,
    this.oldestRemoteWishId,
    this.oldestRemoteWishTime,
    required this.lastSuccessfulSyncAt,
    this.lastFullScanAt,
    required this.remoteWindowExhausted,
    required this.knownRemoteCount,
    required this.manifestDigest,
    required this.incrementalRuns,
    this.unresolvedGapDigest,
    required this.unresolvedGapCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['gacha_type'] = Variable<String>(gachaType);
    if (!nullToAbsent || anchorWishId != null) {
      map['anchor_wish_id'] = Variable<String>(anchorWishId);
    }
    if (!nullToAbsent || anchorWishTime != null) {
      map['anchor_wish_time'] = Variable<DateTime>(anchorWishTime);
    }
    if (!nullToAbsent || oldestRemoteWishId != null) {
      map['oldest_remote_wish_id'] = Variable<String>(oldestRemoteWishId);
    }
    if (!nullToAbsent || oldestRemoteWishTime != null) {
      map['oldest_remote_wish_time'] = Variable<DateTime>(oldestRemoteWishTime);
    }
    map['last_successful_sync_at'] = Variable<DateTime>(lastSuccessfulSyncAt);
    if (!nullToAbsent || lastFullScanAt != null) {
      map['last_full_scan_at'] = Variable<DateTime>(lastFullScanAt);
    }
    map['remote_window_exhausted'] = Variable<bool>(remoteWindowExhausted);
    map['known_remote_count'] = Variable<int>(knownRemoteCount);
    map['manifest_digest'] = Variable<String>(manifestDigest);
    map['incremental_runs'] = Variable<int>(incrementalRuns);
    if (!nullToAbsent || unresolvedGapDigest != null) {
      map['unresolved_gap_digest'] = Variable<String>(unresolvedGapDigest);
    }
    map['unresolved_gap_count'] = Variable<int>(unresolvedGapCount);
    return map;
  }

  WishSyncCheckpointsTableCompanion toCompanion(bool nullToAbsent) {
    return WishSyncCheckpointsTableCompanion(
      accountId: Value(accountId),
      gachaType: Value(gachaType),
      anchorWishId: anchorWishId == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorWishId),
      anchorWishTime: anchorWishTime == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorWishTime),
      oldestRemoteWishId: oldestRemoteWishId == null && nullToAbsent
          ? const Value.absent()
          : Value(oldestRemoteWishId),
      oldestRemoteWishTime: oldestRemoteWishTime == null && nullToAbsent
          ? const Value.absent()
          : Value(oldestRemoteWishTime),
      lastSuccessfulSyncAt: Value(lastSuccessfulSyncAt),
      lastFullScanAt: lastFullScanAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFullScanAt),
      remoteWindowExhausted: Value(remoteWindowExhausted),
      knownRemoteCount: Value(knownRemoteCount),
      manifestDigest: Value(manifestDigest),
      incrementalRuns: Value(incrementalRuns),
      unresolvedGapDigest: unresolvedGapDigest == null && nullToAbsent
          ? const Value.absent()
          : Value(unresolvedGapDigest),
      unresolvedGapCount: Value(unresolvedGapCount),
    );
  }

  factory WishSyncCheckpointEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WishSyncCheckpointEntry(
      accountId: serializer.fromJson<String>(json['accountId']),
      gachaType: serializer.fromJson<String>(json['gachaType']),
      anchorWishId: serializer.fromJson<String?>(json['anchorWishId']),
      anchorWishTime: serializer.fromJson<DateTime?>(json['anchorWishTime']),
      oldestRemoteWishId: serializer.fromJson<String?>(
        json['oldestRemoteWishId'],
      ),
      oldestRemoteWishTime: serializer.fromJson<DateTime?>(
        json['oldestRemoteWishTime'],
      ),
      lastSuccessfulSyncAt: serializer.fromJson<DateTime>(
        json['lastSuccessfulSyncAt'],
      ),
      lastFullScanAt: serializer.fromJson<DateTime?>(json['lastFullScanAt']),
      remoteWindowExhausted: serializer.fromJson<bool>(
        json['remoteWindowExhausted'],
      ),
      knownRemoteCount: serializer.fromJson<int>(json['knownRemoteCount']),
      manifestDigest: serializer.fromJson<String>(json['manifestDigest']),
      incrementalRuns: serializer.fromJson<int>(json['incrementalRuns']),
      unresolvedGapDigest: serializer.fromJson<String?>(
        json['unresolvedGapDigest'],
      ),
      unresolvedGapCount: serializer.fromJson<int>(json['unresolvedGapCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'gachaType': serializer.toJson<String>(gachaType),
      'anchorWishId': serializer.toJson<String?>(anchorWishId),
      'anchorWishTime': serializer.toJson<DateTime?>(anchorWishTime),
      'oldestRemoteWishId': serializer.toJson<String?>(oldestRemoteWishId),
      'oldestRemoteWishTime': serializer.toJson<DateTime?>(
        oldestRemoteWishTime,
      ),
      'lastSuccessfulSyncAt': serializer.toJson<DateTime>(lastSuccessfulSyncAt),
      'lastFullScanAt': serializer.toJson<DateTime?>(lastFullScanAt),
      'remoteWindowExhausted': serializer.toJson<bool>(remoteWindowExhausted),
      'knownRemoteCount': serializer.toJson<int>(knownRemoteCount),
      'manifestDigest': serializer.toJson<String>(manifestDigest),
      'incrementalRuns': serializer.toJson<int>(incrementalRuns),
      'unresolvedGapDigest': serializer.toJson<String?>(unresolvedGapDigest),
      'unresolvedGapCount': serializer.toJson<int>(unresolvedGapCount),
    };
  }

  WishSyncCheckpointEntry copyWith({
    String? accountId,
    String? gachaType,
    Value<String?> anchorWishId = const Value.absent(),
    Value<DateTime?> anchorWishTime = const Value.absent(),
    Value<String?> oldestRemoteWishId = const Value.absent(),
    Value<DateTime?> oldestRemoteWishTime = const Value.absent(),
    DateTime? lastSuccessfulSyncAt,
    Value<DateTime?> lastFullScanAt = const Value.absent(),
    bool? remoteWindowExhausted,
    int? knownRemoteCount,
    String? manifestDigest,
    int? incrementalRuns,
    Value<String?> unresolvedGapDigest = const Value.absent(),
    int? unresolvedGapCount,
  }) => WishSyncCheckpointEntry(
    accountId: accountId ?? this.accountId,
    gachaType: gachaType ?? this.gachaType,
    anchorWishId: anchorWishId.present ? anchorWishId.value : this.anchorWishId,
    anchorWishTime: anchorWishTime.present
        ? anchorWishTime.value
        : this.anchorWishTime,
    oldestRemoteWishId: oldestRemoteWishId.present
        ? oldestRemoteWishId.value
        : this.oldestRemoteWishId,
    oldestRemoteWishTime: oldestRemoteWishTime.present
        ? oldestRemoteWishTime.value
        : this.oldestRemoteWishTime,
    lastSuccessfulSyncAt: lastSuccessfulSyncAt ?? this.lastSuccessfulSyncAt,
    lastFullScanAt: lastFullScanAt.present
        ? lastFullScanAt.value
        : this.lastFullScanAt,
    remoteWindowExhausted: remoteWindowExhausted ?? this.remoteWindowExhausted,
    knownRemoteCount: knownRemoteCount ?? this.knownRemoteCount,
    manifestDigest: manifestDigest ?? this.manifestDigest,
    incrementalRuns: incrementalRuns ?? this.incrementalRuns,
    unresolvedGapDigest: unresolvedGapDigest.present
        ? unresolvedGapDigest.value
        : this.unresolvedGapDigest,
    unresolvedGapCount: unresolvedGapCount ?? this.unresolvedGapCount,
  );
  WishSyncCheckpointEntry copyWithCompanion(
    WishSyncCheckpointsTableCompanion data,
  ) {
    return WishSyncCheckpointEntry(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      gachaType: data.gachaType.present ? data.gachaType.value : this.gachaType,
      anchorWishId: data.anchorWishId.present
          ? data.anchorWishId.value
          : this.anchorWishId,
      anchorWishTime: data.anchorWishTime.present
          ? data.anchorWishTime.value
          : this.anchorWishTime,
      oldestRemoteWishId: data.oldestRemoteWishId.present
          ? data.oldestRemoteWishId.value
          : this.oldestRemoteWishId,
      oldestRemoteWishTime: data.oldestRemoteWishTime.present
          ? data.oldestRemoteWishTime.value
          : this.oldestRemoteWishTime,
      lastSuccessfulSyncAt: data.lastSuccessfulSyncAt.present
          ? data.lastSuccessfulSyncAt.value
          : this.lastSuccessfulSyncAt,
      lastFullScanAt: data.lastFullScanAt.present
          ? data.lastFullScanAt.value
          : this.lastFullScanAt,
      remoteWindowExhausted: data.remoteWindowExhausted.present
          ? data.remoteWindowExhausted.value
          : this.remoteWindowExhausted,
      knownRemoteCount: data.knownRemoteCount.present
          ? data.knownRemoteCount.value
          : this.knownRemoteCount,
      manifestDigest: data.manifestDigest.present
          ? data.manifestDigest.value
          : this.manifestDigest,
      incrementalRuns: data.incrementalRuns.present
          ? data.incrementalRuns.value
          : this.incrementalRuns,
      unresolvedGapDigest: data.unresolvedGapDigest.present
          ? data.unresolvedGapDigest.value
          : this.unresolvedGapDigest,
      unresolvedGapCount: data.unresolvedGapCount.present
          ? data.unresolvedGapCount.value
          : this.unresolvedGapCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WishSyncCheckpointEntry(')
          ..write('accountId: $accountId, ')
          ..write('gachaType: $gachaType, ')
          ..write('anchorWishId: $anchorWishId, ')
          ..write('anchorWishTime: $anchorWishTime, ')
          ..write('oldestRemoteWishId: $oldestRemoteWishId, ')
          ..write('oldestRemoteWishTime: $oldestRemoteWishTime, ')
          ..write('lastSuccessfulSyncAt: $lastSuccessfulSyncAt, ')
          ..write('lastFullScanAt: $lastFullScanAt, ')
          ..write('remoteWindowExhausted: $remoteWindowExhausted, ')
          ..write('knownRemoteCount: $knownRemoteCount, ')
          ..write('manifestDigest: $manifestDigest, ')
          ..write('incrementalRuns: $incrementalRuns, ')
          ..write('unresolvedGapDigest: $unresolvedGapDigest, ')
          ..write('unresolvedGapCount: $unresolvedGapCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    accountId,
    gachaType,
    anchorWishId,
    anchorWishTime,
    oldestRemoteWishId,
    oldestRemoteWishTime,
    lastSuccessfulSyncAt,
    lastFullScanAt,
    remoteWindowExhausted,
    knownRemoteCount,
    manifestDigest,
    incrementalRuns,
    unresolvedGapDigest,
    unresolvedGapCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WishSyncCheckpointEntry &&
          other.accountId == this.accountId &&
          other.gachaType == this.gachaType &&
          other.anchorWishId == this.anchorWishId &&
          other.anchorWishTime == this.anchorWishTime &&
          other.oldestRemoteWishId == this.oldestRemoteWishId &&
          other.oldestRemoteWishTime == this.oldestRemoteWishTime &&
          other.lastSuccessfulSyncAt == this.lastSuccessfulSyncAt &&
          other.lastFullScanAt == this.lastFullScanAt &&
          other.remoteWindowExhausted == this.remoteWindowExhausted &&
          other.knownRemoteCount == this.knownRemoteCount &&
          other.manifestDigest == this.manifestDigest &&
          other.incrementalRuns == this.incrementalRuns &&
          other.unresolvedGapDigest == this.unresolvedGapDigest &&
          other.unresolvedGapCount == this.unresolvedGapCount);
}

class WishSyncCheckpointsTableCompanion
    extends UpdateCompanion<WishSyncCheckpointEntry> {
  final Value<String> accountId;
  final Value<String> gachaType;
  final Value<String?> anchorWishId;
  final Value<DateTime?> anchorWishTime;
  final Value<String?> oldestRemoteWishId;
  final Value<DateTime?> oldestRemoteWishTime;
  final Value<DateTime> lastSuccessfulSyncAt;
  final Value<DateTime?> lastFullScanAt;
  final Value<bool> remoteWindowExhausted;
  final Value<int> knownRemoteCount;
  final Value<String> manifestDigest;
  final Value<int> incrementalRuns;
  final Value<String?> unresolvedGapDigest;
  final Value<int> unresolvedGapCount;
  final Value<int> rowid;
  const WishSyncCheckpointsTableCompanion({
    this.accountId = const Value.absent(),
    this.gachaType = const Value.absent(),
    this.anchorWishId = const Value.absent(),
    this.anchorWishTime = const Value.absent(),
    this.oldestRemoteWishId = const Value.absent(),
    this.oldestRemoteWishTime = const Value.absent(),
    this.lastSuccessfulSyncAt = const Value.absent(),
    this.lastFullScanAt = const Value.absent(),
    this.remoteWindowExhausted = const Value.absent(),
    this.knownRemoteCount = const Value.absent(),
    this.manifestDigest = const Value.absent(),
    this.incrementalRuns = const Value.absent(),
    this.unresolvedGapDigest = const Value.absent(),
    this.unresolvedGapCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WishSyncCheckpointsTableCompanion.insert({
    required String accountId,
    required String gachaType,
    this.anchorWishId = const Value.absent(),
    this.anchorWishTime = const Value.absent(),
    this.oldestRemoteWishId = const Value.absent(),
    this.oldestRemoteWishTime = const Value.absent(),
    required DateTime lastSuccessfulSyncAt,
    this.lastFullScanAt = const Value.absent(),
    this.remoteWindowExhausted = const Value.absent(),
    this.knownRemoteCount = const Value.absent(),
    required String manifestDigest,
    this.incrementalRuns = const Value.absent(),
    this.unresolvedGapDigest = const Value.absent(),
    this.unresolvedGapCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       gachaType = Value(gachaType),
       lastSuccessfulSyncAt = Value(lastSuccessfulSyncAt),
       manifestDigest = Value(manifestDigest);
  static Insertable<WishSyncCheckpointEntry> custom({
    Expression<String>? accountId,
    Expression<String>? gachaType,
    Expression<String>? anchorWishId,
    Expression<DateTime>? anchorWishTime,
    Expression<String>? oldestRemoteWishId,
    Expression<DateTime>? oldestRemoteWishTime,
    Expression<DateTime>? lastSuccessfulSyncAt,
    Expression<DateTime>? lastFullScanAt,
    Expression<bool>? remoteWindowExhausted,
    Expression<int>? knownRemoteCount,
    Expression<String>? manifestDigest,
    Expression<int>? incrementalRuns,
    Expression<String>? unresolvedGapDigest,
    Expression<int>? unresolvedGapCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (gachaType != null) 'gacha_type': gachaType,
      if (anchorWishId != null) 'anchor_wish_id': anchorWishId,
      if (anchorWishTime != null) 'anchor_wish_time': anchorWishTime,
      if (oldestRemoteWishId != null)
        'oldest_remote_wish_id': oldestRemoteWishId,
      if (oldestRemoteWishTime != null)
        'oldest_remote_wish_time': oldestRemoteWishTime,
      if (lastSuccessfulSyncAt != null)
        'last_successful_sync_at': lastSuccessfulSyncAt,
      if (lastFullScanAt != null) 'last_full_scan_at': lastFullScanAt,
      if (remoteWindowExhausted != null)
        'remote_window_exhausted': remoteWindowExhausted,
      if (knownRemoteCount != null) 'known_remote_count': knownRemoteCount,
      if (manifestDigest != null) 'manifest_digest': manifestDigest,
      if (incrementalRuns != null) 'incremental_runs': incrementalRuns,
      if (unresolvedGapDigest != null)
        'unresolved_gap_digest': unresolvedGapDigest,
      if (unresolvedGapCount != null)
        'unresolved_gap_count': unresolvedGapCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WishSyncCheckpointsTableCompanion copyWith({
    Value<String>? accountId,
    Value<String>? gachaType,
    Value<String?>? anchorWishId,
    Value<DateTime?>? anchorWishTime,
    Value<String?>? oldestRemoteWishId,
    Value<DateTime?>? oldestRemoteWishTime,
    Value<DateTime>? lastSuccessfulSyncAt,
    Value<DateTime?>? lastFullScanAt,
    Value<bool>? remoteWindowExhausted,
    Value<int>? knownRemoteCount,
    Value<String>? manifestDigest,
    Value<int>? incrementalRuns,
    Value<String?>? unresolvedGapDigest,
    Value<int>? unresolvedGapCount,
    Value<int>? rowid,
  }) {
    return WishSyncCheckpointsTableCompanion(
      accountId: accountId ?? this.accountId,
      gachaType: gachaType ?? this.gachaType,
      anchorWishId: anchorWishId ?? this.anchorWishId,
      anchorWishTime: anchorWishTime ?? this.anchorWishTime,
      oldestRemoteWishId: oldestRemoteWishId ?? this.oldestRemoteWishId,
      oldestRemoteWishTime: oldestRemoteWishTime ?? this.oldestRemoteWishTime,
      lastSuccessfulSyncAt: lastSuccessfulSyncAt ?? this.lastSuccessfulSyncAt,
      lastFullScanAt: lastFullScanAt ?? this.lastFullScanAt,
      remoteWindowExhausted:
          remoteWindowExhausted ?? this.remoteWindowExhausted,
      knownRemoteCount: knownRemoteCount ?? this.knownRemoteCount,
      manifestDigest: manifestDigest ?? this.manifestDigest,
      incrementalRuns: incrementalRuns ?? this.incrementalRuns,
      unresolvedGapDigest: unresolvedGapDigest ?? this.unresolvedGapDigest,
      unresolvedGapCount: unresolvedGapCount ?? this.unresolvedGapCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (gachaType.present) {
      map['gacha_type'] = Variable<String>(gachaType.value);
    }
    if (anchorWishId.present) {
      map['anchor_wish_id'] = Variable<String>(anchorWishId.value);
    }
    if (anchorWishTime.present) {
      map['anchor_wish_time'] = Variable<DateTime>(anchorWishTime.value);
    }
    if (oldestRemoteWishId.present) {
      map['oldest_remote_wish_id'] = Variable<String>(oldestRemoteWishId.value);
    }
    if (oldestRemoteWishTime.present) {
      map['oldest_remote_wish_time'] = Variable<DateTime>(
        oldestRemoteWishTime.value,
      );
    }
    if (lastSuccessfulSyncAt.present) {
      map['last_successful_sync_at'] = Variable<DateTime>(
        lastSuccessfulSyncAt.value,
      );
    }
    if (lastFullScanAt.present) {
      map['last_full_scan_at'] = Variable<DateTime>(lastFullScanAt.value);
    }
    if (remoteWindowExhausted.present) {
      map['remote_window_exhausted'] = Variable<bool>(
        remoteWindowExhausted.value,
      );
    }
    if (knownRemoteCount.present) {
      map['known_remote_count'] = Variable<int>(knownRemoteCount.value);
    }
    if (manifestDigest.present) {
      map['manifest_digest'] = Variable<String>(manifestDigest.value);
    }
    if (incrementalRuns.present) {
      map['incremental_runs'] = Variable<int>(incrementalRuns.value);
    }
    if (unresolvedGapDigest.present) {
      map['unresolved_gap_digest'] = Variable<String>(
        unresolvedGapDigest.value,
      );
    }
    if (unresolvedGapCount.present) {
      map['unresolved_gap_count'] = Variable<int>(unresolvedGapCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WishSyncCheckpointsTableCompanion(')
          ..write('accountId: $accountId, ')
          ..write('gachaType: $gachaType, ')
          ..write('anchorWishId: $anchorWishId, ')
          ..write('anchorWishTime: $anchorWishTime, ')
          ..write('oldestRemoteWishId: $oldestRemoteWishId, ')
          ..write('oldestRemoteWishTime: $oldestRemoteWishTime, ')
          ..write('lastSuccessfulSyncAt: $lastSuccessfulSyncAt, ')
          ..write('lastFullScanAt: $lastFullScanAt, ')
          ..write('remoteWindowExhausted: $remoteWindowExhausted, ')
          ..write('knownRemoteCount: $knownRemoteCount, ')
          ..write('manifestDigest: $manifestDigest, ')
          ..write('incrementalRuns: $incrementalRuns, ')
          ..write('unresolvedGapDigest: $unresolvedGapDigest, ')
          ..write('unresolvedGapCount: $unresolvedGapCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WishSyncManifestTableTable extends WishSyncManifestTable
    with TableInfo<$WishSyncManifestTableTable, WishSyncManifestEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WishSyncManifestTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _gachaTypeMeta = const VerificationMeta(
    'gachaType',
  );
  @override
  late final GeneratedColumn<String> gachaType = GeneratedColumn<String>(
    'gacha_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _externalWishIdMeta = const VerificationMeta(
    'externalWishId',
  );
  @override
  late final GeneratedColumn<String> externalWishId = GeneratedColumn<String>(
    'external_wish_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wishTimeMeta = const VerificationMeta(
    'wishTime',
  );
  @override
  late final GeneratedColumn<DateTime> wishTime = GeneratedColumn<DateTime>(
    'wish_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstObservedAtMeta = const VerificationMeta(
    'firstObservedAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstObservedAt =
      GeneratedColumn<DateTime>(
        'first_observed_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastObservedAtMeta = const VerificationMeta(
    'lastObservedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastObservedAt =
      GeneratedColumn<DateTime>(
        'last_observed_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    gachaType,
    externalWishId,
    wishTime,
    firstObservedAt,
    lastObservedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wish_sync_manifest';
  @override
  VerificationContext validateIntegrity(
    Insertable<WishSyncManifestEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('gacha_type')) {
      context.handle(
        _gachaTypeMeta,
        gachaType.isAcceptableOrUnknown(data['gacha_type']!, _gachaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_gachaTypeMeta);
    }
    if (data.containsKey('external_wish_id')) {
      context.handle(
        _externalWishIdMeta,
        externalWishId.isAcceptableOrUnknown(
          data['external_wish_id']!,
          _externalWishIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_externalWishIdMeta);
    }
    if (data.containsKey('wish_time')) {
      context.handle(
        _wishTimeMeta,
        wishTime.isAcceptableOrUnknown(data['wish_time']!, _wishTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_wishTimeMeta);
    }
    if (data.containsKey('first_observed_at')) {
      context.handle(
        _firstObservedAtMeta,
        firstObservedAt.isAcceptableOrUnknown(
          data['first_observed_at']!,
          _firstObservedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstObservedAtMeta);
    }
    if (data.containsKey('last_observed_at')) {
      context.handle(
        _lastObservedAtMeta,
        lastObservedAt.isAcceptableOrUnknown(
          data['last_observed_at']!,
          _lastObservedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastObservedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    accountId,
    gachaType,
    externalWishId,
  };
  @override
  WishSyncManifestEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WishSyncManifestEntry(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      gachaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gacha_type'],
      )!,
      externalWishId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_wish_id'],
      )!,
      wishTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}wish_time'],
      )!,
      firstObservedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_observed_at'],
      )!,
      lastObservedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_observed_at'],
      )!,
    );
  }

  @override
  $WishSyncManifestTableTable createAlias(String alias) {
    return $WishSyncManifestTableTable(attachedDatabase, alias);
  }
}

class WishSyncManifestEntry extends DataClass
    implements Insertable<WishSyncManifestEntry> {
  final String accountId;
  final String gachaType;
  final String externalWishId;
  final DateTime wishTime;
  final DateTime firstObservedAt;
  final DateTime lastObservedAt;
  const WishSyncManifestEntry({
    required this.accountId,
    required this.gachaType,
    required this.externalWishId,
    required this.wishTime,
    required this.firstObservedAt,
    required this.lastObservedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['gacha_type'] = Variable<String>(gachaType);
    map['external_wish_id'] = Variable<String>(externalWishId);
    map['wish_time'] = Variable<DateTime>(wishTime);
    map['first_observed_at'] = Variable<DateTime>(firstObservedAt);
    map['last_observed_at'] = Variable<DateTime>(lastObservedAt);
    return map;
  }

  WishSyncManifestTableCompanion toCompanion(bool nullToAbsent) {
    return WishSyncManifestTableCompanion(
      accountId: Value(accountId),
      gachaType: Value(gachaType),
      externalWishId: Value(externalWishId),
      wishTime: Value(wishTime),
      firstObservedAt: Value(firstObservedAt),
      lastObservedAt: Value(lastObservedAt),
    );
  }

  factory WishSyncManifestEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WishSyncManifestEntry(
      accountId: serializer.fromJson<String>(json['accountId']),
      gachaType: serializer.fromJson<String>(json['gachaType']),
      externalWishId: serializer.fromJson<String>(json['externalWishId']),
      wishTime: serializer.fromJson<DateTime>(json['wishTime']),
      firstObservedAt: serializer.fromJson<DateTime>(json['firstObservedAt']),
      lastObservedAt: serializer.fromJson<DateTime>(json['lastObservedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'gachaType': serializer.toJson<String>(gachaType),
      'externalWishId': serializer.toJson<String>(externalWishId),
      'wishTime': serializer.toJson<DateTime>(wishTime),
      'firstObservedAt': serializer.toJson<DateTime>(firstObservedAt),
      'lastObservedAt': serializer.toJson<DateTime>(lastObservedAt),
    };
  }

  WishSyncManifestEntry copyWith({
    String? accountId,
    String? gachaType,
    String? externalWishId,
    DateTime? wishTime,
    DateTime? firstObservedAt,
    DateTime? lastObservedAt,
  }) => WishSyncManifestEntry(
    accountId: accountId ?? this.accountId,
    gachaType: gachaType ?? this.gachaType,
    externalWishId: externalWishId ?? this.externalWishId,
    wishTime: wishTime ?? this.wishTime,
    firstObservedAt: firstObservedAt ?? this.firstObservedAt,
    lastObservedAt: lastObservedAt ?? this.lastObservedAt,
  );
  WishSyncManifestEntry copyWithCompanion(WishSyncManifestTableCompanion data) {
    return WishSyncManifestEntry(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      gachaType: data.gachaType.present ? data.gachaType.value : this.gachaType,
      externalWishId: data.externalWishId.present
          ? data.externalWishId.value
          : this.externalWishId,
      wishTime: data.wishTime.present ? data.wishTime.value : this.wishTime,
      firstObservedAt: data.firstObservedAt.present
          ? data.firstObservedAt.value
          : this.firstObservedAt,
      lastObservedAt: data.lastObservedAt.present
          ? data.lastObservedAt.value
          : this.lastObservedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WishSyncManifestEntry(')
          ..write('accountId: $accountId, ')
          ..write('gachaType: $gachaType, ')
          ..write('externalWishId: $externalWishId, ')
          ..write('wishTime: $wishTime, ')
          ..write('firstObservedAt: $firstObservedAt, ')
          ..write('lastObservedAt: $lastObservedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    accountId,
    gachaType,
    externalWishId,
    wishTime,
    firstObservedAt,
    lastObservedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WishSyncManifestEntry &&
          other.accountId == this.accountId &&
          other.gachaType == this.gachaType &&
          other.externalWishId == this.externalWishId &&
          other.wishTime == this.wishTime &&
          other.firstObservedAt == this.firstObservedAt &&
          other.lastObservedAt == this.lastObservedAt);
}

class WishSyncManifestTableCompanion
    extends UpdateCompanion<WishSyncManifestEntry> {
  final Value<String> accountId;
  final Value<String> gachaType;
  final Value<String> externalWishId;
  final Value<DateTime> wishTime;
  final Value<DateTime> firstObservedAt;
  final Value<DateTime> lastObservedAt;
  final Value<int> rowid;
  const WishSyncManifestTableCompanion({
    this.accountId = const Value.absent(),
    this.gachaType = const Value.absent(),
    this.externalWishId = const Value.absent(),
    this.wishTime = const Value.absent(),
    this.firstObservedAt = const Value.absent(),
    this.lastObservedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WishSyncManifestTableCompanion.insert({
    required String accountId,
    required String gachaType,
    required String externalWishId,
    required DateTime wishTime,
    required DateTime firstObservedAt,
    required DateTime lastObservedAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       gachaType = Value(gachaType),
       externalWishId = Value(externalWishId),
       wishTime = Value(wishTime),
       firstObservedAt = Value(firstObservedAt),
       lastObservedAt = Value(lastObservedAt);
  static Insertable<WishSyncManifestEntry> custom({
    Expression<String>? accountId,
    Expression<String>? gachaType,
    Expression<String>? externalWishId,
    Expression<DateTime>? wishTime,
    Expression<DateTime>? firstObservedAt,
    Expression<DateTime>? lastObservedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (gachaType != null) 'gacha_type': gachaType,
      if (externalWishId != null) 'external_wish_id': externalWishId,
      if (wishTime != null) 'wish_time': wishTime,
      if (firstObservedAt != null) 'first_observed_at': firstObservedAt,
      if (lastObservedAt != null) 'last_observed_at': lastObservedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WishSyncManifestTableCompanion copyWith({
    Value<String>? accountId,
    Value<String>? gachaType,
    Value<String>? externalWishId,
    Value<DateTime>? wishTime,
    Value<DateTime>? firstObservedAt,
    Value<DateTime>? lastObservedAt,
    Value<int>? rowid,
  }) {
    return WishSyncManifestTableCompanion(
      accountId: accountId ?? this.accountId,
      gachaType: gachaType ?? this.gachaType,
      externalWishId: externalWishId ?? this.externalWishId,
      wishTime: wishTime ?? this.wishTime,
      firstObservedAt: firstObservedAt ?? this.firstObservedAt,
      lastObservedAt: lastObservedAt ?? this.lastObservedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (gachaType.present) {
      map['gacha_type'] = Variable<String>(gachaType.value);
    }
    if (externalWishId.present) {
      map['external_wish_id'] = Variable<String>(externalWishId.value);
    }
    if (wishTime.present) {
      map['wish_time'] = Variable<DateTime>(wishTime.value);
    }
    if (firstObservedAt.present) {
      map['first_observed_at'] = Variable<DateTime>(firstObservedAt.value);
    }
    if (lastObservedAt.present) {
      map['last_observed_at'] = Variable<DateTime>(lastObservedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WishSyncManifestTableCompanion(')
          ..write('accountId: $accountId, ')
          ..write('gachaType: $gachaType, ')
          ..write('externalWishId: $externalWishId, ')
          ..write('wishTime: $wishTime, ')
          ..write('firstObservedAt: $firstObservedAt, ')
          ..write('lastObservedAt: $lastObservedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WishAuthBindingsTableTable extends WishAuthBindingsTable
    with TableInfo<$WishAuthBindingsTableTable, WishAuthBindingEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WishAuthBindingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('genshin'),
  );
  static const VerificationMeta _authkeyFingerprintMeta =
      const VerificationMeta('authkeyFingerprint');
  @override
  late final GeneratedColumn<String> authkeyFingerprint =
      GeneratedColumn<String>(
        'authkey_fingerprint',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastValidatedAtMeta = const VerificationMeta(
    'lastValidatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastValidatedAt =
      GeneratedColumn<DateTime>(
        'last_validated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    gameId,
    authkeyFingerprint,
    uid,
    lastValidatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wish_auth_bindings';
  @override
  VerificationContext validateIntegrity(
    Insertable<WishAuthBindingEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    }
    if (data.containsKey('authkey_fingerprint')) {
      context.handle(
        _authkeyFingerprintMeta,
        authkeyFingerprint.isAcceptableOrUnknown(
          data['authkey_fingerprint']!,
          _authkeyFingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authkeyFingerprintMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('last_validated_at')) {
      context.handle(
        _lastValidatedAtMeta,
        lastValidatedAt.isAcceptableOrUnknown(
          data['last_validated_at']!,
          _lastValidatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastValidatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gameId, authkeyFingerprint};
  @override
  WishAuthBindingEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WishAuthBindingEntry(
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      authkeyFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}authkey_fingerprint'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      lastValidatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_validated_at'],
      )!,
    );
  }

  @override
  $WishAuthBindingsTableTable createAlias(String alias) {
    return $WishAuthBindingsTableTable(attachedDatabase, alias);
  }
}

class WishAuthBindingEntry extends DataClass
    implements Insertable<WishAuthBindingEntry> {
  final String gameId;
  final String authkeyFingerprint;
  final String uid;
  final DateTime lastValidatedAt;
  const WishAuthBindingEntry({
    required this.gameId,
    required this.authkeyFingerprint,
    required this.uid,
    required this.lastValidatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_id'] = Variable<String>(gameId);
    map['authkey_fingerprint'] = Variable<String>(authkeyFingerprint);
    map['uid'] = Variable<String>(uid);
    map['last_validated_at'] = Variable<DateTime>(lastValidatedAt);
    return map;
  }

  WishAuthBindingsTableCompanion toCompanion(bool nullToAbsent) {
    return WishAuthBindingsTableCompanion(
      gameId: Value(gameId),
      authkeyFingerprint: Value(authkeyFingerprint),
      uid: Value(uid),
      lastValidatedAt: Value(lastValidatedAt),
    );
  }

  factory WishAuthBindingEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WishAuthBindingEntry(
      gameId: serializer.fromJson<String>(json['gameId']),
      authkeyFingerprint: serializer.fromJson<String>(
        json['authkeyFingerprint'],
      ),
      uid: serializer.fromJson<String>(json['uid']),
      lastValidatedAt: serializer.fromJson<DateTime>(json['lastValidatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameId': serializer.toJson<String>(gameId),
      'authkeyFingerprint': serializer.toJson<String>(authkeyFingerprint),
      'uid': serializer.toJson<String>(uid),
      'lastValidatedAt': serializer.toJson<DateTime>(lastValidatedAt),
    };
  }

  WishAuthBindingEntry copyWith({
    String? gameId,
    String? authkeyFingerprint,
    String? uid,
    DateTime? lastValidatedAt,
  }) => WishAuthBindingEntry(
    gameId: gameId ?? this.gameId,
    authkeyFingerprint: authkeyFingerprint ?? this.authkeyFingerprint,
    uid: uid ?? this.uid,
    lastValidatedAt: lastValidatedAt ?? this.lastValidatedAt,
  );
  WishAuthBindingEntry copyWithCompanion(WishAuthBindingsTableCompanion data) {
    return WishAuthBindingEntry(
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      authkeyFingerprint: data.authkeyFingerprint.present
          ? data.authkeyFingerprint.value
          : this.authkeyFingerprint,
      uid: data.uid.present ? data.uid.value : this.uid,
      lastValidatedAt: data.lastValidatedAt.present
          ? data.lastValidatedAt.value
          : this.lastValidatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WishAuthBindingEntry(')
          ..write('gameId: $gameId, ')
          ..write('authkeyFingerprint: $authkeyFingerprint, ')
          ..write('uid: $uid, ')
          ..write('lastValidatedAt: $lastValidatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(gameId, authkeyFingerprint, uid, lastValidatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WishAuthBindingEntry &&
          other.gameId == this.gameId &&
          other.authkeyFingerprint == this.authkeyFingerprint &&
          other.uid == this.uid &&
          other.lastValidatedAt == this.lastValidatedAt);
}

class WishAuthBindingsTableCompanion
    extends UpdateCompanion<WishAuthBindingEntry> {
  final Value<String> gameId;
  final Value<String> authkeyFingerprint;
  final Value<String> uid;
  final Value<DateTime> lastValidatedAt;
  final Value<int> rowid;
  const WishAuthBindingsTableCompanion({
    this.gameId = const Value.absent(),
    this.authkeyFingerprint = const Value.absent(),
    this.uid = const Value.absent(),
    this.lastValidatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WishAuthBindingsTableCompanion.insert({
    this.gameId = const Value.absent(),
    required String authkeyFingerprint,
    required String uid,
    required DateTime lastValidatedAt,
    this.rowid = const Value.absent(),
  }) : authkeyFingerprint = Value(authkeyFingerprint),
       uid = Value(uid),
       lastValidatedAt = Value(lastValidatedAt);
  static Insertable<WishAuthBindingEntry> custom({
    Expression<String>? gameId,
    Expression<String>? authkeyFingerprint,
    Expression<String>? uid,
    Expression<DateTime>? lastValidatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameId != null) 'game_id': gameId,
      if (authkeyFingerprint != null) 'authkey_fingerprint': authkeyFingerprint,
      if (uid != null) 'uid': uid,
      if (lastValidatedAt != null) 'last_validated_at': lastValidatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WishAuthBindingsTableCompanion copyWith({
    Value<String>? gameId,
    Value<String>? authkeyFingerprint,
    Value<String>? uid,
    Value<DateTime>? lastValidatedAt,
    Value<int>? rowid,
  }) {
    return WishAuthBindingsTableCompanion(
      gameId: gameId ?? this.gameId,
      authkeyFingerprint: authkeyFingerprint ?? this.authkeyFingerprint,
      uid: uid ?? this.uid,
      lastValidatedAt: lastValidatedAt ?? this.lastValidatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (authkeyFingerprint.present) {
      map['authkey_fingerprint'] = Variable<String>(authkeyFingerprint.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (lastValidatedAt.present) {
      map['last_validated_at'] = Variable<DateTime>(lastValidatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WishAuthBindingsTableCompanion(')
          ..write('gameId: $gameId, ')
          ..write('authkeyFingerprint: $authkeyFingerprint, ')
          ..write('uid: $uid, ')
          ..write('lastValidatedAt: $lastValidatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTableTable accountsTable = $AccountsTableTable(this);
  late final $WishesTableTable wishesTable = $WishesTableTable(this);
  late final $ResourcesTableTable resourcesTable = $ResourcesTableTable(this);
  late final $PlannerTargetsTableTable plannerTargetsTable =
      $PlannerTargetsTableTable(this);
  late final $IncomeSourcesTableTable incomeSourcesTable =
      $IncomeSourcesTableTable(this);
  late final $ImportSessionsTableTable importSessionsTable =
      $ImportSessionsTableTable(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  late final $BackupRecordsTableTable backupRecordsTable =
      $BackupRecordsTableTable(this);
  late final $UgcRecordsTableTable ugcRecordsTable = $UgcRecordsTableTable(
    this,
  );
  late final $WeaponFateStatesTableTable weaponFateStatesTable =
      $WeaponFateStatesTableTable(this);
  late final $WishSyncCheckpointsTableTable wishSyncCheckpointsTable =
      $WishSyncCheckpointsTableTable(this);
  late final $WishSyncManifestTableTable wishSyncManifestTable =
      $WishSyncManifestTableTable(this);
  late final $WishAuthBindingsTableTable wishAuthBindingsTable =
      $WishAuthBindingsTableTable(this);
  late final Index wishesAccountIdx = Index(
    'wishes_account_idx',
    'CREATE INDEX wishes_account_idx ON wishes (account_id)',
  );
  late final Index wishesAccountTimeIdx = Index(
    'wishes_account_time_idx',
    'CREATE INDEX wishes_account_time_idx ON wishes (account_id, time)',
  );
  late final Index wishesAccountGachaIdx = Index(
    'wishes_account_gacha_idx',
    'CREATE INDEX wishes_account_gacha_idx ON wishes (account_id, gacha_type)',
  );
  late final Index wishesAccountRarityIdx = Index(
    'wishes_account_rarity_idx',
    'CREATE INDEX wishes_account_rarity_idx ON wishes (account_id, rarity)',
  );
  late final Index wishesAccountExtIdIdx = Index(
    'wishes_account_ext_id_idx',
    'CREATE INDEX wishes_account_ext_id_idx ON wishes (account_id, external_wish_id)',
  );
  late final Index plannerAccountIdx = Index(
    'planner_account_idx',
    'CREATE INDEX planner_account_idx ON planner_targets (account_id)',
  );
  late final Index plannerAccountOrderIdx = Index(
    'planner_account_order_idx',
    'CREATE INDEX planner_account_order_idx ON planner_targets (account_id, order_index)',
  );
  late final Index incomeAccountIdx = Index(
    'income_account_idx',
    'CREATE INDEX income_account_idx ON income_sources (account_id)',
  );
  late final Index wishSyncManifestAccountBannerIdx = Index(
    'wish_sync_manifest_account_banner_idx',
    'CREATE INDEX wish_sync_manifest_account_banner_idx ON wish_sync_manifest (account_id, gacha_type)',
  );
  late final AccountDao accountDao = AccountDao(this as AppDatabase);
  late final WishDao wishDao = WishDao(this as AppDatabase);
  late final ResourceDao resourceDao = ResourceDao(this as AppDatabase);
  late final PlannerDao plannerDao = PlannerDao(this as AppDatabase);
  late final ImportSessionDao importSessionDao = ImportSessionDao(
    this as AppDatabase,
  );
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  late final BackupDao backupDao = BackupDao(this as AppDatabase);
  late final UgcRecordDao ugcRecordDao = UgcRecordDao(this as AppDatabase);
  late final WeaponFateDao weaponFateDao = WeaponFateDao(this as AppDatabase);
  late final WishSyncDao wishSyncDao = WishSyncDao(this as AppDatabase);
  late final WishAuthBindingDao wishAuthBindingDao = WishAuthBindingDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accountsTable,
    wishesTable,
    resourcesTable,
    plannerTargetsTable,
    incomeSourcesTable,
    importSessionsTable,
    settingsTable,
    backupRecordsTable,
    ugcRecordsTable,
    weaponFateStatesTable,
    wishSyncCheckpointsTable,
    wishSyncManifestTable,
    wishAuthBindingsTable,
    wishesAccountIdx,
    wishesAccountTimeIdx,
    wishesAccountGachaIdx,
    wishesAccountRarityIdx,
    wishesAccountExtIdIdx,
    plannerAccountIdx,
    plannerAccountOrderIdx,
    incomeAccountIdx,
    wishSyncManifestAccountBannerIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('wish_sync_checkpoints', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('wish_sync_manifest', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AccountsTableTableCreateCompanionBuilder =
    AccountsTableCompanion Function({
      required String id,
      Value<String> gameId,
      required String uid,
      Value<String> server,
      Value<String?> nickname,
      Value<String> customLabel,
      required DateTime createdAt,
      required DateTime lastUsedAt,
      Value<int> rowid,
    });
typedef $$AccountsTableTableUpdateCompanionBuilder =
    AccountsTableCompanion Function({
      Value<String> id,
      Value<String> gameId,
      Value<String> uid,
      Value<String> server,
      Value<String?> nickname,
      Value<String> customLabel,
      Value<DateTime> createdAt,
      Value<DateTime> lastUsedAt,
      Value<int> rowid,
    });

final class $$AccountsTableTableReferences
    extends BaseReferences<_$AppDatabase, $AccountsTableTable, AccountEntry> {
  $$AccountsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $WishSyncCheckpointsTableTable,
    List<WishSyncCheckpointEntry>
  >
  _wishSyncCheckpointsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.wishSyncCheckpointsTable,
        aliasName: $_aliasNameGenerator(
          db.accountsTable.id,
          db.wishSyncCheckpointsTable.accountId,
        ),
      );

  $$WishSyncCheckpointsTableTableProcessedTableManager
  get wishSyncCheckpointsTableRefs {
    final manager = $$WishSyncCheckpointsTableTableTableManager(
      $_db,
      $_db.wishSyncCheckpointsTable,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _wishSyncCheckpointsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $WishSyncManifestTableTable,
    List<WishSyncManifestEntry>
  >
  _wishSyncManifestTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.wishSyncManifestTable,
        aliasName: $_aliasNameGenerator(
          db.accountsTable.id,
          db.wishSyncManifestTable.accountId,
        ),
      );

  $$WishSyncManifestTableTableProcessedTableManager
  get wishSyncManifestTableRefs {
    final manager = $$WishSyncManifestTableTableTableManager(
      $_db,
      $_db.wishSyncManifestTable,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _wishSyncManifestTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTableTable> {
  $$AccountsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get server => $composableBuilder(
    column: $table.server,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customLabel => $composableBuilder(
    column: $table.customLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wishSyncCheckpointsTableRefs(
    Expression<bool> Function($$WishSyncCheckpointsTableTableFilterComposer f)
    f,
  ) {
    final $$WishSyncCheckpointsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.wishSyncCheckpointsTable,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WishSyncCheckpointsTableTableFilterComposer(
                $db: $db,
                $table: $db.wishSyncCheckpointsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> wishSyncManifestTableRefs(
    Expression<bool> Function($$WishSyncManifestTableTableFilterComposer f) f,
  ) {
    final $$WishSyncManifestTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.wishSyncManifestTable,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WishSyncManifestTableTableFilterComposer(
                $db: $db,
                $table: $db.wishSyncManifestTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AccountsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTableTable> {
  $$AccountsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get server => $composableBuilder(
    column: $table.server,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customLabel => $composableBuilder(
    column: $table.customLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTableTable> {
  $$AccountsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get server =>
      $composableBuilder(column: $table.server, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get customLabel => $composableBuilder(
    column: $table.customLabel,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  Expression<T> wishSyncCheckpointsTableRefs<T extends Object>(
    Expression<T> Function($$WishSyncCheckpointsTableTableAnnotationComposer a)
    f,
  ) {
    final $$WishSyncCheckpointsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.wishSyncCheckpointsTable,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WishSyncCheckpointsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.wishSyncCheckpointsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> wishSyncManifestTableRefs<T extends Object>(
    Expression<T> Function($$WishSyncManifestTableTableAnnotationComposer a) f,
  ) {
    final $$WishSyncManifestTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.wishSyncManifestTable,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WishSyncManifestTableTableAnnotationComposer(
                $db: $db,
                $table: $db.wishSyncManifestTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AccountsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTableTable,
          AccountEntry,
          $$AccountsTableTableFilterComposer,
          $$AccountsTableTableOrderingComposer,
          $$AccountsTableTableAnnotationComposer,
          $$AccountsTableTableCreateCompanionBuilder,
          $$AccountsTableTableUpdateCompanionBuilder,
          (AccountEntry, $$AccountsTableTableReferences),
          AccountEntry,
          PrefetchHooks Function({
            bool wishSyncCheckpointsTableRefs,
            bool wishSyncManifestTableRefs,
          })
        > {
  $$AccountsTableTableTableManager(_$AppDatabase db, $AccountsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> gameId = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<String> server = const Value.absent(),
                Value<String?> nickname = const Value.absent(),
                Value<String> customLabel = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> lastUsedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsTableCompanion(
                id: id,
                gameId: gameId,
                uid: uid,
                server: server,
                nickname: nickname,
                customLabel: customLabel,
                createdAt: createdAt,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> gameId = const Value.absent(),
                required String uid,
                Value<String> server = const Value.absent(),
                Value<String?> nickname = const Value.absent(),
                Value<String> customLabel = const Value.absent(),
                required DateTime createdAt,
                required DateTime lastUsedAt,
                Value<int> rowid = const Value.absent(),
              }) => AccountsTableCompanion.insert(
                id: id,
                gameId: gameId,
                uid: uid,
                server: server,
                nickname: nickname,
                customLabel: customLabel,
                createdAt: createdAt,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AccountsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                wishSyncCheckpointsTableRefs = false,
                wishSyncManifestTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (wishSyncCheckpointsTableRefs)
                      db.wishSyncCheckpointsTable,
                    if (wishSyncManifestTableRefs) db.wishSyncManifestTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (wishSyncCheckpointsTableRefs)
                        await $_getPrefetchedData<
                          AccountEntry,
                          $AccountsTableTable,
                          WishSyncCheckpointEntry
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableTableReferences
                              ._wishSyncCheckpointsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).wishSyncCheckpointsTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.accountId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (wishSyncManifestTableRefs)
                        await $_getPrefetchedData<
                          AccountEntry,
                          $AccountsTableTable,
                          WishSyncManifestEntry
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableTableReferences
                              ._wishSyncManifestTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).wishSyncManifestTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.accountId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AccountsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTableTable,
      AccountEntry,
      $$AccountsTableTableFilterComposer,
      $$AccountsTableTableOrderingComposer,
      $$AccountsTableTableAnnotationComposer,
      $$AccountsTableTableCreateCompanionBuilder,
      $$AccountsTableTableUpdateCompanionBuilder,
      (AccountEntry, $$AccountsTableTableReferences),
      AccountEntry,
      PrefetchHooks Function({
        bool wishSyncCheckpointsTableRefs,
        bool wishSyncManifestTableRefs,
      })
    >;
typedef $$WishesTableTableCreateCompanionBuilder =
    WishesTableCompanion Function({
      required String id,
      Value<String> gameId,
      required String accountId,
      Value<String?> externalWishId,
      required DateTime time,
      required String itemName,
      Value<String?> itemId,
      required String itemType,
      required int rarity,
      required String gachaType,
      required String bannerType,
      Value<String?> bannerId,
      Value<String?> bannerName,
      required String source,
      Value<String?> importSessionId,
      Value<int> pity,
      Value<String> result,
      Value<String> radianceResolution,
      Value<String?> previousFiveStarName,
      Value<int?> wishesSincePreviousFiveStar,
      Value<String?> rawLang,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$WishesTableTableUpdateCompanionBuilder =
    WishesTableCompanion Function({
      Value<String> id,
      Value<String> gameId,
      Value<String> accountId,
      Value<String?> externalWishId,
      Value<DateTime> time,
      Value<String> itemName,
      Value<String?> itemId,
      Value<String> itemType,
      Value<int> rarity,
      Value<String> gachaType,
      Value<String> bannerType,
      Value<String?> bannerId,
      Value<String?> bannerName,
      Value<String> source,
      Value<String?> importSessionId,
      Value<int> pity,
      Value<String> result,
      Value<String> radianceResolution,
      Value<String?> previousFiveStarName,
      Value<int?> wishesSincePreviousFiveStar,
      Value<String?> rawLang,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$WishesTableTableFilterComposer
    extends Composer<_$AppDatabase, $WishesTableTable> {
  $$WishesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalWishId => $composableBuilder(
    column: $table.externalWishId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gachaType => $composableBuilder(
    column: $table.gachaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerType => $composableBuilder(
    column: $table.bannerType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerId => $composableBuilder(
    column: $table.bannerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerName => $composableBuilder(
    column: $table.bannerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importSessionId => $composableBuilder(
    column: $table.importSessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pity => $composableBuilder(
    column: $table.pity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get radianceResolution => $composableBuilder(
    column: $table.radianceResolution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousFiveStarName => $composableBuilder(
    column: $table.previousFiveStarName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wishesSincePreviousFiveStar => $composableBuilder(
    column: $table.wishesSincePreviousFiveStar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawLang => $composableBuilder(
    column: $table.rawLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WishesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WishesTableTable> {
  $$WishesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalWishId => $composableBuilder(
    column: $table.externalWishId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gachaType => $composableBuilder(
    column: $table.gachaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerType => $composableBuilder(
    column: $table.bannerType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerId => $composableBuilder(
    column: $table.bannerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerName => $composableBuilder(
    column: $table.bannerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importSessionId => $composableBuilder(
    column: $table.importSessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pity => $composableBuilder(
    column: $table.pity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get radianceResolution => $composableBuilder(
    column: $table.radianceResolution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousFiveStarName => $composableBuilder(
    column: $table.previousFiveStarName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wishesSincePreviousFiveStar => $composableBuilder(
    column: $table.wishesSincePreviousFiveStar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawLang => $composableBuilder(
    column: $table.rawLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WishesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WishesTableTable> {
  $$WishesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get externalWishId => $composableBuilder(
    column: $table.externalWishId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<String> get itemName =>
      $composableBuilder(column: $table.itemName, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<int> get rarity =>
      $composableBuilder(column: $table.rarity, builder: (column) => column);

  GeneratedColumn<String> get gachaType =>
      $composableBuilder(column: $table.gachaType, builder: (column) => column);

  GeneratedColumn<String> get bannerType => $composableBuilder(
    column: $table.bannerType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bannerId =>
      $composableBuilder(column: $table.bannerId, builder: (column) => column);

  GeneratedColumn<String> get bannerName => $composableBuilder(
    column: $table.bannerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get importSessionId => $composableBuilder(
    column: $table.importSessionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pity =>
      $composableBuilder(column: $table.pity, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<String> get radianceResolution => $composableBuilder(
    column: $table.radianceResolution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previousFiveStarName => $composableBuilder(
    column: $table.previousFiveStarName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wishesSincePreviousFiveStar => $composableBuilder(
    column: $table.wishesSincePreviousFiveStar,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawLang =>
      $composableBuilder(column: $table.rawLang, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WishesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WishesTableTable,
          WishEntry,
          $$WishesTableTableFilterComposer,
          $$WishesTableTableOrderingComposer,
          $$WishesTableTableAnnotationComposer,
          $$WishesTableTableCreateCompanionBuilder,
          $$WishesTableTableUpdateCompanionBuilder,
          (
            WishEntry,
            BaseReferences<_$AppDatabase, $WishesTableTable, WishEntry>,
          ),
          WishEntry,
          PrefetchHooks Function()
        > {
  $$WishesTableTableTableManager(_$AppDatabase db, $WishesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WishesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WishesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WishesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> gameId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> externalWishId = const Value.absent(),
                Value<DateTime> time = const Value.absent(),
                Value<String> itemName = const Value.absent(),
                Value<String?> itemId = const Value.absent(),
                Value<String> itemType = const Value.absent(),
                Value<int> rarity = const Value.absent(),
                Value<String> gachaType = const Value.absent(),
                Value<String> bannerType = const Value.absent(),
                Value<String?> bannerId = const Value.absent(),
                Value<String?> bannerName = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> importSessionId = const Value.absent(),
                Value<int> pity = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<String> radianceResolution = const Value.absent(),
                Value<String?> previousFiveStarName = const Value.absent(),
                Value<int?> wishesSincePreviousFiveStar = const Value.absent(),
                Value<String?> rawLang = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WishesTableCompanion(
                id: id,
                gameId: gameId,
                accountId: accountId,
                externalWishId: externalWishId,
                time: time,
                itemName: itemName,
                itemId: itemId,
                itemType: itemType,
                rarity: rarity,
                gachaType: gachaType,
                bannerType: bannerType,
                bannerId: bannerId,
                bannerName: bannerName,
                source: source,
                importSessionId: importSessionId,
                pity: pity,
                result: result,
                radianceResolution: radianceResolution,
                previousFiveStarName: previousFiveStarName,
                wishesSincePreviousFiveStar: wishesSincePreviousFiveStar,
                rawLang: rawLang,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> gameId = const Value.absent(),
                required String accountId,
                Value<String?> externalWishId = const Value.absent(),
                required DateTime time,
                required String itemName,
                Value<String?> itemId = const Value.absent(),
                required String itemType,
                required int rarity,
                required String gachaType,
                required String bannerType,
                Value<String?> bannerId = const Value.absent(),
                Value<String?> bannerName = const Value.absent(),
                required String source,
                Value<String?> importSessionId = const Value.absent(),
                Value<int> pity = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<String> radianceResolution = const Value.absent(),
                Value<String?> previousFiveStarName = const Value.absent(),
                Value<int?> wishesSincePreviousFiveStar = const Value.absent(),
                Value<String?> rawLang = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WishesTableCompanion.insert(
                id: id,
                gameId: gameId,
                accountId: accountId,
                externalWishId: externalWishId,
                time: time,
                itemName: itemName,
                itemId: itemId,
                itemType: itemType,
                rarity: rarity,
                gachaType: gachaType,
                bannerType: bannerType,
                bannerId: bannerId,
                bannerName: bannerName,
                source: source,
                importSessionId: importSessionId,
                pity: pity,
                result: result,
                radianceResolution: radianceResolution,
                previousFiveStarName: previousFiveStarName,
                wishesSincePreviousFiveStar: wishesSincePreviousFiveStar,
                rawLang: rawLang,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WishesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WishesTableTable,
      WishEntry,
      $$WishesTableTableFilterComposer,
      $$WishesTableTableOrderingComposer,
      $$WishesTableTableAnnotationComposer,
      $$WishesTableTableCreateCompanionBuilder,
      $$WishesTableTableUpdateCompanionBuilder,
      (WishEntry, BaseReferences<_$AppDatabase, $WishesTableTable, WishEntry>),
      WishEntry,
      PrefetchHooks Function()
    >;
typedef $$ResourcesTableTableCreateCompanionBuilder =
    ResourcesTableCompanion Function({
      required String accountId,
      Value<int> primogems,
      Value<int> intertwinedFates,
      Value<int> acquaintFates,
      Value<int> starglitter,
      Value<int> genesisCrystals,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ResourcesTableTableUpdateCompanionBuilder =
    ResourcesTableCompanion Function({
      Value<String> accountId,
      Value<int> primogems,
      Value<int> intertwinedFates,
      Value<int> acquaintFates,
      Value<int> starglitter,
      Value<int> genesisCrystals,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ResourcesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ResourcesTableTable> {
  $$ResourcesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get primogems => $composableBuilder(
    column: $table.primogems,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intertwinedFates => $composableBuilder(
    column: $table.intertwinedFates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get acquaintFates => $composableBuilder(
    column: $table.acquaintFates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get starglitter => $composableBuilder(
    column: $table.starglitter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get genesisCrystals => $composableBuilder(
    column: $table.genesisCrystals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ResourcesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ResourcesTableTable> {
  $$ResourcesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get primogems => $composableBuilder(
    column: $table.primogems,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intertwinedFates => $composableBuilder(
    column: $table.intertwinedFates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get acquaintFates => $composableBuilder(
    column: $table.acquaintFates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get starglitter => $composableBuilder(
    column: $table.starglitter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get genesisCrystals => $composableBuilder(
    column: $table.genesisCrystals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ResourcesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ResourcesTableTable> {
  $$ResourcesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get primogems =>
      $composableBuilder(column: $table.primogems, builder: (column) => column);

  GeneratedColumn<int> get intertwinedFates => $composableBuilder(
    column: $table.intertwinedFates,
    builder: (column) => column,
  );

  GeneratedColumn<int> get acquaintFates => $composableBuilder(
    column: $table.acquaintFates,
    builder: (column) => column,
  );

  GeneratedColumn<int> get starglitter => $composableBuilder(
    column: $table.starglitter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get genesisCrystals => $composableBuilder(
    column: $table.genesisCrystals,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ResourcesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResourcesTableTable,
          ResourceEntry,
          $$ResourcesTableTableFilterComposer,
          $$ResourcesTableTableOrderingComposer,
          $$ResourcesTableTableAnnotationComposer,
          $$ResourcesTableTableCreateCompanionBuilder,
          $$ResourcesTableTableUpdateCompanionBuilder,
          (
            ResourceEntry,
            BaseReferences<_$AppDatabase, $ResourcesTableTable, ResourceEntry>,
          ),
          ResourceEntry,
          PrefetchHooks Function()
        > {
  $$ResourcesTableTableTableManager(
    _$AppDatabase db,
    $ResourcesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResourcesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResourcesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ResourcesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<int> primogems = const Value.absent(),
                Value<int> intertwinedFates = const Value.absent(),
                Value<int> acquaintFates = const Value.absent(),
                Value<int> starglitter = const Value.absent(),
                Value<int> genesisCrystals = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResourcesTableCompanion(
                accountId: accountId,
                primogems: primogems,
                intertwinedFates: intertwinedFates,
                acquaintFates: acquaintFates,
                starglitter: starglitter,
                genesisCrystals: genesisCrystals,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                Value<int> primogems = const Value.absent(),
                Value<int> intertwinedFates = const Value.absent(),
                Value<int> acquaintFates = const Value.absent(),
                Value<int> starglitter = const Value.absent(),
                Value<int> genesisCrystals = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ResourcesTableCompanion.insert(
                accountId: accountId,
                primogems: primogems,
                intertwinedFates: intertwinedFates,
                acquaintFates: acquaintFates,
                starglitter: starglitter,
                genesisCrystals: genesisCrystals,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ResourcesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResourcesTableTable,
      ResourceEntry,
      $$ResourcesTableTableFilterComposer,
      $$ResourcesTableTableOrderingComposer,
      $$ResourcesTableTableAnnotationComposer,
      $$ResourcesTableTableCreateCompanionBuilder,
      $$ResourcesTableTableUpdateCompanionBuilder,
      (
        ResourceEntry,
        BaseReferences<_$AppDatabase, $ResourcesTableTable, ResourceEntry>,
      ),
      ResourceEntry,
      PrefetchHooks Function()
    >;
typedef $$PlannerTargetsTableTableCreateCompanionBuilder =
    PlannerTargetsTableCompanion Function({
      required String id,
      required String accountId,
      required String name,
      Value<String?> canonicalItemId,
      Value<String?> bannerInstanceId,
      required String itemType,
      required String desiredState,
      required String priority,
      required DateTime estimatedDate,
      Value<int> orderIndex,
      Value<String> note,
      Value<int> currentCopies,
      Value<int> desiredCopies,
      Value<DateTime?> availableFrom,
      Value<DateTime?> deadline,
      Value<String> dateSource,
      Value<bool> needsReview,
      Value<bool> enabled,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PlannerTargetsTableTableUpdateCompanionBuilder =
    PlannerTargetsTableCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<String> name,
      Value<String?> canonicalItemId,
      Value<String?> bannerInstanceId,
      Value<String> itemType,
      Value<String> desiredState,
      Value<String> priority,
      Value<DateTime> estimatedDate,
      Value<int> orderIndex,
      Value<String> note,
      Value<int> currentCopies,
      Value<int> desiredCopies,
      Value<DateTime?> availableFrom,
      Value<DateTime?> deadline,
      Value<String> dateSource,
      Value<bool> needsReview,
      Value<bool> enabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PlannerTargetsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlannerTargetsTableTable> {
  $$PlannerTargetsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalItemId => $composableBuilder(
    column: $table.canonicalItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerInstanceId => $composableBuilder(
    column: $table.bannerInstanceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desiredState => $composableBuilder(
    column: $table.desiredState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get estimatedDate => $composableBuilder(
    column: $table.estimatedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentCopies => $composableBuilder(
    column: $table.currentCopies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get desiredCopies => $composableBuilder(
    column: $table.desiredCopies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get availableFrom => $composableBuilder(
    column: $table.availableFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateSource => $composableBuilder(
    column: $table.dateSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlannerTargetsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlannerTargetsTableTable> {
  $$PlannerTargetsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalItemId => $composableBuilder(
    column: $table.canonicalItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerInstanceId => $composableBuilder(
    column: $table.bannerInstanceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desiredState => $composableBuilder(
    column: $table.desiredState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get estimatedDate => $composableBuilder(
    column: $table.estimatedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentCopies => $composableBuilder(
    column: $table.currentCopies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get desiredCopies => $composableBuilder(
    column: $table.desiredCopies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get availableFrom => $composableBuilder(
    column: $table.availableFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateSource => $composableBuilder(
    column: $table.dateSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlannerTargetsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlannerTargetsTableTable> {
  $$PlannerTargetsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get canonicalItemId => $composableBuilder(
    column: $table.canonicalItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bannerInstanceId => $composableBuilder(
    column: $table.bannerInstanceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<String> get desiredState => $composableBuilder(
    column: $table.desiredState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<DateTime> get estimatedDate => $composableBuilder(
    column: $table.estimatedDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get currentCopies => $composableBuilder(
    column: $table.currentCopies,
    builder: (column) => column,
  );

  GeneratedColumn<int> get desiredCopies => $composableBuilder(
    column: $table.desiredCopies,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get availableFrom => $composableBuilder(
    column: $table.availableFrom,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deadline =>
      $composableBuilder(column: $table.deadline, builder: (column) => column);

  GeneratedColumn<String> get dateSource => $composableBuilder(
    column: $table.dateSource,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlannerTargetsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlannerTargetsTableTable,
          PlannerTargetEntry,
          $$PlannerTargetsTableTableFilterComposer,
          $$PlannerTargetsTableTableOrderingComposer,
          $$PlannerTargetsTableTableAnnotationComposer,
          $$PlannerTargetsTableTableCreateCompanionBuilder,
          $$PlannerTargetsTableTableUpdateCompanionBuilder,
          (
            PlannerTargetEntry,
            BaseReferences<
              _$AppDatabase,
              $PlannerTargetsTableTable,
              PlannerTargetEntry
            >,
          ),
          PlannerTargetEntry,
          PrefetchHooks Function()
        > {
  $$PlannerTargetsTableTableTableManager(
    _$AppDatabase db,
    $PlannerTargetsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannerTargetsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannerTargetsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlannerTargetsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> canonicalItemId = const Value.absent(),
                Value<String?> bannerInstanceId = const Value.absent(),
                Value<String> itemType = const Value.absent(),
                Value<String> desiredState = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<DateTime> estimatedDate = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> currentCopies = const Value.absent(),
                Value<int> desiredCopies = const Value.absent(),
                Value<DateTime?> availableFrom = const Value.absent(),
                Value<DateTime?> deadline = const Value.absent(),
                Value<String> dateSource = const Value.absent(),
                Value<bool> needsReview = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannerTargetsTableCompanion(
                id: id,
                accountId: accountId,
                name: name,
                canonicalItemId: canonicalItemId,
                bannerInstanceId: bannerInstanceId,
                itemType: itemType,
                desiredState: desiredState,
                priority: priority,
                estimatedDate: estimatedDate,
                orderIndex: orderIndex,
                note: note,
                currentCopies: currentCopies,
                desiredCopies: desiredCopies,
                availableFrom: availableFrom,
                deadline: deadline,
                dateSource: dateSource,
                needsReview: needsReview,
                enabled: enabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required String name,
                Value<String?> canonicalItemId = const Value.absent(),
                Value<String?> bannerInstanceId = const Value.absent(),
                required String itemType,
                required String desiredState,
                required String priority,
                required DateTime estimatedDate,
                Value<int> orderIndex = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> currentCopies = const Value.absent(),
                Value<int> desiredCopies = const Value.absent(),
                Value<DateTime?> availableFrom = const Value.absent(),
                Value<DateTime?> deadline = const Value.absent(),
                Value<String> dateSource = const Value.absent(),
                Value<bool> needsReview = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlannerTargetsTableCompanion.insert(
                id: id,
                accountId: accountId,
                name: name,
                canonicalItemId: canonicalItemId,
                bannerInstanceId: bannerInstanceId,
                itemType: itemType,
                desiredState: desiredState,
                priority: priority,
                estimatedDate: estimatedDate,
                orderIndex: orderIndex,
                note: note,
                currentCopies: currentCopies,
                desiredCopies: desiredCopies,
                availableFrom: availableFrom,
                deadline: deadline,
                dateSource: dateSource,
                needsReview: needsReview,
                enabled: enabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlannerTargetsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlannerTargetsTableTable,
      PlannerTargetEntry,
      $$PlannerTargetsTableTableFilterComposer,
      $$PlannerTargetsTableTableOrderingComposer,
      $$PlannerTargetsTableTableAnnotationComposer,
      $$PlannerTargetsTableTableCreateCompanionBuilder,
      $$PlannerTargetsTableTableUpdateCompanionBuilder,
      (
        PlannerTargetEntry,
        BaseReferences<
          _$AppDatabase,
          $PlannerTargetsTableTable,
          PlannerTargetEntry
        >,
      ),
      PlannerTargetEntry,
      PrefetchHooks Function()
    >;
typedef $$IncomeSourcesTableTableCreateCompanionBuilder =
    IncomeSourcesTableCompanion Function({
      required String id,
      required String accountId,
      required String name,
      required int amount,
      required String frequency,
      required DateTime startDate,
      required DateTime endDate,
      Value<bool> isEnabled,
      Value<String> category,
      Value<String> confidence,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$IncomeSourcesTableTableUpdateCompanionBuilder =
    IncomeSourcesTableCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<String> name,
      Value<int> amount,
      Value<String> frequency,
      Value<DateTime> startDate,
      Value<DateTime> endDate,
      Value<bool> isEnabled,
      Value<String> category,
      Value<String> confidence,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$IncomeSourcesTableTableFilterComposer
    extends Composer<_$AppDatabase, $IncomeSourcesTableTable> {
  $$IncomeSourcesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IncomeSourcesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $IncomeSourcesTableTable> {
  $$IncomeSourcesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IncomeSourcesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $IncomeSourcesTableTable> {
  $$IncomeSourcesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$IncomeSourcesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IncomeSourcesTableTable,
          IncomeSourceEntry,
          $$IncomeSourcesTableTableFilterComposer,
          $$IncomeSourcesTableTableOrderingComposer,
          $$IncomeSourcesTableTableAnnotationComposer,
          $$IncomeSourcesTableTableCreateCompanionBuilder,
          $$IncomeSourcesTableTableUpdateCompanionBuilder,
          (
            IncomeSourceEntry,
            BaseReferences<
              _$AppDatabase,
              $IncomeSourcesTableTable,
              IncomeSourceEntry
            >,
          ),
          IncomeSourceEntry,
          PrefetchHooks Function()
        > {
  $$IncomeSourcesTableTableTableManager(
    _$AppDatabase db,
    $IncomeSourcesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncomeSourcesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncomeSourcesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncomeSourcesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> endDate = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> confidence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IncomeSourcesTableCompanion(
                id: id,
                accountId: accountId,
                name: name,
                amount: amount,
                frequency: frequency,
                startDate: startDate,
                endDate: endDate,
                isEnabled: isEnabled,
                category: category,
                confidence: confidence,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required String name,
                required int amount,
                required String frequency,
                required DateTime startDate,
                required DateTime endDate,
                Value<bool> isEnabled = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> confidence = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => IncomeSourcesTableCompanion.insert(
                id: id,
                accountId: accountId,
                name: name,
                amount: amount,
                frequency: frequency,
                startDate: startDate,
                endDate: endDate,
                isEnabled: isEnabled,
                category: category,
                confidence: confidence,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IncomeSourcesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IncomeSourcesTableTable,
      IncomeSourceEntry,
      $$IncomeSourcesTableTableFilterComposer,
      $$IncomeSourcesTableTableOrderingComposer,
      $$IncomeSourcesTableTableAnnotationComposer,
      $$IncomeSourcesTableTableCreateCompanionBuilder,
      $$IncomeSourcesTableTableUpdateCompanionBuilder,
      (
        IncomeSourceEntry,
        BaseReferences<
          _$AppDatabase,
          $IncomeSourcesTableTable,
          IncomeSourceEntry
        >,
      ),
      IncomeSourceEntry,
      PrefetchHooks Function()
    >;
typedef $$ImportSessionsTableTableCreateCompanionBuilder =
    ImportSessionsTableCompanion Function({
      required String id,
      required String accountId,
      required String source,
      Value<String?> sourceLang,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
      Value<int> recordsDetected,
      Value<int> recordsAdded,
      Value<int> duplicates,
      Value<int> conflicts,
      Value<String> status,
      Value<String?> errorSummary,
      Value<int> rowid,
    });
typedef $$ImportSessionsTableTableUpdateCompanionBuilder =
    ImportSessionsTableCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<String> source,
      Value<String?> sourceLang,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<int> recordsDetected,
      Value<int> recordsAdded,
      Value<int> duplicates,
      Value<int> conflicts,
      Value<String> status,
      Value<String?> errorSummary,
      Value<int> rowid,
    });

class $$ImportSessionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ImportSessionsTableTable> {
  $$ImportSessionsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceLang => $composableBuilder(
    column: $table.sourceLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordsDetected => $composableBuilder(
    column: $table.recordsDetected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordsAdded => $composableBuilder(
    column: $table.recordsAdded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get duplicates => $composableBuilder(
    column: $table.duplicates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get conflicts => $composableBuilder(
    column: $table.conflicts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorSummary => $composableBuilder(
    column: $table.errorSummary,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportSessionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportSessionsTableTable> {
  $$ImportSessionsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceLang => $composableBuilder(
    column: $table.sourceLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordsDetected => $composableBuilder(
    column: $table.recordsDetected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordsAdded => $composableBuilder(
    column: $table.recordsAdded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duplicates => $composableBuilder(
    column: $table.duplicates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get conflicts => $composableBuilder(
    column: $table.conflicts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorSummary => $composableBuilder(
    column: $table.errorSummary,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportSessionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportSessionsTableTable> {
  $$ImportSessionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceLang => $composableBuilder(
    column: $table.sourceLang,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordsDetected => $composableBuilder(
    column: $table.recordsDetected,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordsAdded => $composableBuilder(
    column: $table.recordsAdded,
    builder: (column) => column,
  );

  GeneratedColumn<int> get duplicates => $composableBuilder(
    column: $table.duplicates,
    builder: (column) => column,
  );

  GeneratedColumn<int> get conflicts =>
      $composableBuilder(column: $table.conflicts, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get errorSummary => $composableBuilder(
    column: $table.errorSummary,
    builder: (column) => column,
  );
}

class $$ImportSessionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportSessionsTableTable,
          ImportSessionEntry,
          $$ImportSessionsTableTableFilterComposer,
          $$ImportSessionsTableTableOrderingComposer,
          $$ImportSessionsTableTableAnnotationComposer,
          $$ImportSessionsTableTableCreateCompanionBuilder,
          $$ImportSessionsTableTableUpdateCompanionBuilder,
          (
            ImportSessionEntry,
            BaseReferences<
              _$AppDatabase,
              $ImportSessionsTableTable,
              ImportSessionEntry
            >,
          ),
          ImportSessionEntry,
          PrefetchHooks Function()
        > {
  $$ImportSessionsTableTableTableManager(
    _$AppDatabase db,
    $ImportSessionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportSessionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportSessionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ImportSessionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> sourceLang = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> recordsDetected = const Value.absent(),
                Value<int> recordsAdded = const Value.absent(),
                Value<int> duplicates = const Value.absent(),
                Value<int> conflicts = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorSummary = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportSessionsTableCompanion(
                id: id,
                accountId: accountId,
                source: source,
                sourceLang: sourceLang,
                startedAt: startedAt,
                completedAt: completedAt,
                recordsDetected: recordsDetected,
                recordsAdded: recordsAdded,
                duplicates: duplicates,
                conflicts: conflicts,
                status: status,
                errorSummary: errorSummary,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required String source,
                Value<String?> sourceLang = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> recordsDetected = const Value.absent(),
                Value<int> recordsAdded = const Value.absent(),
                Value<int> duplicates = const Value.absent(),
                Value<int> conflicts = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorSummary = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportSessionsTableCompanion.insert(
                id: id,
                accountId: accountId,
                source: source,
                sourceLang: sourceLang,
                startedAt: startedAt,
                completedAt: completedAt,
                recordsDetected: recordsDetected,
                recordsAdded: recordsAdded,
                duplicates: duplicates,
                conflicts: conflicts,
                status: status,
                errorSummary: errorSummary,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportSessionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportSessionsTableTable,
      ImportSessionEntry,
      $$ImportSessionsTableTableFilterComposer,
      $$ImportSessionsTableTableOrderingComposer,
      $$ImportSessionsTableTableAnnotationComposer,
      $$ImportSessionsTableTableCreateCompanionBuilder,
      $$ImportSessionsTableTableUpdateCompanionBuilder,
      (
        ImportSessionEntry,
        BaseReferences<
          _$AppDatabase,
          $ImportSessionsTableTable,
          ImportSessionEntry
        >,
      ),
      ImportSessionEntry,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableTableCreateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<String> id,
      Value<bool> isDarkMode,
      Value<String> themeMode,
      Value<String> language,
      Value<String?> customGenshinPath,
      Value<bool> isAutoBackupEnabled,
      Value<int> maxManualSnapshots,
      Value<bool> isWatchModeEnabled,
      Value<bool> showRadiancePredictions,
      Value<bool> collapseSidebar,
      Value<String?> lastActiveAccountId,
      Value<int> rowid,
    });
typedef $$SettingsTableTableUpdateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<String> id,
      Value<bool> isDarkMode,
      Value<String> themeMode,
      Value<String> language,
      Value<String?> customGenshinPath,
      Value<bool> isAutoBackupEnabled,
      Value<int> maxManualSnapshots,
      Value<bool> isWatchModeEnabled,
      Value<bool> showRadiancePredictions,
      Value<bool> collapseSidebar,
      Value<String?> lastActiveAccountId,
      Value<int> rowid,
    });

class $$SettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDarkMode => $composableBuilder(
    column: $table.isDarkMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customGenshinPath => $composableBuilder(
    column: $table.customGenshinPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAutoBackupEnabled => $composableBuilder(
    column: $table.isAutoBackupEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxManualSnapshots => $composableBuilder(
    column: $table.maxManualSnapshots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isWatchModeEnabled => $composableBuilder(
    column: $table.isWatchModeEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showRadiancePredictions => $composableBuilder(
    column: $table.showRadiancePredictions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get collapseSidebar => $composableBuilder(
    column: $table.collapseSidebar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastActiveAccountId => $composableBuilder(
    column: $table.lastActiveAccountId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDarkMode => $composableBuilder(
    column: $table.isDarkMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customGenshinPath => $composableBuilder(
    column: $table.customGenshinPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAutoBackupEnabled => $composableBuilder(
    column: $table.isAutoBackupEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxManualSnapshots => $composableBuilder(
    column: $table.maxManualSnapshots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isWatchModeEnabled => $composableBuilder(
    column: $table.isWatchModeEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showRadiancePredictions => $composableBuilder(
    column: $table.showRadiancePredictions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get collapseSidebar => $composableBuilder(
    column: $table.collapseSidebar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastActiveAccountId => $composableBuilder(
    column: $table.lastActiveAccountId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isDarkMode => $composableBuilder(
    column: $table.isDarkMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get customGenshinPath => $composableBuilder(
    column: $table.customGenshinPath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAutoBackupEnabled => $composableBuilder(
    column: $table.isAutoBackupEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxManualSnapshots => $composableBuilder(
    column: $table.maxManualSnapshots,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isWatchModeEnabled => $composableBuilder(
    column: $table.isWatchModeEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showRadiancePredictions => $composableBuilder(
    column: $table.showRadiancePredictions,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get collapseSidebar => $composableBuilder(
    column: $table.collapseSidebar,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastActiveAccountId => $composableBuilder(
    column: $table.lastActiveAccountId,
    builder: (column) => column,
  );
}

class $$SettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTableTable,
          SettingsEntry,
          $$SettingsTableTableFilterComposer,
          $$SettingsTableTableOrderingComposer,
          $$SettingsTableTableAnnotationComposer,
          $$SettingsTableTableCreateCompanionBuilder,
          $$SettingsTableTableUpdateCompanionBuilder,
          (
            SettingsEntry,
            BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsEntry>,
          ),
          SettingsEntry,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableTableManager(_$AppDatabase db, $SettingsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> isDarkMode = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String?> customGenshinPath = const Value.absent(),
                Value<bool> isAutoBackupEnabled = const Value.absent(),
                Value<int> maxManualSnapshots = const Value.absent(),
                Value<bool> isWatchModeEnabled = const Value.absent(),
                Value<bool> showRadiancePredictions = const Value.absent(),
                Value<bool> collapseSidebar = const Value.absent(),
                Value<String?> lastActiveAccountId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsTableCompanion(
                id: id,
                isDarkMode: isDarkMode,
                themeMode: themeMode,
                language: language,
                customGenshinPath: customGenshinPath,
                isAutoBackupEnabled: isAutoBackupEnabled,
                maxManualSnapshots: maxManualSnapshots,
                isWatchModeEnabled: isWatchModeEnabled,
                showRadiancePredictions: showRadiancePredictions,
                collapseSidebar: collapseSidebar,
                lastActiveAccountId: lastActiveAccountId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> isDarkMode = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String?> customGenshinPath = const Value.absent(),
                Value<bool> isAutoBackupEnabled = const Value.absent(),
                Value<int> maxManualSnapshots = const Value.absent(),
                Value<bool> isWatchModeEnabled = const Value.absent(),
                Value<bool> showRadiancePredictions = const Value.absent(),
                Value<bool> collapseSidebar = const Value.absent(),
                Value<String?> lastActiveAccountId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsTableCompanion.insert(
                id: id,
                isDarkMode: isDarkMode,
                themeMode: themeMode,
                language: language,
                customGenshinPath: customGenshinPath,
                isAutoBackupEnabled: isAutoBackupEnabled,
                maxManualSnapshots: maxManualSnapshots,
                isWatchModeEnabled: isWatchModeEnabled,
                showRadiancePredictions: showRadiancePredictions,
                collapseSidebar: collapseSidebar,
                lastActiveAccountId: lastActiveAccountId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTableTable,
      SettingsEntry,
      $$SettingsTableTableFilterComposer,
      $$SettingsTableTableOrderingComposer,
      $$SettingsTableTableAnnotationComposer,
      $$SettingsTableTableCreateCompanionBuilder,
      $$SettingsTableTableUpdateCompanionBuilder,
      (
        SettingsEntry,
        BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsEntry>,
      ),
      SettingsEntry,
      PrefetchHooks Function()
    >;
typedef $$BackupRecordsTableTableCreateCompanionBuilder =
    BackupRecordsTableCompanion Function({
      required String id,
      required DateTime timestamp,
      required String type,
      Value<int> accountsCount,
      Value<int> wishesCount,
      Value<int> fileSizeBytes,
      Value<String?> note,
      Value<String?> filePath,
      Value<int> rowid,
    });
typedef $$BackupRecordsTableTableUpdateCompanionBuilder =
    BackupRecordsTableCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<String> type,
      Value<int> accountsCount,
      Value<int> wishesCount,
      Value<int> fileSizeBytes,
      Value<String?> note,
      Value<String?> filePath,
      Value<int> rowid,
    });

class $$BackupRecordsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BackupRecordsTableTable> {
  $$BackupRecordsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accountsCount => $composableBuilder(
    column: $table.accountsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wishesCount => $composableBuilder(
    column: $table.wishesCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BackupRecordsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BackupRecordsTableTable> {
  $$BackupRecordsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accountsCount => $composableBuilder(
    column: $table.accountsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wishesCount => $composableBuilder(
    column: $table.wishesCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BackupRecordsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BackupRecordsTableTable> {
  $$BackupRecordsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get accountsCount => $composableBuilder(
    column: $table.accountsCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wishesCount => $composableBuilder(
    column: $table.wishesCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);
}

class $$BackupRecordsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BackupRecordsTableTable,
          BackupRecordEntry,
          $$BackupRecordsTableTableFilterComposer,
          $$BackupRecordsTableTableOrderingComposer,
          $$BackupRecordsTableTableAnnotationComposer,
          $$BackupRecordsTableTableCreateCompanionBuilder,
          $$BackupRecordsTableTableUpdateCompanionBuilder,
          (
            BackupRecordEntry,
            BaseReferences<
              _$AppDatabase,
              $BackupRecordsTableTable,
              BackupRecordEntry
            >,
          ),
          BackupRecordEntry,
          PrefetchHooks Function()
        > {
  $$BackupRecordsTableTableTableManager(
    _$AppDatabase db,
    $BackupRecordsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BackupRecordsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BackupRecordsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BackupRecordsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> accountsCount = const Value.absent(),
                Value<int> wishesCount = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BackupRecordsTableCompanion(
                id: id,
                timestamp: timestamp,
                type: type,
                accountsCount: accountsCount,
                wishesCount: wishesCount,
                fileSizeBytes: fileSizeBytes,
                note: note,
                filePath: filePath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                required String type,
                Value<int> accountsCount = const Value.absent(),
                Value<int> wishesCount = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BackupRecordsTableCompanion.insert(
                id: id,
                timestamp: timestamp,
                type: type,
                accountsCount: accountsCount,
                wishesCount: wishesCount,
                fileSizeBytes: fileSizeBytes,
                note: note,
                filePath: filePath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BackupRecordsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BackupRecordsTableTable,
      BackupRecordEntry,
      $$BackupRecordsTableTableFilterComposer,
      $$BackupRecordsTableTableOrderingComposer,
      $$BackupRecordsTableTableAnnotationComposer,
      $$BackupRecordsTableTableCreateCompanionBuilder,
      $$BackupRecordsTableTableUpdateCompanionBuilder,
      (
        BackupRecordEntry,
        BaseReferences<
          _$AppDatabase,
          $BackupRecordsTableTable,
          BackupRecordEntry
        >,
      ),
      BackupRecordEntry,
      PrefetchHooks Function()
    >;
typedef $$UgcRecordsTableTableCreateCompanionBuilder =
    UgcRecordsTableCompanion Function({
      required String id,
      required String uid,
      required String scheduleId,
      required String itemType,
      required String itemId,
      required String itemName,
      required String rankType,
      required DateTime timeUtc,
      required String originalLocalTime,
      required String opGachaType,
      required int timezone,
      Value<String?> lang,
      Value<String?> rawExtensionsJson,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$UgcRecordsTableTableUpdateCompanionBuilder =
    UgcRecordsTableCompanion Function({
      Value<String> id,
      Value<String> uid,
      Value<String> scheduleId,
      Value<String> itemType,
      Value<String> itemId,
      Value<String> itemName,
      Value<String> rankType,
      Value<DateTime> timeUtc,
      Value<String> originalLocalTime,
      Value<String> opGachaType,
      Value<int> timezone,
      Value<String?> lang,
      Value<String?> rawExtensionsJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$UgcRecordsTableTableFilterComposer
    extends Composer<_$AppDatabase, $UgcRecordsTableTable> {
  $$UgcRecordsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleId => $composableBuilder(
    column: $table.scheduleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rankType => $composableBuilder(
    column: $table.rankType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timeUtc => $composableBuilder(
    column: $table.timeUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalLocalTime => $composableBuilder(
    column: $table.originalLocalTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opGachaType => $composableBuilder(
    column: $table.opGachaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawExtensionsJson => $composableBuilder(
    column: $table.rawExtensionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UgcRecordsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UgcRecordsTableTable> {
  $$UgcRecordsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleId => $composableBuilder(
    column: $table.scheduleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rankType => $composableBuilder(
    column: $table.rankType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timeUtc => $composableBuilder(
    column: $table.timeUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalLocalTime => $composableBuilder(
    column: $table.originalLocalTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opGachaType => $composableBuilder(
    column: $table.opGachaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawExtensionsJson => $composableBuilder(
    column: $table.rawExtensionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UgcRecordsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UgcRecordsTableTable> {
  $$UgcRecordsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get scheduleId => $composableBuilder(
    column: $table.scheduleId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get itemName =>
      $composableBuilder(column: $table.itemName, builder: (column) => column);

  GeneratedColumn<String> get rankType =>
      $composableBuilder(column: $table.rankType, builder: (column) => column);

  GeneratedColumn<DateTime> get timeUtc =>
      $composableBuilder(column: $table.timeUtc, builder: (column) => column);

  GeneratedColumn<String> get originalLocalTime => $composableBuilder(
    column: $table.originalLocalTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get opGachaType => $composableBuilder(
    column: $table.opGachaType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumn<String> get rawExtensionsJson => $composableBuilder(
    column: $table.rawExtensionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UgcRecordsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UgcRecordsTableTable,
          UgcRecordEntry,
          $$UgcRecordsTableTableFilterComposer,
          $$UgcRecordsTableTableOrderingComposer,
          $$UgcRecordsTableTableAnnotationComposer,
          $$UgcRecordsTableTableCreateCompanionBuilder,
          $$UgcRecordsTableTableUpdateCompanionBuilder,
          (
            UgcRecordEntry,
            BaseReferences<
              _$AppDatabase,
              $UgcRecordsTableTable,
              UgcRecordEntry
            >,
          ),
          UgcRecordEntry,
          PrefetchHooks Function()
        > {
  $$UgcRecordsTableTableTableManager(
    _$AppDatabase db,
    $UgcRecordsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UgcRecordsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UgcRecordsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UgcRecordsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<String> scheduleId = const Value.absent(),
                Value<String> itemType = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> itemName = const Value.absent(),
                Value<String> rankType = const Value.absent(),
                Value<DateTime> timeUtc = const Value.absent(),
                Value<String> originalLocalTime = const Value.absent(),
                Value<String> opGachaType = const Value.absent(),
                Value<int> timezone = const Value.absent(),
                Value<String?> lang = const Value.absent(),
                Value<String?> rawExtensionsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UgcRecordsTableCompanion(
                id: id,
                uid: uid,
                scheduleId: scheduleId,
                itemType: itemType,
                itemId: itemId,
                itemName: itemName,
                rankType: rankType,
                timeUtc: timeUtc,
                originalLocalTime: originalLocalTime,
                opGachaType: opGachaType,
                timezone: timezone,
                lang: lang,
                rawExtensionsJson: rawExtensionsJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String uid,
                required String scheduleId,
                required String itemType,
                required String itemId,
                required String itemName,
                required String rankType,
                required DateTime timeUtc,
                required String originalLocalTime,
                required String opGachaType,
                required int timezone,
                Value<String?> lang = const Value.absent(),
                Value<String?> rawExtensionsJson = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => UgcRecordsTableCompanion.insert(
                id: id,
                uid: uid,
                scheduleId: scheduleId,
                itemType: itemType,
                itemId: itemId,
                itemName: itemName,
                rankType: rankType,
                timeUtc: timeUtc,
                originalLocalTime: originalLocalTime,
                opGachaType: opGachaType,
                timezone: timezone,
                lang: lang,
                rawExtensionsJson: rawExtensionsJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UgcRecordsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UgcRecordsTableTable,
      UgcRecordEntry,
      $$UgcRecordsTableTableFilterComposer,
      $$UgcRecordsTableTableOrderingComposer,
      $$UgcRecordsTableTableAnnotationComposer,
      $$UgcRecordsTableTableCreateCompanionBuilder,
      $$UgcRecordsTableTableUpdateCompanionBuilder,
      (
        UgcRecordEntry,
        BaseReferences<_$AppDatabase, $UgcRecordsTableTable, UgcRecordEntry>,
      ),
      UgcRecordEntry,
      PrefetchHooks Function()
    >;
typedef $$WeaponFateStatesTableTableCreateCompanionBuilder =
    WeaponFateStatesTableCompanion Function({
      required String accountId,
      required String bannerId,
      required int fatePoints,
      Value<String?> selectedWeaponItemId,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WeaponFateStatesTableTableUpdateCompanionBuilder =
    WeaponFateStatesTableCompanion Function({
      Value<String> accountId,
      Value<String> bannerId,
      Value<int> fatePoints,
      Value<String?> selectedWeaponItemId,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WeaponFateStatesTableTableFilterComposer
    extends Composer<_$AppDatabase, $WeaponFateStatesTableTable> {
  $$WeaponFateStatesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerId => $composableBuilder(
    column: $table.bannerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fatePoints => $composableBuilder(
    column: $table.fatePoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedWeaponItemId => $composableBuilder(
    column: $table.selectedWeaponItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeaponFateStatesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WeaponFateStatesTableTable> {
  $$WeaponFateStatesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerId => $composableBuilder(
    column: $table.bannerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fatePoints => $composableBuilder(
    column: $table.fatePoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedWeaponItemId => $composableBuilder(
    column: $table.selectedWeaponItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeaponFateStatesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeaponFateStatesTableTable> {
  $$WeaponFateStatesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get bannerId =>
      $composableBuilder(column: $table.bannerId, builder: (column) => column);

  GeneratedColumn<int> get fatePoints => $composableBuilder(
    column: $table.fatePoints,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedWeaponItemId => $composableBuilder(
    column: $table.selectedWeaponItemId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WeaponFateStatesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeaponFateStatesTableTable,
          WeaponFateStateEntry,
          $$WeaponFateStatesTableTableFilterComposer,
          $$WeaponFateStatesTableTableOrderingComposer,
          $$WeaponFateStatesTableTableAnnotationComposer,
          $$WeaponFateStatesTableTableCreateCompanionBuilder,
          $$WeaponFateStatesTableTableUpdateCompanionBuilder,
          (
            WeaponFateStateEntry,
            BaseReferences<
              _$AppDatabase,
              $WeaponFateStatesTableTable,
              WeaponFateStateEntry
            >,
          ),
          WeaponFateStateEntry,
          PrefetchHooks Function()
        > {
  $$WeaponFateStatesTableTableTableManager(
    _$AppDatabase db,
    $WeaponFateStatesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeaponFateStatesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WeaponFateStatesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WeaponFateStatesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> bannerId = const Value.absent(),
                Value<int> fatePoints = const Value.absent(),
                Value<String?> selectedWeaponItemId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeaponFateStatesTableCompanion(
                accountId: accountId,
                bannerId: bannerId,
                fatePoints: fatePoints,
                selectedWeaponItemId: selectedWeaponItemId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String bannerId,
                required int fatePoints,
                Value<String?> selectedWeaponItemId = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WeaponFateStatesTableCompanion.insert(
                accountId: accountId,
                bannerId: bannerId,
                fatePoints: fatePoints,
                selectedWeaponItemId: selectedWeaponItemId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeaponFateStatesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeaponFateStatesTableTable,
      WeaponFateStateEntry,
      $$WeaponFateStatesTableTableFilterComposer,
      $$WeaponFateStatesTableTableOrderingComposer,
      $$WeaponFateStatesTableTableAnnotationComposer,
      $$WeaponFateStatesTableTableCreateCompanionBuilder,
      $$WeaponFateStatesTableTableUpdateCompanionBuilder,
      (
        WeaponFateStateEntry,
        BaseReferences<
          _$AppDatabase,
          $WeaponFateStatesTableTable,
          WeaponFateStateEntry
        >,
      ),
      WeaponFateStateEntry,
      PrefetchHooks Function()
    >;
typedef $$WishSyncCheckpointsTableTableCreateCompanionBuilder =
    WishSyncCheckpointsTableCompanion Function({
      required String accountId,
      required String gachaType,
      Value<String?> anchorWishId,
      Value<DateTime?> anchorWishTime,
      Value<String?> oldestRemoteWishId,
      Value<DateTime?> oldestRemoteWishTime,
      required DateTime lastSuccessfulSyncAt,
      Value<DateTime?> lastFullScanAt,
      Value<bool> remoteWindowExhausted,
      Value<int> knownRemoteCount,
      required String manifestDigest,
      Value<int> incrementalRuns,
      Value<String?> unresolvedGapDigest,
      Value<int> unresolvedGapCount,
      Value<int> rowid,
    });
typedef $$WishSyncCheckpointsTableTableUpdateCompanionBuilder =
    WishSyncCheckpointsTableCompanion Function({
      Value<String> accountId,
      Value<String> gachaType,
      Value<String?> anchorWishId,
      Value<DateTime?> anchorWishTime,
      Value<String?> oldestRemoteWishId,
      Value<DateTime?> oldestRemoteWishTime,
      Value<DateTime> lastSuccessfulSyncAt,
      Value<DateTime?> lastFullScanAt,
      Value<bool> remoteWindowExhausted,
      Value<int> knownRemoteCount,
      Value<String> manifestDigest,
      Value<int> incrementalRuns,
      Value<String?> unresolvedGapDigest,
      Value<int> unresolvedGapCount,
      Value<int> rowid,
    });

final class $$WishSyncCheckpointsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WishSyncCheckpointsTableTable,
          WishSyncCheckpointEntry
        > {
  $$WishSyncCheckpointsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTableTable _accountIdTable(_$AppDatabase db) =>
      db.accountsTable.createAlias(
        $_aliasNameGenerator(
          db.wishSyncCheckpointsTable.accountId,
          db.accountsTable.id,
        ),
      );

  $$AccountsTableTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableTableManager(
      $_db,
      $_db.accountsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WishSyncCheckpointsTableTableFilterComposer
    extends Composer<_$AppDatabase, $WishSyncCheckpointsTableTable> {
  $$WishSyncCheckpointsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gachaType => $composableBuilder(
    column: $table.gachaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorWishId => $composableBuilder(
    column: $table.anchorWishId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get anchorWishTime => $composableBuilder(
    column: $table.anchorWishTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oldestRemoteWishId => $composableBuilder(
    column: $table.oldestRemoteWishId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get oldestRemoteWishTime => $composableBuilder(
    column: $table.oldestRemoteWishTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessfulSyncAt => $composableBuilder(
    column: $table.lastSuccessfulSyncAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastFullScanAt => $composableBuilder(
    column: $table.lastFullScanAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remoteWindowExhausted => $composableBuilder(
    column: $table.remoteWindowExhausted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get knownRemoteCount => $composableBuilder(
    column: $table.knownRemoteCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manifestDigest => $composableBuilder(
    column: $table.manifestDigest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incrementalRuns => $composableBuilder(
    column: $table.incrementalRuns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unresolvedGapDigest => $composableBuilder(
    column: $table.unresolvedGapDigest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unresolvedGapCount => $composableBuilder(
    column: $table.unresolvedGapCount,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableTableFilterComposer get accountId {
    final $$AccountsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableFilterComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WishSyncCheckpointsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WishSyncCheckpointsTableTable> {
  $$WishSyncCheckpointsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gachaType => $composableBuilder(
    column: $table.gachaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorWishId => $composableBuilder(
    column: $table.anchorWishId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get anchorWishTime => $composableBuilder(
    column: $table.anchorWishTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oldestRemoteWishId => $composableBuilder(
    column: $table.oldestRemoteWishId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get oldestRemoteWishTime => $composableBuilder(
    column: $table.oldestRemoteWishTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessfulSyncAt => $composableBuilder(
    column: $table.lastSuccessfulSyncAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastFullScanAt => $composableBuilder(
    column: $table.lastFullScanAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remoteWindowExhausted => $composableBuilder(
    column: $table.remoteWindowExhausted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get knownRemoteCount => $composableBuilder(
    column: $table.knownRemoteCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manifestDigest => $composableBuilder(
    column: $table.manifestDigest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incrementalRuns => $composableBuilder(
    column: $table.incrementalRuns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unresolvedGapDigest => $composableBuilder(
    column: $table.unresolvedGapDigest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unresolvedGapCount => $composableBuilder(
    column: $table.unresolvedGapCount,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableTableOrderingComposer get accountId {
    final $$AccountsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableOrderingComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WishSyncCheckpointsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WishSyncCheckpointsTableTable> {
  $$WishSyncCheckpointsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gachaType =>
      $composableBuilder(column: $table.gachaType, builder: (column) => column);

  GeneratedColumn<String> get anchorWishId => $composableBuilder(
    column: $table.anchorWishId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get anchorWishTime => $composableBuilder(
    column: $table.anchorWishTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get oldestRemoteWishId => $composableBuilder(
    column: $table.oldestRemoteWishId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get oldestRemoteWishTime => $composableBuilder(
    column: $table.oldestRemoteWishTime,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSuccessfulSyncAt => $composableBuilder(
    column: $table.lastSuccessfulSyncAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastFullScanAt => $composableBuilder(
    column: $table.lastFullScanAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get remoteWindowExhausted => $composableBuilder(
    column: $table.remoteWindowExhausted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get knownRemoteCount => $composableBuilder(
    column: $table.knownRemoteCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manifestDigest => $composableBuilder(
    column: $table.manifestDigest,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incrementalRuns => $composableBuilder(
    column: $table.incrementalRuns,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unresolvedGapDigest => $composableBuilder(
    column: $table.unresolvedGapDigest,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unresolvedGapCount => $composableBuilder(
    column: $table.unresolvedGapCount,
    builder: (column) => column,
  );

  $$AccountsTableTableAnnotationComposer get accountId {
    final $$AccountsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WishSyncCheckpointsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WishSyncCheckpointsTableTable,
          WishSyncCheckpointEntry,
          $$WishSyncCheckpointsTableTableFilterComposer,
          $$WishSyncCheckpointsTableTableOrderingComposer,
          $$WishSyncCheckpointsTableTableAnnotationComposer,
          $$WishSyncCheckpointsTableTableCreateCompanionBuilder,
          $$WishSyncCheckpointsTableTableUpdateCompanionBuilder,
          (WishSyncCheckpointEntry, $$WishSyncCheckpointsTableTableReferences),
          WishSyncCheckpointEntry,
          PrefetchHooks Function({bool accountId})
        > {
  $$WishSyncCheckpointsTableTableTableManager(
    _$AppDatabase db,
    $WishSyncCheckpointsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WishSyncCheckpointsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WishSyncCheckpointsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WishSyncCheckpointsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> gachaType = const Value.absent(),
                Value<String?> anchorWishId = const Value.absent(),
                Value<DateTime?> anchorWishTime = const Value.absent(),
                Value<String?> oldestRemoteWishId = const Value.absent(),
                Value<DateTime?> oldestRemoteWishTime = const Value.absent(),
                Value<DateTime> lastSuccessfulSyncAt = const Value.absent(),
                Value<DateTime?> lastFullScanAt = const Value.absent(),
                Value<bool> remoteWindowExhausted = const Value.absent(),
                Value<int> knownRemoteCount = const Value.absent(),
                Value<String> manifestDigest = const Value.absent(),
                Value<int> incrementalRuns = const Value.absent(),
                Value<String?> unresolvedGapDigest = const Value.absent(),
                Value<int> unresolvedGapCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WishSyncCheckpointsTableCompanion(
                accountId: accountId,
                gachaType: gachaType,
                anchorWishId: anchorWishId,
                anchorWishTime: anchorWishTime,
                oldestRemoteWishId: oldestRemoteWishId,
                oldestRemoteWishTime: oldestRemoteWishTime,
                lastSuccessfulSyncAt: lastSuccessfulSyncAt,
                lastFullScanAt: lastFullScanAt,
                remoteWindowExhausted: remoteWindowExhausted,
                knownRemoteCount: knownRemoteCount,
                manifestDigest: manifestDigest,
                incrementalRuns: incrementalRuns,
                unresolvedGapDigest: unresolvedGapDigest,
                unresolvedGapCount: unresolvedGapCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String gachaType,
                Value<String?> anchorWishId = const Value.absent(),
                Value<DateTime?> anchorWishTime = const Value.absent(),
                Value<String?> oldestRemoteWishId = const Value.absent(),
                Value<DateTime?> oldestRemoteWishTime = const Value.absent(),
                required DateTime lastSuccessfulSyncAt,
                Value<DateTime?> lastFullScanAt = const Value.absent(),
                Value<bool> remoteWindowExhausted = const Value.absent(),
                Value<int> knownRemoteCount = const Value.absent(),
                required String manifestDigest,
                Value<int> incrementalRuns = const Value.absent(),
                Value<String?> unresolvedGapDigest = const Value.absent(),
                Value<int> unresolvedGapCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WishSyncCheckpointsTableCompanion.insert(
                accountId: accountId,
                gachaType: gachaType,
                anchorWishId: anchorWishId,
                anchorWishTime: anchorWishTime,
                oldestRemoteWishId: oldestRemoteWishId,
                oldestRemoteWishTime: oldestRemoteWishTime,
                lastSuccessfulSyncAt: lastSuccessfulSyncAt,
                lastFullScanAt: lastFullScanAt,
                remoteWindowExhausted: remoteWindowExhausted,
                knownRemoteCount: knownRemoteCount,
                manifestDigest: manifestDigest,
                incrementalRuns: incrementalRuns,
                unresolvedGapDigest: unresolvedGapDigest,
                unresolvedGapCount: unresolvedGapCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WishSyncCheckpointsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable:
                            $$WishSyncCheckpointsTableTableReferences
                                ._accountIdTable(db),
                        referencedColumn:
                            $$WishSyncCheckpointsTableTableReferences
                                ._accountIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WishSyncCheckpointsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WishSyncCheckpointsTableTable,
      WishSyncCheckpointEntry,
      $$WishSyncCheckpointsTableTableFilterComposer,
      $$WishSyncCheckpointsTableTableOrderingComposer,
      $$WishSyncCheckpointsTableTableAnnotationComposer,
      $$WishSyncCheckpointsTableTableCreateCompanionBuilder,
      $$WishSyncCheckpointsTableTableUpdateCompanionBuilder,
      (WishSyncCheckpointEntry, $$WishSyncCheckpointsTableTableReferences),
      WishSyncCheckpointEntry,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$WishSyncManifestTableTableCreateCompanionBuilder =
    WishSyncManifestTableCompanion Function({
      required String accountId,
      required String gachaType,
      required String externalWishId,
      required DateTime wishTime,
      required DateTime firstObservedAt,
      required DateTime lastObservedAt,
      Value<int> rowid,
    });
typedef $$WishSyncManifestTableTableUpdateCompanionBuilder =
    WishSyncManifestTableCompanion Function({
      Value<String> accountId,
      Value<String> gachaType,
      Value<String> externalWishId,
      Value<DateTime> wishTime,
      Value<DateTime> firstObservedAt,
      Value<DateTime> lastObservedAt,
      Value<int> rowid,
    });

final class $$WishSyncManifestTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WishSyncManifestTableTable,
          WishSyncManifestEntry
        > {
  $$WishSyncManifestTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTableTable _accountIdTable(_$AppDatabase db) =>
      db.accountsTable.createAlias(
        $_aliasNameGenerator(
          db.wishSyncManifestTable.accountId,
          db.accountsTable.id,
        ),
      );

  $$AccountsTableTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableTableManager(
      $_db,
      $_db.accountsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WishSyncManifestTableTableFilterComposer
    extends Composer<_$AppDatabase, $WishSyncManifestTableTable> {
  $$WishSyncManifestTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gachaType => $composableBuilder(
    column: $table.gachaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalWishId => $composableBuilder(
    column: $table.externalWishId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get wishTime => $composableBuilder(
    column: $table.wishTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstObservedAt => $composableBuilder(
    column: $table.firstObservedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastObservedAt => $composableBuilder(
    column: $table.lastObservedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableTableFilterComposer get accountId {
    final $$AccountsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableFilterComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WishSyncManifestTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WishSyncManifestTableTable> {
  $$WishSyncManifestTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gachaType => $composableBuilder(
    column: $table.gachaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalWishId => $composableBuilder(
    column: $table.externalWishId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get wishTime => $composableBuilder(
    column: $table.wishTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstObservedAt => $composableBuilder(
    column: $table.firstObservedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastObservedAt => $composableBuilder(
    column: $table.lastObservedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableTableOrderingComposer get accountId {
    final $$AccountsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableOrderingComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WishSyncManifestTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WishSyncManifestTableTable> {
  $$WishSyncManifestTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gachaType =>
      $composableBuilder(column: $table.gachaType, builder: (column) => column);

  GeneratedColumn<String> get externalWishId => $composableBuilder(
    column: $table.externalWishId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get wishTime =>
      $composableBuilder(column: $table.wishTime, builder: (column) => column);

  GeneratedColumn<DateTime> get firstObservedAt => $composableBuilder(
    column: $table.firstObservedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastObservedAt => $composableBuilder(
    column: $table.lastObservedAt,
    builder: (column) => column,
  );

  $$AccountsTableTableAnnotationComposer get accountId {
    final $$AccountsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WishSyncManifestTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WishSyncManifestTableTable,
          WishSyncManifestEntry,
          $$WishSyncManifestTableTableFilterComposer,
          $$WishSyncManifestTableTableOrderingComposer,
          $$WishSyncManifestTableTableAnnotationComposer,
          $$WishSyncManifestTableTableCreateCompanionBuilder,
          $$WishSyncManifestTableTableUpdateCompanionBuilder,
          (WishSyncManifestEntry, $$WishSyncManifestTableTableReferences),
          WishSyncManifestEntry,
          PrefetchHooks Function({bool accountId})
        > {
  $$WishSyncManifestTableTableTableManager(
    _$AppDatabase db,
    $WishSyncManifestTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WishSyncManifestTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WishSyncManifestTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WishSyncManifestTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> gachaType = const Value.absent(),
                Value<String> externalWishId = const Value.absent(),
                Value<DateTime> wishTime = const Value.absent(),
                Value<DateTime> firstObservedAt = const Value.absent(),
                Value<DateTime> lastObservedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WishSyncManifestTableCompanion(
                accountId: accountId,
                gachaType: gachaType,
                externalWishId: externalWishId,
                wishTime: wishTime,
                firstObservedAt: firstObservedAt,
                lastObservedAt: lastObservedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String gachaType,
                required String externalWishId,
                required DateTime wishTime,
                required DateTime firstObservedAt,
                required DateTime lastObservedAt,
                Value<int> rowid = const Value.absent(),
              }) => WishSyncManifestTableCompanion.insert(
                accountId: accountId,
                gachaType: gachaType,
                externalWishId: externalWishId,
                wishTime: wishTime,
                firstObservedAt: firstObservedAt,
                lastObservedAt: lastObservedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WishSyncManifestTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$WishSyncManifestTableTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$WishSyncManifestTableTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WishSyncManifestTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WishSyncManifestTableTable,
      WishSyncManifestEntry,
      $$WishSyncManifestTableTableFilterComposer,
      $$WishSyncManifestTableTableOrderingComposer,
      $$WishSyncManifestTableTableAnnotationComposer,
      $$WishSyncManifestTableTableCreateCompanionBuilder,
      $$WishSyncManifestTableTableUpdateCompanionBuilder,
      (WishSyncManifestEntry, $$WishSyncManifestTableTableReferences),
      WishSyncManifestEntry,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$WishAuthBindingsTableTableCreateCompanionBuilder =
    WishAuthBindingsTableCompanion Function({
      Value<String> gameId,
      required String authkeyFingerprint,
      required String uid,
      required DateTime lastValidatedAt,
      Value<int> rowid,
    });
typedef $$WishAuthBindingsTableTableUpdateCompanionBuilder =
    WishAuthBindingsTableCompanion Function({
      Value<String> gameId,
      Value<String> authkeyFingerprint,
      Value<String> uid,
      Value<DateTime> lastValidatedAt,
      Value<int> rowid,
    });

class $$WishAuthBindingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $WishAuthBindingsTableTable> {
  $$WishAuthBindingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authkeyFingerprint => $composableBuilder(
    column: $table.authkeyFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastValidatedAt => $composableBuilder(
    column: $table.lastValidatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WishAuthBindingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WishAuthBindingsTableTable> {
  $$WishAuthBindingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authkeyFingerprint => $composableBuilder(
    column: $table.authkeyFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastValidatedAt => $composableBuilder(
    column: $table.lastValidatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WishAuthBindingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WishAuthBindingsTableTable> {
  $$WishAuthBindingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<String> get authkeyFingerprint => $composableBuilder(
    column: $table.authkeyFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<DateTime> get lastValidatedAt => $composableBuilder(
    column: $table.lastValidatedAt,
    builder: (column) => column,
  );
}

class $$WishAuthBindingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WishAuthBindingsTableTable,
          WishAuthBindingEntry,
          $$WishAuthBindingsTableTableFilterComposer,
          $$WishAuthBindingsTableTableOrderingComposer,
          $$WishAuthBindingsTableTableAnnotationComposer,
          $$WishAuthBindingsTableTableCreateCompanionBuilder,
          $$WishAuthBindingsTableTableUpdateCompanionBuilder,
          (
            WishAuthBindingEntry,
            BaseReferences<
              _$AppDatabase,
              $WishAuthBindingsTableTable,
              WishAuthBindingEntry
            >,
          ),
          WishAuthBindingEntry,
          PrefetchHooks Function()
        > {
  $$WishAuthBindingsTableTableTableManager(
    _$AppDatabase db,
    $WishAuthBindingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WishAuthBindingsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WishAuthBindingsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WishAuthBindingsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> gameId = const Value.absent(),
                Value<String> authkeyFingerprint = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<DateTime> lastValidatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WishAuthBindingsTableCompanion(
                gameId: gameId,
                authkeyFingerprint: authkeyFingerprint,
                uid: uid,
                lastValidatedAt: lastValidatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> gameId = const Value.absent(),
                required String authkeyFingerprint,
                required String uid,
                required DateTime lastValidatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WishAuthBindingsTableCompanion.insert(
                gameId: gameId,
                authkeyFingerprint: authkeyFingerprint,
                uid: uid,
                lastValidatedAt: lastValidatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WishAuthBindingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WishAuthBindingsTableTable,
      WishAuthBindingEntry,
      $$WishAuthBindingsTableTableFilterComposer,
      $$WishAuthBindingsTableTableOrderingComposer,
      $$WishAuthBindingsTableTableAnnotationComposer,
      $$WishAuthBindingsTableTableCreateCompanionBuilder,
      $$WishAuthBindingsTableTableUpdateCompanionBuilder,
      (
        WishAuthBindingEntry,
        BaseReferences<
          _$AppDatabase,
          $WishAuthBindingsTableTable,
          WishAuthBindingEntry
        >,
      ),
      WishAuthBindingEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableTableManager get accountsTable =>
      $$AccountsTableTableTableManager(_db, _db.accountsTable);
  $$WishesTableTableTableManager get wishesTable =>
      $$WishesTableTableTableManager(_db, _db.wishesTable);
  $$ResourcesTableTableTableManager get resourcesTable =>
      $$ResourcesTableTableTableManager(_db, _db.resourcesTable);
  $$PlannerTargetsTableTableTableManager get plannerTargetsTable =>
      $$PlannerTargetsTableTableTableManager(_db, _db.plannerTargetsTable);
  $$IncomeSourcesTableTableTableManager get incomeSourcesTable =>
      $$IncomeSourcesTableTableTableManager(_db, _db.incomeSourcesTable);
  $$ImportSessionsTableTableTableManager get importSessionsTable =>
      $$ImportSessionsTableTableTableManager(_db, _db.importSessionsTable);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
  $$BackupRecordsTableTableTableManager get backupRecordsTable =>
      $$BackupRecordsTableTableTableManager(_db, _db.backupRecordsTable);
  $$UgcRecordsTableTableTableManager get ugcRecordsTable =>
      $$UgcRecordsTableTableTableManager(_db, _db.ugcRecordsTable);
  $$WeaponFateStatesTableTableTableManager get weaponFateStatesTable =>
      $$WeaponFateStatesTableTableTableManager(_db, _db.weaponFateStatesTable);
  $$WishSyncCheckpointsTableTableTableManager get wishSyncCheckpointsTable =>
      $$WishSyncCheckpointsTableTableTableManager(
        _db,
        _db.wishSyncCheckpointsTable,
      );
  $$WishSyncManifestTableTableTableManager get wishSyncManifestTable =>
      $$WishSyncManifestTableTableTableManager(_db, _db.wishSyncManifestTable);
  $$WishAuthBindingsTableTableTableManager get wishAuthBindingsTable =>
      $$WishAuthBindingsTableTableTableManager(_db, _db.wishAuthBindingsTable);
}
