// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ThemeEntityTable extends ThemeEntity
    with TableInfo<$ThemeEntityTable, ThemeEntityData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThemeEntityTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ThemeMode, String> themeMode =
      GeneratedColumn<String>(
        'theme_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ThemeMode>($ThemeEntityTable.$converterthemeMode);
  @override
  late final GeneratedColumnWithTypeConverter<FlexScheme, String> scheme =
      GeneratedColumn<String>(
        'scheme',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FlexScheme>($ThemeEntityTable.$converterscheme);
  @override
  late final GeneratedColumnWithTypeConverter<VisualDensityType, String>
  flexSchemeVisualDensity =
      GeneratedColumn<String>(
        'flex_scheme_visual_density',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<VisualDensityType>(
        $ThemeEntityTable.$converterflexSchemeVisualDensity,
      );
  static const VerificationMeta _trueBlackMeta = const VerificationMeta(
    'trueBlack',
  );
  @override
  late final GeneratedColumn<bool> trueBlack = GeneratedColumn<bool>(
    'true_black',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("true_black" IN (0, 1))',
    ),
  );
  static const VerificationMeta _denseTextFieldsMeta = const VerificationMeta(
    'denseTextFields',
  );
  @override
  late final GeneratedColumn<bool> denseTextFields = GeneratedColumn<bool>(
    'dense_text_fields',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dense_text_fields" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themeMode,
    scheme,
    flexSchemeVisualDensity,
    trueBlack,
    denseTextFields,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'theme_entity';
  @override
  VerificationContext validateIntegrity(
    Insertable<ThemeEntityData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('true_black')) {
      context.handle(
        _trueBlackMeta,
        trueBlack.isAcceptableOrUnknown(data['true_black']!, _trueBlackMeta),
      );
    } else if (isInserting) {
      context.missing(_trueBlackMeta);
    }
    if (data.containsKey('dense_text_fields')) {
      context.handle(
        _denseTextFieldsMeta,
        denseTextFields.isAcceptableOrUnknown(
          data['dense_text_fields']!,
          _denseTextFieldsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_denseTextFieldsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ThemeEntityData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ThemeEntityData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themeMode: $ThemeEntityTable.$converterthemeMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme_mode'],
        )!,
      ),
      scheme: $ThemeEntityTable.$converterscheme.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}scheme'],
        )!,
      ),
      flexSchemeVisualDensity: $ThemeEntityTable
          .$converterflexSchemeVisualDensity
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}flex_scheme_visual_density'],
            )!,
          ),
      trueBlack: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}true_black'],
      )!,
      denseTextFields: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dense_text_fields'],
      )!,
    );
  }

  @override
  $ThemeEntityTable createAlias(String alias) {
    return $ThemeEntityTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ThemeMode, String, String> $converterthemeMode =
      const EnumNameConverter<ThemeMode>(ThemeMode.values);
  static JsonTypeConverter2<FlexScheme, String, String> $converterscheme =
      const EnumNameConverter<FlexScheme>(FlexScheme.values);
  static JsonTypeConverter2<VisualDensityType, String, String>
  $converterflexSchemeVisualDensity =
      const EnumNameConverter<VisualDensityType>(VisualDensityType.values);
}

class ThemeEntityData extends DataClass implements Insertable<ThemeEntityData> {
  final int id;
  final ThemeMode themeMode;
  final FlexScheme scheme;
  final VisualDensityType flexSchemeVisualDensity;
  final bool trueBlack;
  final bool denseTextFields;
  const ThemeEntityData({
    required this.id,
    required this.themeMode,
    required this.scheme,
    required this.flexSchemeVisualDensity,
    required this.trueBlack,
    required this.denseTextFields,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['theme_mode'] = Variable<String>(
        $ThemeEntityTable.$converterthemeMode.toSql(themeMode),
      );
    }
    {
      map['scheme'] = Variable<String>(
        $ThemeEntityTable.$converterscheme.toSql(scheme),
      );
    }
    {
      map['flex_scheme_visual_density'] = Variable<String>(
        $ThemeEntityTable.$converterflexSchemeVisualDensity.toSql(
          flexSchemeVisualDensity,
        ),
      );
    }
    map['true_black'] = Variable<bool>(trueBlack);
    map['dense_text_fields'] = Variable<bool>(denseTextFields);
    return map;
  }

  ThemeEntityCompanion toCompanion(bool nullToAbsent) {
    return ThemeEntityCompanion(
      id: Value(id),
      themeMode: Value(themeMode),
      scheme: Value(scheme),
      flexSchemeVisualDensity: Value(flexSchemeVisualDensity),
      trueBlack: Value(trueBlack),
      denseTextFields: Value(denseTextFields),
    );
  }

  factory ThemeEntityData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ThemeEntityData(
      id: serializer.fromJson<int>(json['id']),
      themeMode: $ThemeEntityTable.$converterthemeMode.fromJson(
        serializer.fromJson<String>(json['themeMode']),
      ),
      scheme: $ThemeEntityTable.$converterscheme.fromJson(
        serializer.fromJson<String>(json['scheme']),
      ),
      flexSchemeVisualDensity: $ThemeEntityTable
          .$converterflexSchemeVisualDensity
          .fromJson(
            serializer.fromJson<String>(json['flexSchemeVisualDensity']),
          ),
      trueBlack: serializer.fromJson<bool>(json['trueBlack']),
      denseTextFields: serializer.fromJson<bool>(json['denseTextFields']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themeMode': serializer.toJson<String>(
        $ThemeEntityTable.$converterthemeMode.toJson(themeMode),
      ),
      'scheme': serializer.toJson<String>(
        $ThemeEntityTable.$converterscheme.toJson(scheme),
      ),
      'flexSchemeVisualDensity': serializer.toJson<String>(
        $ThemeEntityTable.$converterflexSchemeVisualDensity.toJson(
          flexSchemeVisualDensity,
        ),
      ),
      'trueBlack': serializer.toJson<bool>(trueBlack),
      'denseTextFields': serializer.toJson<bool>(denseTextFields),
    };
  }

  ThemeEntityData copyWith({
    int? id,
    ThemeMode? themeMode,
    FlexScheme? scheme,
    VisualDensityType? flexSchemeVisualDensity,
    bool? trueBlack,
    bool? denseTextFields,
  }) => ThemeEntityData(
    id: id ?? this.id,
    themeMode: themeMode ?? this.themeMode,
    scheme: scheme ?? this.scheme,
    flexSchemeVisualDensity:
        flexSchemeVisualDensity ?? this.flexSchemeVisualDensity,
    trueBlack: trueBlack ?? this.trueBlack,
    denseTextFields: denseTextFields ?? this.denseTextFields,
  );
  ThemeEntityData copyWithCompanion(ThemeEntityCompanion data) {
    return ThemeEntityData(
      id: data.id.present ? data.id.value : this.id,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      scheme: data.scheme.present ? data.scheme.value : this.scheme,
      flexSchemeVisualDensity: data.flexSchemeVisualDensity.present
          ? data.flexSchemeVisualDensity.value
          : this.flexSchemeVisualDensity,
      trueBlack: data.trueBlack.present ? data.trueBlack.value : this.trueBlack,
      denseTextFields: data.denseTextFields.present
          ? data.denseTextFields.value
          : this.denseTextFields,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ThemeEntityData(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('scheme: $scheme, ')
          ..write('flexSchemeVisualDensity: $flexSchemeVisualDensity, ')
          ..write('trueBlack: $trueBlack, ')
          ..write('denseTextFields: $denseTextFields')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    themeMode,
    scheme,
    flexSchemeVisualDensity,
    trueBlack,
    denseTextFields,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ThemeEntityData &&
          other.id == this.id &&
          other.themeMode == this.themeMode &&
          other.scheme == this.scheme &&
          other.flexSchemeVisualDensity == this.flexSchemeVisualDensity &&
          other.trueBlack == this.trueBlack &&
          other.denseTextFields == this.denseTextFields);
}

class ThemeEntityCompanion extends UpdateCompanion<ThemeEntityData> {
  final Value<int> id;
  final Value<ThemeMode> themeMode;
  final Value<FlexScheme> scheme;
  final Value<VisualDensityType> flexSchemeVisualDensity;
  final Value<bool> trueBlack;
  final Value<bool> denseTextFields;
  const ThemeEntityCompanion({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.scheme = const Value.absent(),
    this.flexSchemeVisualDensity = const Value.absent(),
    this.trueBlack = const Value.absent(),
    this.denseTextFields = const Value.absent(),
  });
  ThemeEntityCompanion.insert({
    this.id = const Value.absent(),
    required ThemeMode themeMode,
    required FlexScheme scheme,
    required VisualDensityType flexSchemeVisualDensity,
    required bool trueBlack,
    required bool denseTextFields,
  }) : themeMode = Value(themeMode),
       scheme = Value(scheme),
       flexSchemeVisualDensity = Value(flexSchemeVisualDensity),
       trueBlack = Value(trueBlack),
       denseTextFields = Value(denseTextFields);
  static Insertable<ThemeEntityData> custom({
    Expression<int>? id,
    Expression<String>? themeMode,
    Expression<String>? scheme,
    Expression<String>? flexSchemeVisualDensity,
    Expression<bool>? trueBlack,
    Expression<bool>? denseTextFields,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeMode != null) 'theme_mode': themeMode,
      if (scheme != null) 'scheme': scheme,
      if (flexSchemeVisualDensity != null)
        'flex_scheme_visual_density': flexSchemeVisualDensity,
      if (trueBlack != null) 'true_black': trueBlack,
      if (denseTextFields != null) 'dense_text_fields': denseTextFields,
    });
  }

  ThemeEntityCompanion copyWith({
    Value<int>? id,
    Value<ThemeMode>? themeMode,
    Value<FlexScheme>? scheme,
    Value<VisualDensityType>? flexSchemeVisualDensity,
    Value<bool>? trueBlack,
    Value<bool>? denseTextFields,
  }) {
    return ThemeEntityCompanion(
      id: id ?? this.id,
      themeMode: themeMode ?? this.themeMode,
      scheme: scheme ?? this.scheme,
      flexSchemeVisualDensity:
          flexSchemeVisualDensity ?? this.flexSchemeVisualDensity,
      trueBlack: trueBlack ?? this.trueBlack,
      denseTextFields: denseTextFields ?? this.denseTextFields,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(
        $ThemeEntityTable.$converterthemeMode.toSql(themeMode.value),
      );
    }
    if (scheme.present) {
      map['scheme'] = Variable<String>(
        $ThemeEntityTable.$converterscheme.toSql(scheme.value),
      );
    }
    if (flexSchemeVisualDensity.present) {
      map['flex_scheme_visual_density'] = Variable<String>(
        $ThemeEntityTable.$converterflexSchemeVisualDensity.toSql(
          flexSchemeVisualDensity.value,
        ),
      );
    }
    if (trueBlack.present) {
      map['true_black'] = Variable<bool>(trueBlack.value);
    }
    if (denseTextFields.present) {
      map['dense_text_fields'] = Variable<bool>(denseTextFields.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ThemeEntityCompanion(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('scheme: $scheme, ')
          ..write('flexSchemeVisualDensity: $flexSchemeVisualDensity, ')
          ..write('trueBlack: $trueBlack, ')
          ..write('denseTextFields: $denseTextFields')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ThemeEntityTable themeEntity = $ThemeEntityTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [themeEntity];
}

typedef $$ThemeEntityTableCreateCompanionBuilder =
    ThemeEntityCompanion Function({
      Value<int> id,
      required ThemeMode themeMode,
      required FlexScheme scheme,
      required VisualDensityType flexSchemeVisualDensity,
      required bool trueBlack,
      required bool denseTextFields,
    });
typedef $$ThemeEntityTableUpdateCompanionBuilder =
    ThemeEntityCompanion Function({
      Value<int> id,
      Value<ThemeMode> themeMode,
      Value<FlexScheme> scheme,
      Value<VisualDensityType> flexSchemeVisualDensity,
      Value<bool> trueBlack,
      Value<bool> denseTextFields,
    });

class $$ThemeEntityTableFilterComposer
    extends Composer<_$AppDatabase, $ThemeEntityTable> {
  $$ThemeEntityTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ThemeMode, ThemeMode, String> get themeMode =>
      $composableBuilder(
        column: $table.themeMode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<FlexScheme, FlexScheme, String> get scheme =>
      $composableBuilder(
        column: $table.scheme,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<VisualDensityType, VisualDensityType, String>
  get flexSchemeVisualDensity => $composableBuilder(
    column: $table.flexSchemeVisualDensity,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get trueBlack => $composableBuilder(
    column: $table.trueBlack,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get denseTextFields => $composableBuilder(
    column: $table.denseTextFields,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ThemeEntityTableOrderingComposer
    extends Composer<_$AppDatabase, $ThemeEntityTable> {
  $$ThemeEntityTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheme => $composableBuilder(
    column: $table.scheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flexSchemeVisualDensity => $composableBuilder(
    column: $table.flexSchemeVisualDensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trueBlack => $composableBuilder(
    column: $table.trueBlack,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get denseTextFields => $composableBuilder(
    column: $table.denseTextFields,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ThemeEntityTableAnnotationComposer
    extends Composer<_$AppDatabase, $ThemeEntityTable> {
  $$ThemeEntityTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ThemeMode, String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FlexScheme, String> get scheme =>
      $composableBuilder(column: $table.scheme, builder: (column) => column);

  GeneratedColumnWithTypeConverter<VisualDensityType, String>
  get flexSchemeVisualDensity => $composableBuilder(
    column: $table.flexSchemeVisualDensity,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get trueBlack =>
      $composableBuilder(column: $table.trueBlack, builder: (column) => column);

  GeneratedColumn<bool> get denseTextFields => $composableBuilder(
    column: $table.denseTextFields,
    builder: (column) => column,
  );
}

class $$ThemeEntityTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ThemeEntityTable,
          ThemeEntityData,
          $$ThemeEntityTableFilterComposer,
          $$ThemeEntityTableOrderingComposer,
          $$ThemeEntityTableAnnotationComposer,
          $$ThemeEntityTableCreateCompanionBuilder,
          $$ThemeEntityTableUpdateCompanionBuilder,
          (
            ThemeEntityData,
            BaseReferences<_$AppDatabase, $ThemeEntityTable, ThemeEntityData>,
          ),
          ThemeEntityData,
          PrefetchHooks Function()
        > {
  $$ThemeEntityTableTableManager(_$AppDatabase db, $ThemeEntityTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ThemeEntityTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ThemeEntityTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ThemeEntityTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<ThemeMode> themeMode = const Value.absent(),
                Value<FlexScheme> scheme = const Value.absent(),
                Value<VisualDensityType> flexSchemeVisualDensity =
                    const Value.absent(),
                Value<bool> trueBlack = const Value.absent(),
                Value<bool> denseTextFields = const Value.absent(),
              }) => ThemeEntityCompanion(
                id: id,
                themeMode: themeMode,
                scheme: scheme,
                flexSchemeVisualDensity: flexSchemeVisualDensity,
                trueBlack: trueBlack,
                denseTextFields: denseTextFields,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required ThemeMode themeMode,
                required FlexScheme scheme,
                required VisualDensityType flexSchemeVisualDensity,
                required bool trueBlack,
                required bool denseTextFields,
              }) => ThemeEntityCompanion.insert(
                id: id,
                themeMode: themeMode,
                scheme: scheme,
                flexSchemeVisualDensity: flexSchemeVisualDensity,
                trueBlack: trueBlack,
                denseTextFields: denseTextFields,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ThemeEntityTable, ThemeEntityData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ThemeEntityTable,
                    ThemeEntityData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ThemeEntityTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ThemeEntityTable,
      ThemeEntityData,
      $$ThemeEntityTableFilterComposer,
      $$ThemeEntityTableOrderingComposer,
      $$ThemeEntityTableAnnotationComposer,
      $$ThemeEntityTableCreateCompanionBuilder,
      $$ThemeEntityTableUpdateCompanionBuilder,
      (
        ThemeEntityData,
        BaseReferences<_$AppDatabase, $ThemeEntityTable, ThemeEntityData>,
      ),
      ThemeEntityData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ThemeEntityTableTableManager get themeEntity =>
      $$ThemeEntityTableTableManager(_db, _db.themeEntity);
}
