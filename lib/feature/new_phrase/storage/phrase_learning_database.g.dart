// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phrase_learning_database.dart';

// ignore_for_file: type=lint
class $PhraseLearningItemsTable extends PhraseLearningItems
    with TableInfo<$PhraseLearningItemsTable, PhraseLearningItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhraseLearningItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedTermMeta = const VerificationMeta(
    'normalizedTerm',
  );
  @override
  late final GeneratedColumn<String> normalizedTerm = GeneratedColumn<String>(
    'normalized_term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _domainMeta = const VerificationMeta('domain');
  @override
  late final GeneratedColumn<String> domain = GeneratedColumn<String>(
    'domain',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usagePatternMeta = const VerificationMeta(
    'usagePattern',
  );
  @override
  late final GeneratedColumn<String> usagePattern = GeneratedColumn<String>(
    'usage_pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    category,
    normalizedTerm,
    term,
    level,
    domain,
    meaning,
    usagePattern,
    status,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'phrase_learning_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhraseLearningItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('normalized_term')) {
      context.handle(
        _normalizedTermMeta,
        normalizedTerm.isAcceptableOrUnknown(
          data['normalized_term']!,
          _normalizedTermMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedTermMeta);
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('domain')) {
      context.handle(
        _domainMeta,
        domain.isAcceptableOrUnknown(data['domain']!, _domainMeta),
      );
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('usage_pattern')) {
      context.handle(
        _usagePatternMeta,
        usagePattern.isAcceptableOrUnknown(
          data['usage_pattern']!,
          _usagePatternMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_usagePatternMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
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
  Set<GeneratedColumn> get $primaryKey => {category, normalizedTerm};
  @override
  PhraseLearningItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhraseLearningItem(
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      normalizedTerm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_term'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      domain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domain'],
      ),
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      usagePattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usage_pattern'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PhraseLearningItemsTable createAlias(String alias) {
    return $PhraseLearningItemsTable(attachedDatabase, alias);
  }
}

class PhraseLearningItem extends DataClass
    implements Insertable<PhraseLearningItem> {
  final String category;
  final String normalizedTerm;
  final String term;
  final String level;
  final String? domain;
  final String meaning;
  final String usagePattern;
  final String status;
  final DateTime updatedAt;
  const PhraseLearningItem({
    required this.category,
    required this.normalizedTerm,
    required this.term,
    required this.level,
    this.domain,
    required this.meaning,
    required this.usagePattern,
    required this.status,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category'] = Variable<String>(category);
    map['normalized_term'] = Variable<String>(normalizedTerm);
    map['term'] = Variable<String>(term);
    map['level'] = Variable<String>(level);
    if (!nullToAbsent || domain != null) {
      map['domain'] = Variable<String>(domain);
    }
    map['meaning'] = Variable<String>(meaning);
    map['usage_pattern'] = Variable<String>(usagePattern);
    map['status'] = Variable<String>(status);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PhraseLearningItemsCompanion toCompanion(bool nullToAbsent) {
    return PhraseLearningItemsCompanion(
      category: Value(category),
      normalizedTerm: Value(normalizedTerm),
      term: Value(term),
      level: Value(level),
      domain: domain == null && nullToAbsent
          ? const Value.absent()
          : Value(domain),
      meaning: Value(meaning),
      usagePattern: Value(usagePattern),
      status: Value(status),
      updatedAt: Value(updatedAt),
    );
  }

  factory PhraseLearningItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhraseLearningItem(
      category: serializer.fromJson<String>(json['category']),
      normalizedTerm: serializer.fromJson<String>(json['normalizedTerm']),
      term: serializer.fromJson<String>(json['term']),
      level: serializer.fromJson<String>(json['level']),
      domain: serializer.fromJson<String?>(json['domain']),
      meaning: serializer.fromJson<String>(json['meaning']),
      usagePattern: serializer.fromJson<String>(json['usagePattern']),
      status: serializer.fromJson<String>(json['status']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'category': serializer.toJson<String>(category),
      'normalizedTerm': serializer.toJson<String>(normalizedTerm),
      'term': serializer.toJson<String>(term),
      'level': serializer.toJson<String>(level),
      'domain': serializer.toJson<String?>(domain),
      'meaning': serializer.toJson<String>(meaning),
      'usagePattern': serializer.toJson<String>(usagePattern),
      'status': serializer.toJson<String>(status),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PhraseLearningItem copyWith({
    String? category,
    String? normalizedTerm,
    String? term,
    String? level,
    Value<String?> domain = const Value.absent(),
    String? meaning,
    String? usagePattern,
    String? status,
    DateTime? updatedAt,
  }) => PhraseLearningItem(
    category: category ?? this.category,
    normalizedTerm: normalizedTerm ?? this.normalizedTerm,
    term: term ?? this.term,
    level: level ?? this.level,
    domain: domain.present ? domain.value : this.domain,
    meaning: meaning ?? this.meaning,
    usagePattern: usagePattern ?? this.usagePattern,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PhraseLearningItem copyWithCompanion(PhraseLearningItemsCompanion data) {
    return PhraseLearningItem(
      category: data.category.present ? data.category.value : this.category,
      normalizedTerm: data.normalizedTerm.present
          ? data.normalizedTerm.value
          : this.normalizedTerm,
      term: data.term.present ? data.term.value : this.term,
      level: data.level.present ? data.level.value : this.level,
      domain: data.domain.present ? data.domain.value : this.domain,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      usagePattern: data.usagePattern.present
          ? data.usagePattern.value
          : this.usagePattern,
      status: data.status.present ? data.status.value : this.status,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhraseLearningItem(')
          ..write('category: $category, ')
          ..write('normalizedTerm: $normalizedTerm, ')
          ..write('term: $term, ')
          ..write('level: $level, ')
          ..write('domain: $domain, ')
          ..write('meaning: $meaning, ')
          ..write('usagePattern: $usagePattern, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    category,
    normalizedTerm,
    term,
    level,
    domain,
    meaning,
    usagePattern,
    status,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhraseLearningItem &&
          other.category == this.category &&
          other.normalizedTerm == this.normalizedTerm &&
          other.term == this.term &&
          other.level == this.level &&
          other.domain == this.domain &&
          other.meaning == this.meaning &&
          other.usagePattern == this.usagePattern &&
          other.status == this.status &&
          other.updatedAt == this.updatedAt);
}

class PhraseLearningItemsCompanion extends UpdateCompanion<PhraseLearningItem> {
  final Value<String> category;
  final Value<String> normalizedTerm;
  final Value<String> term;
  final Value<String> level;
  final Value<String?> domain;
  final Value<String> meaning;
  final Value<String> usagePattern;
  final Value<String> status;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PhraseLearningItemsCompanion({
    this.category = const Value.absent(),
    this.normalizedTerm = const Value.absent(),
    this.term = const Value.absent(),
    this.level = const Value.absent(),
    this.domain = const Value.absent(),
    this.meaning = const Value.absent(),
    this.usagePattern = const Value.absent(),
    this.status = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhraseLearningItemsCompanion.insert({
    required String category,
    required String normalizedTerm,
    required String term,
    required String level,
    this.domain = const Value.absent(),
    required String meaning,
    required String usagePattern,
    required String status,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : category = Value(category),
       normalizedTerm = Value(normalizedTerm),
       term = Value(term),
       level = Value(level),
       meaning = Value(meaning),
       usagePattern = Value(usagePattern),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<PhraseLearningItem> custom({
    Expression<String>? category,
    Expression<String>? normalizedTerm,
    Expression<String>? term,
    Expression<String>? level,
    Expression<String>? domain,
    Expression<String>? meaning,
    Expression<String>? usagePattern,
    Expression<String>? status,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (category != null) 'category': category,
      if (normalizedTerm != null) 'normalized_term': normalizedTerm,
      if (term != null) 'term': term,
      if (level != null) 'level': level,
      if (domain != null) 'domain': domain,
      if (meaning != null) 'meaning': meaning,
      if (usagePattern != null) 'usage_pattern': usagePattern,
      if (status != null) 'status': status,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhraseLearningItemsCompanion copyWith({
    Value<String>? category,
    Value<String>? normalizedTerm,
    Value<String>? term,
    Value<String>? level,
    Value<String?>? domain,
    Value<String>? meaning,
    Value<String>? usagePattern,
    Value<String>? status,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PhraseLearningItemsCompanion(
      category: category ?? this.category,
      normalizedTerm: normalizedTerm ?? this.normalizedTerm,
      term: term ?? this.term,
      level: level ?? this.level,
      domain: domain ?? this.domain,
      meaning: meaning ?? this.meaning,
      usagePattern: usagePattern ?? this.usagePattern,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (normalizedTerm.present) {
      map['normalized_term'] = Variable<String>(normalizedTerm.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (domain.present) {
      map['domain'] = Variable<String>(domain.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (usagePattern.present) {
      map['usage_pattern'] = Variable<String>(usagePattern.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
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
    return (StringBuffer('PhraseLearningItemsCompanion(')
          ..write('category: $category, ')
          ..write('normalizedTerm: $normalizedTerm, ')
          ..write('term: $term, ')
          ..write('level: $level, ')
          ..write('domain: $domain, ')
          ..write('meaning: $meaning, ')
          ..write('usagePattern: $usagePattern, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$PhraseLearningDatabase extends GeneratedDatabase {
  _$PhraseLearningDatabase(QueryExecutor e) : super(e);
  $PhraseLearningDatabaseManager get managers =>
      $PhraseLearningDatabaseManager(this);
  late final $PhraseLearningItemsTable phraseLearningItems =
      $PhraseLearningItemsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [phraseLearningItems];
}

typedef $$PhraseLearningItemsTableCreateCompanionBuilder =
    PhraseLearningItemsCompanion Function({
      required String category,
      required String normalizedTerm,
      required String term,
      required String level,
      Value<String?> domain,
      required String meaning,
      required String usagePattern,
      required String status,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PhraseLearningItemsTableUpdateCompanionBuilder =
    PhraseLearningItemsCompanion Function({
      Value<String> category,
      Value<String> normalizedTerm,
      Value<String> term,
      Value<String> level,
      Value<String?> domain,
      Value<String> meaning,
      Value<String> usagePattern,
      Value<String> status,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PhraseLearningItemsTableFilterComposer
    extends Composer<_$PhraseLearningDatabase, $PhraseLearningItemsTable> {
  $$PhraseLearningItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedTerm => $composableBuilder(
    column: $table.normalizedTerm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usagePattern => $composableBuilder(
    column: $table.usagePattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PhraseLearningItemsTableOrderingComposer
    extends Composer<_$PhraseLearningDatabase, $PhraseLearningItemsTable> {
  $$PhraseLearningItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedTerm => $composableBuilder(
    column: $table.normalizedTerm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usagePattern => $composableBuilder(
    column: $table.usagePattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PhraseLearningItemsTableAnnotationComposer
    extends Composer<_$PhraseLearningDatabase, $PhraseLearningItemsTable> {
  $$PhraseLearningItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get normalizedTerm => $composableBuilder(
    column: $table.normalizedTerm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get domain =>
      $composableBuilder(column: $table.domain, builder: (column) => column);

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get usagePattern => $composableBuilder(
    column: $table.usagePattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PhraseLearningItemsTableTableManager
    extends
        RootTableManager<
          _$PhraseLearningDatabase,
          $PhraseLearningItemsTable,
          PhraseLearningItem,
          $$PhraseLearningItemsTableFilterComposer,
          $$PhraseLearningItemsTableOrderingComposer,
          $$PhraseLearningItemsTableAnnotationComposer,
          $$PhraseLearningItemsTableCreateCompanionBuilder,
          $$PhraseLearningItemsTableUpdateCompanionBuilder,
          (
            PhraseLearningItem,
            BaseReferences<
              _$PhraseLearningDatabase,
              $PhraseLearningItemsTable,
              PhraseLearningItem
            >,
          ),
          PhraseLearningItem,
          PrefetchHooks Function()
        > {
  $$PhraseLearningItemsTableTableManager(
    _$PhraseLearningDatabase db,
    $PhraseLearningItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhraseLearningItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhraseLearningItemsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PhraseLearningItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> category = const Value.absent(),
                Value<String> normalizedTerm = const Value.absent(),
                Value<String> term = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String?> domain = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<String> usagePattern = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhraseLearningItemsCompanion(
                category: category,
                normalizedTerm: normalizedTerm,
                term: term,
                level: level,
                domain: domain,
                meaning: meaning,
                usagePattern: usagePattern,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String category,
                required String normalizedTerm,
                required String term,
                required String level,
                Value<String?> domain = const Value.absent(),
                required String meaning,
                required String usagePattern,
                required String status,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PhraseLearningItemsCompanion.insert(
                category: category,
                normalizedTerm: normalizedTerm,
                term: term,
                level: level,
                domain: domain,
                meaning: meaning,
                usagePattern: usagePattern,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhraseLearningItemsTable, PhraseLearningItem>(
                    table,
                  ),
                  BaseReferences<
                    _$PhraseLearningDatabase,
                    $PhraseLearningItemsTable,
                    PhraseLearningItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PhraseLearningItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$PhraseLearningDatabase,
      $PhraseLearningItemsTable,
      PhraseLearningItem,
      $$PhraseLearningItemsTableFilterComposer,
      $$PhraseLearningItemsTableOrderingComposer,
      $$PhraseLearningItemsTableAnnotationComposer,
      $$PhraseLearningItemsTableCreateCompanionBuilder,
      $$PhraseLearningItemsTableUpdateCompanionBuilder,
      (
        PhraseLearningItem,
        BaseReferences<
          _$PhraseLearningDatabase,
          $PhraseLearningItemsTable,
          PhraseLearningItem
        >,
      ),
      PhraseLearningItem,
      PrefetchHooks Function()
    >;

class $PhraseLearningDatabaseManager {
  final _$PhraseLearningDatabase _db;
  $PhraseLearningDatabaseManager(this._db);
  $$PhraseLearningItemsTableTableManager get phraseLearningItems =>
      $$PhraseLearningItemsTableTableManager(_db, _db.phraseLearningItems);
}
