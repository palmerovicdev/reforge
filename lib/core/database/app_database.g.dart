// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ThemeTableTable extends ThemeTable
    with TableInfo<$ThemeTableTable, ThemeModel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThemeTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemeMeta = const VerificationMeta('scheme');
  @override
  late final GeneratedColumn<String> scheme = GeneratedColumn<String>(
    'scheme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
    Insertable<ThemeModel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    } else if (isInserting) {
      context.missing(_themeModeMeta);
    }
    if (data.containsKey('scheme')) {
      context.handle(
        _schemeMeta,
        scheme.isAcceptableOrUnknown(data['scheme']!, _schemeMeta),
      );
    } else if (isInserting) {
      context.missing(_schemeMeta);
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
  ThemeModel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ThemeModel(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      scheme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheme'],
      )!,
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

  static JsonTypeConverter2<VisualDensityType, String, String>
  $converterflexSchemeVisualDensity =
      const EnumNameConverter<VisualDensityType>(VisualDensityType.values);
}

class ThemeTableCompanion extends UpdateCompanion<ThemeModel> {
  final Value<String> id;
  final Value<String> themeMode;
  final Value<String> scheme;
  final Value<VisualDensityType> flexSchemeVisualDensity;
  final Value<bool> trueBlack;
  final Value<bool> denseTextFields;
  final Value<int> rowid;
  const ThemeTableCompanion({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.scheme = const Value.absent(),
    this.flexSchemeVisualDensity = const Value.absent(),
    this.trueBlack = const Value.absent(),
    this.denseTextFields = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ThemeTableCompanion.insert({
    required String id,
    required String themeMode,
    required String scheme,
    required VisualDensityType flexSchemeVisualDensity,
    required bool trueBlack,
    required bool denseTextFields,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       themeMode = Value(themeMode),
       scheme = Value(scheme),
       flexSchemeVisualDensity = Value(flexSchemeVisualDensity),
       trueBlack = Value(trueBlack),
       denseTextFields = Value(denseTextFields);
  static Insertable<ThemeModel> custom({
    Expression<String>? id,
    Expression<String>? themeMode,
    Expression<String>? scheme,
    Expression<String>? flexSchemeVisualDensity,
    Expression<bool>? trueBlack,
    Expression<bool>? denseTextFields,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeMode != null) 'theme_mode': themeMode,
      if (scheme != null) 'scheme': scheme,
      if (flexSchemeVisualDensity != null)
        'flex_scheme_visual_density': flexSchemeVisualDensity,
      if (trueBlack != null) 'true_black': trueBlack,
      if (denseTextFields != null) 'dense_text_fields': denseTextFields,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ThemeTableCompanion copyWith({
    Value<String>? id,
    Value<String>? themeMode,
    Value<String>? scheme,
    Value<VisualDensityType>? flexSchemeVisualDensity,
    Value<bool>? trueBlack,
    Value<bool>? denseTextFields,
    Value<int>? rowid,
  }) {
    return ThemeTableCompanion(
      id: id ?? this.id,
      themeMode: themeMode ?? this.themeMode,
      scheme: scheme ?? this.scheme,
      flexSchemeVisualDensity:
          flexSchemeVisualDensity ?? this.flexSchemeVisualDensity,
      trueBlack: trueBlack ?? this.trueBlack,
      denseTextFields: denseTextFields ?? this.denseTextFields,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (scheme.present) {
      map['scheme'] = Variable<String>(scheme.value);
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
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
          ..write('denseTextFields: $denseTextFields, ')
          ..write('rowid: $rowid')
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
  required String id,
  required String themeMode,
  required String scheme,
  required VisualDensityType flexSchemeVisualDensity,
  required bool trueBlack,
  required bool denseTextFields,
  Value<int> rowid,
});
typedef $$ThemeTableTableUpdateCompanionBuilder = ThemeTableCompanion Function({
  Value<String> id,
  Value<String> themeMode,
  Value<String> scheme,
  Value<VisualDensityType> flexSchemeVisualDensity,
  Value<bool> trueBlack,
  Value<bool> denseTextFields,
  Value<int> rowid,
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
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheme => $composableBuilder(
    column: $table.scheme,
    builder: (column) => ColumnFilters(column),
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
  ColumnOrderings<String> get id => $composableBuilder(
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
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get scheme =>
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
          ThemeModel,
          $$ThemeTableTableFilterComposer,
          $$ThemeTableTableOrderingComposer,
          $$ThemeTableTableAnnotationComposer,
          $$ThemeTableTableCreateCompanionBuilder,
          $$ThemeTableTableUpdateCompanionBuilder,
          (
            ThemeModel,
            BaseReferences<_$AppDatabase, $ThemeTableTable, ThemeModel>,
          ),
          ThemeModel,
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
                Value<String> id = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> scheme = const Value.absent(),
                Value<VisualDensityType> flexSchemeVisualDensity =
                    const Value.absent(),
                Value<bool> trueBlack = const Value.absent(),
                Value<bool> denseTextFields = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ThemeTableCompanion(
                id: id,
                themeMode: themeMode,
                scheme: scheme,
                flexSchemeVisualDensity: flexSchemeVisualDensity,
                trueBlack: trueBlack,
                denseTextFields: denseTextFields,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String themeMode,
                required String scheme,
                required VisualDensityType flexSchemeVisualDensity,
                required bool trueBlack,
                required bool denseTextFields,
                Value<int> rowid = const Value.absent(),
              }) => ThemeTableCompanion.insert(
                id: id,
                themeMode: themeMode,
                scheme: scheme,
                flexSchemeVisualDensity: flexSchemeVisualDensity,
                trueBlack: trueBlack,
                denseTextFields: denseTextFields,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ThemeTableTable, ThemeModel>(table),
                  BaseReferences<_$AppDatabase, $ThemeTableTable, ThemeModel>(
                    db,
                    table,
                    e,
                  ),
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
      ThemeModel,
      $$ThemeTableTableFilterComposer,
      $$ThemeTableTableOrderingComposer,
      $$ThemeTableTableAnnotationComposer,
      $$ThemeTableTableCreateCompanionBuilder,
      $$ThemeTableTableUpdateCompanionBuilder,
      (ThemeModel, BaseReferences<_$AppDatabase, $ThemeTableTable, ThemeModel>),
      ThemeModel,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ThemeTableTableTableManager get themeTable =>
      $$ThemeTableTableTableManager(_db, _db.themeTable);
}
