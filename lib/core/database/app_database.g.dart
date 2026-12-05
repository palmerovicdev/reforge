// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ThemeTableTable extends ThemeTable
    with TableInfo<$ThemeTableTable, ThemeTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThemeTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ThemeMode, String> themeMode =
      GeneratedColumn<String>(
        'theme_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ThemeMode>($ThemeTableTable.$converterthemeMode);
  @override
  late final GeneratedColumnWithTypeConverter<FlexScheme, String> scheme =
      GeneratedColumn<String>(
        'scheme',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FlexScheme>($ThemeTableTable.$converterscheme);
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
        $ThemeTableTable.$converterflexSchemeVisualDensity,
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
  static const String $name = 'theme_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ThemeTableData> instance, {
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
  ThemeTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ThemeTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themeMode: $ThemeTableTable.$converterthemeMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme_mode'],
        )!,
      ),
      scheme: $ThemeTableTable.$converterscheme.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}scheme'],
        )!,
      ),
      flexSchemeVisualDensity: $ThemeTableTable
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
  $ThemeTableTable createAlias(String alias) {
    return $ThemeTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ThemeMode, String, String> $converterthemeMode =
      const EnumNameConverter<ThemeMode>(ThemeMode.values);
  static JsonTypeConverter2<FlexScheme, String, String> $converterscheme =
      const EnumNameConverter<FlexScheme>(FlexScheme.values);
  static JsonTypeConverter2<VisualDensityType, String, String>
  $converterflexSchemeVisualDensity =
      const EnumNameConverter<VisualDensityType>(VisualDensityType.values);
}

class ThemeTableData extends DataClass implements Insertable<ThemeTableData> {
  final int id;
  final ThemeMode themeMode;
  final FlexScheme scheme;
  final VisualDensityType flexSchemeVisualDensity;
  final bool trueBlack;
  final bool denseTextFields;
  const ThemeTableData({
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
        $ThemeTableTable.$converterthemeMode.toSql(themeMode),
      );
    }
    {
      map['scheme'] = Variable<String>(
        $ThemeTableTable.$converterscheme.toSql(scheme),
      );
    }
    {
      map['flex_scheme_visual_density'] = Variable<String>(
        $ThemeTableTable.$converterflexSchemeVisualDensity.toSql(
          flexSchemeVisualDensity,
        ),
      );
    }
    map['true_black'] = Variable<bool>(trueBlack);
    map['dense_text_fields'] = Variable<bool>(denseTextFields);
    return map;
  }

  ThemeTableCompanion toCompanion(bool nullToAbsent) {
    return ThemeTableCompanion(
      id: Value(id),
      themeMode: Value(themeMode),
      scheme: Value(scheme),
      flexSchemeVisualDensity: Value(flexSchemeVisualDensity),
      trueBlack: Value(trueBlack),
      denseTextFields: Value(denseTextFields),
    );
  }

  factory ThemeTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ThemeTableData(
      id: serializer.fromJson<int>(json['id']),
      themeMode: $ThemeTableTable.$converterthemeMode.fromJson(
        serializer.fromJson<String>(json['themeMode']),
      ),
      scheme: $ThemeTableTable.$converterscheme.fromJson(
        serializer.fromJson<String>(json['scheme']),
      ),
      flexSchemeVisualDensity: $ThemeTableTable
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
        $ThemeTableTable.$converterthemeMode.toJson(themeMode),
      ),
      'scheme': serializer.toJson<String>(
        $ThemeTableTable.$converterscheme.toJson(scheme),
      ),
      'flexSchemeVisualDensity': serializer.toJson<String>(
        $ThemeTableTable.$converterflexSchemeVisualDensity.toJson(
          flexSchemeVisualDensity,
        ),
      ),
      'trueBlack': serializer.toJson<bool>(trueBlack),
      'denseTextFields': serializer.toJson<bool>(denseTextFields),
    };
  }

  ThemeTableData copyWith({
    int? id,
    ThemeMode? themeMode,
    FlexScheme? scheme,
    VisualDensityType? flexSchemeVisualDensity,
    bool? trueBlack,
    bool? denseTextFields,
  }) => ThemeTableData(
    id: id ?? this.id,
    themeMode: themeMode ?? this.themeMode,
    scheme: scheme ?? this.scheme,
    flexSchemeVisualDensity:
        flexSchemeVisualDensity ?? this.flexSchemeVisualDensity,
    trueBlack: trueBlack ?? this.trueBlack,
    denseTextFields: denseTextFields ?? this.denseTextFields,
  );
  ThemeTableData copyWithCompanion(ThemeTableCompanion data) {
    return ThemeTableData(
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
    return (StringBuffer('ThemeTableData(')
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
      (other is ThemeTableData &&
          other.id == this.id &&
          other.themeMode == this.themeMode &&
          other.scheme == this.scheme &&
          other.flexSchemeVisualDensity == this.flexSchemeVisualDensity &&
          other.trueBlack == this.trueBlack &&
          other.denseTextFields == this.denseTextFields);
}

class ThemeTableCompanion extends UpdateCompanion<ThemeTableData> {
  final Value<int> id;
  final Value<ThemeMode> themeMode;
  final Value<FlexScheme> scheme;
  final Value<VisualDensityType> flexSchemeVisualDensity;
  final Value<bool> trueBlack;
  final Value<bool> denseTextFields;
  const ThemeTableCompanion({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.scheme = const Value.absent(),
    this.flexSchemeVisualDensity = const Value.absent(),
    this.trueBlack = const Value.absent(),
    this.denseTextFields = const Value.absent(),
  });
  ThemeTableCompanion.insert({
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
  static Insertable<ThemeTableData> custom({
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

  ThemeTableCompanion copyWith({
    Value<int>? id,
    Value<ThemeMode>? themeMode,
    Value<FlexScheme>? scheme,
    Value<VisualDensityType>? flexSchemeVisualDensity,
    Value<bool>? trueBlack,
    Value<bool>? denseTextFields,
  }) {
    return ThemeTableCompanion(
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
        $ThemeTableTable.$converterthemeMode.toSql(themeMode.value),
      );
    }
    if (scheme.present) {
      map['scheme'] = Variable<String>(
        $ThemeTableTable.$converterscheme.toSql(scheme.value),
      );
    }
    if (flexSchemeVisualDensity.present) {
      map['flex_scheme_visual_density'] = Variable<String>(
        $ThemeTableTable.$converterflexSchemeVisualDensity.toSql(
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
    return (StringBuffer('ThemeTableCompanion(')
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
  late final $ThemeTableTable themeTable = $ThemeTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [themeTable];
}

typedef $$ThemeTableTableCreateCompanionBuilder = ThemeTableCompanion Function({
  Value<int> id,
  required ThemeMode themeMode,
  required FlexScheme scheme,
  required VisualDensityType flexSchemeVisualDensity,
  required bool trueBlack,
  required bool denseTextFields,
});
typedef $$ThemeTableTableUpdateCompanionBuilder = ThemeTableCompanion Function({
  Value<int> id,
  Value<ThemeMode> themeMode,
  Value<FlexScheme> scheme,
  Value<VisualDensityType> flexSchemeVisualDensity,
  Value<bool> trueBlack,
  Value<bool> denseTextFields,
});

class $$ThemeTableTableFilterComposer
    extends Composer<_$AppDatabase, $ThemeTableTable> {
  $$ThemeTableTableFilterComposer({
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

class $$ThemeTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ThemeTableTable> {
  $$ThemeTableTableOrderingComposer({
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

class $$ThemeTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ThemeTableTable> {
  $$ThemeTableTableAnnotationComposer({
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

class $$ThemeTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ThemeTableTable,
          ThemeTableData,
          $$ThemeTableTableFilterComposer,
          $$ThemeTableTableOrderingComposer,
          $$ThemeTableTableAnnotationComposer,
          $$ThemeTableTableCreateCompanionBuilder,
          $$ThemeTableTableUpdateCompanionBuilder,
          (
            ThemeTableData,
            BaseReferences<_$AppDatabase, $ThemeTableTable, ThemeTableData>,
          ),
          ThemeTableData,
          PrefetchHooks Function()
        > {
  $$ThemeTableTableTableManager(_$AppDatabase db, $ThemeTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ThemeTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ThemeTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ThemeTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<ThemeMode> themeMode = const Value.absent(),
                Value<FlexScheme> scheme = const Value.absent(),
                Value<VisualDensityType> flexSchemeVisualDensity =
                    const Value.absent(),
                Value<bool> trueBlack = const Value.absent(),
                Value<bool> denseTextFields = const Value.absent(),
              }) => ThemeTableCompanion(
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
              }) => ThemeTableCompanion.insert(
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
                  e.readTable<$ThemeTableTable, ThemeTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ThemeTableTable,
                    ThemeTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ThemeTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ThemeTableTable,
      ThemeTableData,
      $$ThemeTableTableFilterComposer,
      $$ThemeTableTableOrderingComposer,
      $$ThemeTableTableAnnotationComposer,
      $$ThemeTableTableCreateCompanionBuilder,
      $$ThemeTableTableUpdateCompanionBuilder,
      (
        ThemeTableData,
        BaseReferences<_$AppDatabase, $ThemeTableTable, ThemeTableData>,
      ),
      ThemeTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ThemeTableTableTableManager get themeTable =>
      $$ThemeTableTableTableManager(_db, _db.themeTable);
}
