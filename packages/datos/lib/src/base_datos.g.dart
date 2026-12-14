// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_datos.dart';

// ignore_for_file: type=lint
class $ComensalesTable extends Comensales
    with TableInfo<$ComensalesTable, FilaComensal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComensalesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  late final GeneratedColumnWithTypeConverter<NivelCocina?, String>
  nivelCocina = GeneratedColumn<String>(
    'nivel_cocina',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<NivelCocina?>($ComensalesTable.$converternivelCocinan);
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<String> creadoEn = GeneratedColumn<String>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    activo,
    nivelCocina,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comensales';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaComensal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaComensal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaComensal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
      nivelCocina: $ComensalesTable.$converternivelCocinan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}nivel_cocina'],
        ),
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $ComensalesTable createAlias(String alias) {
    return $ComensalesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<NivelCocina, String, String> $converternivelCocina =
      const EnumNameConverter<NivelCocina>(NivelCocina.values);
  static JsonTypeConverter2<NivelCocina?, String?, String?>
  $converternivelCocinan = JsonTypeConverter2.asNullable($converternivelCocina);
}

class FilaComensal extends DataClass implements Insertable<FilaComensal> {
  final int id;
  final String nombre;
  final bool activo;

  /// Detalle de las recetas cuando cocina; null si no cocina (esquema 4).
  final NivelCocina? nivelCocina;
  final String creadoEn;
  const FilaComensal({
    required this.id,
    required this.nombre,
    required this.activo,
    this.nivelCocina,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['activo'] = Variable<bool>(activo);
    if (!nullToAbsent || nivelCocina != null) {
      map['nivel_cocina'] = Variable<String>(
        $ComensalesTable.$converternivelCocinan.toSql(nivelCocina),
      );
    }
    map['creado_en'] = Variable<String>(creadoEn);
    return map;
  }

  ComensalesCompanion toCompanion(bool nullToAbsent) {
    return ComensalesCompanion(
      id: Value(id),
      nombre: Value(nombre),
      activo: Value(activo),
      nivelCocina: nivelCocina == null && nullToAbsent
          ? const Value.absent()
          : Value(nivelCocina),
      creadoEn: Value(creadoEn),
    );
  }

  factory FilaComensal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaComensal(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      activo: serializer.fromJson<bool>(json['activo']),
      nivelCocina: $ComensalesTable.$converternivelCocinan.fromJson(
        serializer.fromJson<String?>(json['nivelCocina']),
      ),
      creadoEn: serializer.fromJson<String>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'activo': serializer.toJson<bool>(activo),
      'nivelCocina': serializer.toJson<String?>(
        $ComensalesTable.$converternivelCocinan.toJson(nivelCocina),
      ),
      'creadoEn': serializer.toJson<String>(creadoEn),
    };
  }

  FilaComensal copyWith({
    int? id,
    String? nombre,
    bool? activo,
    Value<NivelCocina?> nivelCocina = const Value.absent(),
    String? creadoEn,
  }) => FilaComensal(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    activo: activo ?? this.activo,
    nivelCocina: nivelCocina.present ? nivelCocina.value : this.nivelCocina,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  FilaComensal copyWithCompanion(ComensalesCompanion data) {
    return FilaComensal(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      activo: data.activo.present ? data.activo.value : this.activo,
      nivelCocina: data.nivelCocina.present
          ? data.nivelCocina.value
          : this.nivelCocina,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaComensal(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('activo: $activo, ')
          ..write('nivelCocina: $nivelCocina, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, activo, nivelCocina, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaComensal &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.activo == this.activo &&
          other.nivelCocina == this.nivelCocina &&
          other.creadoEn == this.creadoEn);
}

class ComensalesCompanion extends UpdateCompanion<FilaComensal> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<bool> activo;
  final Value<NivelCocina?> nivelCocina;
  final Value<String> creadoEn;
  const ComensalesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.activo = const Value.absent(),
    this.nivelCocina = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });
  ComensalesCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.activo = const Value.absent(),
    this.nivelCocina = const Value.absent(),
    required String creadoEn,
  }) : nombre = Value(nombre),
       creadoEn = Value(creadoEn);
  static Insertable<FilaComensal> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<bool>? activo,
    Expression<String>? nivelCocina,
    Expression<String>? creadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (activo != null) 'activo': activo,
      if (nivelCocina != null) 'nivel_cocina': nivelCocina,
      if (creadoEn != null) 'creado_en': creadoEn,
    });
  }

  ComensalesCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<bool>? activo,
    Value<NivelCocina?>? nivelCocina,
    Value<String>? creadoEn,
  }) {
    return ComensalesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      activo: activo ?? this.activo,
      nivelCocina: nivelCocina ?? this.nivelCocina,
      creadoEn: creadoEn ?? this.creadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (nivelCocina.present) {
      map['nivel_cocina'] = Variable<String>(
        $ComensalesTable.$converternivelCocinan.toSql(nivelCocina.value),
      );
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<String>(creadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComensalesCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('activo: $activo, ')
          ..write('nivelCocina: $nivelCocina, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }
}

class $ComensalAlergenosTable extends ComensalAlergenos
    with TableInfo<$ComensalAlergenosTable, ComensalAlergeno> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComensalAlergenosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _comensalIdMeta = const VerificationMeta(
    'comensalId',
  );
  @override
  late final GeneratedColumn<int> comensalId = GeneratedColumn<int>(
    'comensal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comensales (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Alergeno, String> alergeno =
      GeneratedColumn<String>(
        'alergeno',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Alergeno>($ComensalAlergenosTable.$converteralergeno);
  @override
  List<GeneratedColumn> get $columns => [comensalId, alergeno];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comensal_alergenos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ComensalAlergeno> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('comensal_id')) {
      context.handle(
        _comensalIdMeta,
        comensalId.isAcceptableOrUnknown(data['comensal_id']!, _comensalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comensalIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {comensalId, alergeno};
  @override
  ComensalAlergeno map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ComensalAlergeno(
      comensalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comensal_id'],
      )!,
      alergeno: $ComensalAlergenosTable.$converteralergeno.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}alergeno'],
        )!,
      ),
    );
  }

  @override
  $ComensalAlergenosTable createAlias(String alias) {
    return $ComensalAlergenosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Alergeno, String, String> $converteralergeno =
      const EnumNameConverter<Alergeno>(Alergeno.values);
}

class ComensalAlergeno extends DataClass
    implements Insertable<ComensalAlergeno> {
  final int comensalId;
  final Alergeno alergeno;
  const ComensalAlergeno({required this.comensalId, required this.alergeno});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['comensal_id'] = Variable<int>(comensalId);
    {
      map['alergeno'] = Variable<String>(
        $ComensalAlergenosTable.$converteralergeno.toSql(alergeno),
      );
    }
    return map;
  }

  ComensalAlergenosCompanion toCompanion(bool nullToAbsent) {
    return ComensalAlergenosCompanion(
      comensalId: Value(comensalId),
      alergeno: Value(alergeno),
    );
  }

  factory ComensalAlergeno.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ComensalAlergeno(
      comensalId: serializer.fromJson<int>(json['comensalId']),
      alergeno: $ComensalAlergenosTable.$converteralergeno.fromJson(
        serializer.fromJson<String>(json['alergeno']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'comensalId': serializer.toJson<int>(comensalId),
      'alergeno': serializer.toJson<String>(
        $ComensalAlergenosTable.$converteralergeno.toJson(alergeno),
      ),
    };
  }

  ComensalAlergeno copyWith({int? comensalId, Alergeno? alergeno}) =>
      ComensalAlergeno(
        comensalId: comensalId ?? this.comensalId,
        alergeno: alergeno ?? this.alergeno,
      );
  ComensalAlergeno copyWithCompanion(ComensalAlergenosCompanion data) {
    return ComensalAlergeno(
      comensalId: data.comensalId.present
          ? data.comensalId.value
          : this.comensalId,
      alergeno: data.alergeno.present ? data.alergeno.value : this.alergeno,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ComensalAlergeno(')
          ..write('comensalId: $comensalId, ')
          ..write('alergeno: $alergeno')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(comensalId, alergeno);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ComensalAlergeno &&
          other.comensalId == this.comensalId &&
          other.alergeno == this.alergeno);
}

class ComensalAlergenosCompanion extends UpdateCompanion<ComensalAlergeno> {
  final Value<int> comensalId;
  final Value<Alergeno> alergeno;
  final Value<int> rowid;
  const ComensalAlergenosCompanion({
    this.comensalId = const Value.absent(),
    this.alergeno = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ComensalAlergenosCompanion.insert({
    required int comensalId,
    required Alergeno alergeno,
    this.rowid = const Value.absent(),
  }) : comensalId = Value(comensalId),
       alergeno = Value(alergeno);
  static Insertable<ComensalAlergeno> custom({
    Expression<int>? comensalId,
    Expression<String>? alergeno,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (comensalId != null) 'comensal_id': comensalId,
      if (alergeno != null) 'alergeno': alergeno,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ComensalAlergenosCompanion copyWith({
    Value<int>? comensalId,
    Value<Alergeno>? alergeno,
    Value<int>? rowid,
  }) {
    return ComensalAlergenosCompanion(
      comensalId: comensalId ?? this.comensalId,
      alergeno: alergeno ?? this.alergeno,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (comensalId.present) {
      map['comensal_id'] = Variable<int>(comensalId.value);
    }
    if (alergeno.present) {
      map['alergeno'] = Variable<String>(
        $ComensalAlergenosTable.$converteralergeno.toSql(alergeno.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComensalAlergenosCompanion(')
          ..write('comensalId: $comensalId, ')
          ..write('alergeno: $alergeno, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DietasTable extends Dietas with TableInfo<$DietasTable, FilaDieta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DietasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _comensalIdMeta = const VerificationMeta(
    'comensalId',
  );
  @override
  late final GeneratedColumn<int> comensalId = GeneratedColumn<int>(
    'comensal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comensales (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoDieta, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoDieta>($DietasTable.$convertertipo);
  @override
  late final GeneratedColumnWithTypeConverter<Flexibilidad, String>
  flexibilidad = GeneratedColumn<String>(
    'flexibilidad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Flexibilidad>($DietasTable.$converterflexibilidad);
  static const VerificationMeta _libreFinesSemanaMeta = const VerificationMeta(
    'libreFinesSemana',
  );
  @override
  late final GeneratedColumn<bool> libreFinesSemana = GeneratedColumn<bool>(
    'libre_fines_semana',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("libre_fines_semana" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _desdeMeta = const VerificationMeta('desde');
  @override
  late final GeneratedColumn<String> desde = GeneratedColumn<String>(
    'desde',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hastaMeta = const VerificationMeta('hasta');
  @override
  late final GeneratedColumn<String> hasta = GeneratedColumn<String>(
    'hasta',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    comensalId,
    tipo,
    flexibilidad,
    libreFinesSemana,
    desde,
    hasta,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dietas';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaDieta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('comensal_id')) {
      context.handle(
        _comensalIdMeta,
        comensalId.isAcceptableOrUnknown(data['comensal_id']!, _comensalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comensalIdMeta);
    }
    if (data.containsKey('libre_fines_semana')) {
      context.handle(
        _libreFinesSemanaMeta,
        libreFinesSemana.isAcceptableOrUnknown(
          data['libre_fines_semana']!,
          _libreFinesSemanaMeta,
        ),
      );
    }
    if (data.containsKey('desde')) {
      context.handle(
        _desdeMeta,
        desde.isAcceptableOrUnknown(data['desde']!, _desdeMeta),
      );
    }
    if (data.containsKey('hasta')) {
      context.handle(
        _hastaMeta,
        hasta.isAcceptableOrUnknown(data['hasta']!, _hastaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {comensalId, tipo},
  ];
  @override
  FilaDieta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaDieta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      comensalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comensal_id'],
      )!,
      tipo: $DietasTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      flexibilidad: $DietasTable.$converterflexibilidad.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}flexibilidad'],
        )!,
      ),
      libreFinesSemana: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}libre_fines_semana'],
      )!,
      desde: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desde'],
      ),
      hasta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hasta'],
      ),
    );
  }

  @override
  $DietasTable createAlias(String alias) {
    return $DietasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoDieta, String, String> $convertertipo =
      const EnumNameConverter<TipoDieta>(TipoDieta.values);
  static JsonTypeConverter2<Flexibilidad, String, String>
  $converterflexibilidad = const EnumNameConverter<Flexibilidad>(
    Flexibilidad.values,
  );
}

class FilaDieta extends DataClass implements Insertable<FilaDieta> {
  final int id;
  final int comensalId;
  final TipoDieta tipo;
  final Flexibilidad flexibilidad;
  final bool libreFinesSemana;

  /// Para programar la dieta con fechas (versión 1.1).
  final String? desde;
  final String? hasta;
  const FilaDieta({
    required this.id,
    required this.comensalId,
    required this.tipo,
    required this.flexibilidad,
    required this.libreFinesSemana,
    this.desde,
    this.hasta,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['comensal_id'] = Variable<int>(comensalId);
    {
      map['tipo'] = Variable<String>($DietasTable.$convertertipo.toSql(tipo));
    }
    {
      map['flexibilidad'] = Variable<String>(
        $DietasTable.$converterflexibilidad.toSql(flexibilidad),
      );
    }
    map['libre_fines_semana'] = Variable<bool>(libreFinesSemana);
    if (!nullToAbsent || desde != null) {
      map['desde'] = Variable<String>(desde);
    }
    if (!nullToAbsent || hasta != null) {
      map['hasta'] = Variable<String>(hasta);
    }
    return map;
  }

  DietasCompanion toCompanion(bool nullToAbsent) {
    return DietasCompanion(
      id: Value(id),
      comensalId: Value(comensalId),
      tipo: Value(tipo),
      flexibilidad: Value(flexibilidad),
      libreFinesSemana: Value(libreFinesSemana),
      desde: desde == null && nullToAbsent
          ? const Value.absent()
          : Value(desde),
      hasta: hasta == null && nullToAbsent
          ? const Value.absent()
          : Value(hasta),
    );
  }

  factory FilaDieta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaDieta(
      id: serializer.fromJson<int>(json['id']),
      comensalId: serializer.fromJson<int>(json['comensalId']),
      tipo: $DietasTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      flexibilidad: $DietasTable.$converterflexibilidad.fromJson(
        serializer.fromJson<String>(json['flexibilidad']),
      ),
      libreFinesSemana: serializer.fromJson<bool>(json['libreFinesSemana']),
      desde: serializer.fromJson<String?>(json['desde']),
      hasta: serializer.fromJson<String?>(json['hasta']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'comensalId': serializer.toJson<int>(comensalId),
      'tipo': serializer.toJson<String>(
        $DietasTable.$convertertipo.toJson(tipo),
      ),
      'flexibilidad': serializer.toJson<String>(
        $DietasTable.$converterflexibilidad.toJson(flexibilidad),
      ),
      'libreFinesSemana': serializer.toJson<bool>(libreFinesSemana),
      'desde': serializer.toJson<String?>(desde),
      'hasta': serializer.toJson<String?>(hasta),
    };
  }

  FilaDieta copyWith({
    int? id,
    int? comensalId,
    TipoDieta? tipo,
    Flexibilidad? flexibilidad,
    bool? libreFinesSemana,
    Value<String?> desde = const Value.absent(),
    Value<String?> hasta = const Value.absent(),
  }) => FilaDieta(
    id: id ?? this.id,
    comensalId: comensalId ?? this.comensalId,
    tipo: tipo ?? this.tipo,
    flexibilidad: flexibilidad ?? this.flexibilidad,
    libreFinesSemana: libreFinesSemana ?? this.libreFinesSemana,
    desde: desde.present ? desde.value : this.desde,
    hasta: hasta.present ? hasta.value : this.hasta,
  );
  FilaDieta copyWithCompanion(DietasCompanion data) {
    return FilaDieta(
      id: data.id.present ? data.id.value : this.id,
      comensalId: data.comensalId.present
          ? data.comensalId.value
          : this.comensalId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      flexibilidad: data.flexibilidad.present
          ? data.flexibilidad.value
          : this.flexibilidad,
      libreFinesSemana: data.libreFinesSemana.present
          ? data.libreFinesSemana.value
          : this.libreFinesSemana,
      desde: data.desde.present ? data.desde.value : this.desde,
      hasta: data.hasta.present ? data.hasta.value : this.hasta,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaDieta(')
          ..write('id: $id, ')
          ..write('comensalId: $comensalId, ')
          ..write('tipo: $tipo, ')
          ..write('flexibilidad: $flexibilidad, ')
          ..write('libreFinesSemana: $libreFinesSemana, ')
          ..write('desde: $desde, ')
          ..write('hasta: $hasta')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    comensalId,
    tipo,
    flexibilidad,
    libreFinesSemana,
    desde,
    hasta,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaDieta &&
          other.id == this.id &&
          other.comensalId == this.comensalId &&
          other.tipo == this.tipo &&
          other.flexibilidad == this.flexibilidad &&
          other.libreFinesSemana == this.libreFinesSemana &&
          other.desde == this.desde &&
          other.hasta == this.hasta);
}

class DietasCompanion extends UpdateCompanion<FilaDieta> {
  final Value<int> id;
  final Value<int> comensalId;
  final Value<TipoDieta> tipo;
  final Value<Flexibilidad> flexibilidad;
  final Value<bool> libreFinesSemana;
  final Value<String?> desde;
  final Value<String?> hasta;
  const DietasCompanion({
    this.id = const Value.absent(),
    this.comensalId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.flexibilidad = const Value.absent(),
    this.libreFinesSemana = const Value.absent(),
    this.desde = const Value.absent(),
    this.hasta = const Value.absent(),
  });
  DietasCompanion.insert({
    this.id = const Value.absent(),
    required int comensalId,
    required TipoDieta tipo,
    required Flexibilidad flexibilidad,
    this.libreFinesSemana = const Value.absent(),
    this.desde = const Value.absent(),
    this.hasta = const Value.absent(),
  }) : comensalId = Value(comensalId),
       tipo = Value(tipo),
       flexibilidad = Value(flexibilidad);
  static Insertable<FilaDieta> custom({
    Expression<int>? id,
    Expression<int>? comensalId,
    Expression<String>? tipo,
    Expression<String>? flexibilidad,
    Expression<bool>? libreFinesSemana,
    Expression<String>? desde,
    Expression<String>? hasta,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (comensalId != null) 'comensal_id': comensalId,
      if (tipo != null) 'tipo': tipo,
      if (flexibilidad != null) 'flexibilidad': flexibilidad,
      if (libreFinesSemana != null) 'libre_fines_semana': libreFinesSemana,
      if (desde != null) 'desde': desde,
      if (hasta != null) 'hasta': hasta,
    });
  }

  DietasCompanion copyWith({
    Value<int>? id,
    Value<int>? comensalId,
    Value<TipoDieta>? tipo,
    Value<Flexibilidad>? flexibilidad,
    Value<bool>? libreFinesSemana,
    Value<String?>? desde,
    Value<String?>? hasta,
  }) {
    return DietasCompanion(
      id: id ?? this.id,
      comensalId: comensalId ?? this.comensalId,
      tipo: tipo ?? this.tipo,
      flexibilidad: flexibilidad ?? this.flexibilidad,
      libreFinesSemana: libreFinesSemana ?? this.libreFinesSemana,
      desde: desde ?? this.desde,
      hasta: hasta ?? this.hasta,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (comensalId.present) {
      map['comensal_id'] = Variable<int>(comensalId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $DietasTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (flexibilidad.present) {
      map['flexibilidad'] = Variable<String>(
        $DietasTable.$converterflexibilidad.toSql(flexibilidad.value),
      );
    }
    if (libreFinesSemana.present) {
      map['libre_fines_semana'] = Variable<bool>(libreFinesSemana.value);
    }
    if (desde.present) {
      map['desde'] = Variable<String>(desde.value);
    }
    if (hasta.present) {
      map['hasta'] = Variable<String>(hasta.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DietasCompanion(')
          ..write('id: $id, ')
          ..write('comensalId: $comensalId, ')
          ..write('tipo: $tipo, ')
          ..write('flexibilidad: $flexibilidad, ')
          ..write('libreFinesSemana: $libreFinesSemana, ')
          ..write('desde: $desde, ')
          ..write('hasta: $hasta')
          ..write(')'))
        .toString();
  }
}

class $DiasEspecialesTable extends DiasEspeciales
    with TableInfo<$DiasEspecialesTable, FilaDiaEspecial> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiasEspecialesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Momento?, String> momento =
      GeneratedColumn<String>(
        'momento',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Momento?>($DiasEspecialesTable.$convertermomenton);
  static const VerificationMeta _motivoMeta = const VerificationMeta('motivo');
  @override
  late final GeneratedColumn<String> motivo = GeneratedColumn<String>(
    'motivo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, fecha, momento, motivo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dias_especiales';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaDiaEspecial> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('motivo')) {
      context.handle(
        _motivoMeta,
        motivo.isAcceptableOrUnknown(data['motivo']!, _motivoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {fecha, momento},
  ];
  @override
  FilaDiaEspecial map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaDiaEspecial(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
      momento: $DiasEspecialesTable.$convertermomenton.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}momento'],
        ),
      ),
      motivo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo'],
      ),
    );
  }

  @override
  $DiasEspecialesTable createAlias(String alias) {
    return $DiasEspecialesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Momento, String, String> $convertermomento =
      const EnumNameConverter<Momento>(Momento.values);
  static JsonTypeConverter2<Momento?, String?, String?> $convertermomenton =
      JsonTypeConverter2.asNullable($convertermomento);
}

class FilaDiaEspecial extends DataClass implements Insertable<FilaDiaEspecial> {
  final int id;
  final String fecha;

  /// Comida, cena o null para todo el día.
  final Momento? momento;
  final String? motivo;
  const FilaDiaEspecial({
    required this.id,
    required this.fecha,
    this.momento,
    this.motivo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fecha'] = Variable<String>(fecha);
    if (!nullToAbsent || momento != null) {
      map['momento'] = Variable<String>(
        $DiasEspecialesTable.$convertermomenton.toSql(momento),
      );
    }
    if (!nullToAbsent || motivo != null) {
      map['motivo'] = Variable<String>(motivo);
    }
    return map;
  }

  DiasEspecialesCompanion toCompanion(bool nullToAbsent) {
    return DiasEspecialesCompanion(
      id: Value(id),
      fecha: Value(fecha),
      momento: momento == null && nullToAbsent
          ? const Value.absent()
          : Value(momento),
      motivo: motivo == null && nullToAbsent
          ? const Value.absent()
          : Value(motivo),
    );
  }

  factory FilaDiaEspecial.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaDiaEspecial(
      id: serializer.fromJson<int>(json['id']),
      fecha: serializer.fromJson<String>(json['fecha']),
      momento: $DiasEspecialesTable.$convertermomenton.fromJson(
        serializer.fromJson<String?>(json['momento']),
      ),
      motivo: serializer.fromJson<String?>(json['motivo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fecha': serializer.toJson<String>(fecha),
      'momento': serializer.toJson<String?>(
        $DiasEspecialesTable.$convertermomenton.toJson(momento),
      ),
      'motivo': serializer.toJson<String?>(motivo),
    };
  }

  FilaDiaEspecial copyWith({
    int? id,
    String? fecha,
    Value<Momento?> momento = const Value.absent(),
    Value<String?> motivo = const Value.absent(),
  }) => FilaDiaEspecial(
    id: id ?? this.id,
    fecha: fecha ?? this.fecha,
    momento: momento.present ? momento.value : this.momento,
    motivo: motivo.present ? motivo.value : this.motivo,
  );
  FilaDiaEspecial copyWithCompanion(DiasEspecialesCompanion data) {
    return FilaDiaEspecial(
      id: data.id.present ? data.id.value : this.id,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      momento: data.momento.present ? data.momento.value : this.momento,
      motivo: data.motivo.present ? data.motivo.value : this.motivo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaDiaEspecial(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('momento: $momento, ')
          ..write('motivo: $motivo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fecha, momento, motivo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaDiaEspecial &&
          other.id == this.id &&
          other.fecha == this.fecha &&
          other.momento == this.momento &&
          other.motivo == this.motivo);
}

class DiasEspecialesCompanion extends UpdateCompanion<FilaDiaEspecial> {
  final Value<int> id;
  final Value<String> fecha;
  final Value<Momento?> momento;
  final Value<String?> motivo;
  const DiasEspecialesCompanion({
    this.id = const Value.absent(),
    this.fecha = const Value.absent(),
    this.momento = const Value.absent(),
    this.motivo = const Value.absent(),
  });
  DiasEspecialesCompanion.insert({
    this.id = const Value.absent(),
    required String fecha,
    this.momento = const Value.absent(),
    this.motivo = const Value.absent(),
  }) : fecha = Value(fecha);
  static Insertable<FilaDiaEspecial> custom({
    Expression<int>? id,
    Expression<String>? fecha,
    Expression<String>? momento,
    Expression<String>? motivo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fecha != null) 'fecha': fecha,
      if (momento != null) 'momento': momento,
      if (motivo != null) 'motivo': motivo,
    });
  }

  DiasEspecialesCompanion copyWith({
    Value<int>? id,
    Value<String>? fecha,
    Value<Momento?>? momento,
    Value<String?>? motivo,
  }) {
    return DiasEspecialesCompanion(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      momento: momento ?? this.momento,
      motivo: motivo ?? this.motivo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (momento.present) {
      map['momento'] = Variable<String>(
        $DiasEspecialesTable.$convertermomenton.toSql(momento.value),
      );
    }
    if (motivo.present) {
      map['motivo'] = Variable<String>(motivo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiasEspecialesCompanion(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('momento: $momento, ')
          ..write('motivo: $motivo')
          ..write(')'))
        .toString();
  }
}

class $RecetasTable extends Recetas with TableInfo<$RecetasTable, FilaReceta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecetasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GrupoPlato, String> grupo =
      GeneratedColumn<String>(
        'grupo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GrupoPlato>($RecetasTable.$convertergrupo);
  static const VerificationMeta _aptaComidaMeta = const VerificationMeta(
    'aptaComida',
  );
  @override
  late final GeneratedColumn<bool> aptaComida = GeneratedColumn<bool>(
    'apta_comida',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("apta_comida" IN (0, 1))',
    ),
  );
  static const VerificationMeta _aptaCenaMeta = const VerificationMeta(
    'aptaCena',
  );
  @override
  late final GeneratedColumn<bool> aptaCena = GeneratedColumn<bool>(
    'apta_cena',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("apta_cena" IN (0, 1))',
    ),
  );
  static const VerificationMeta _minutosMeta = const VerificationMeta(
    'minutos',
  );
  @override
  late final GeneratedColumn<int> minutos = GeneratedColumn<int>(
    'minutos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _racionesMeta = const VerificationMeta(
    'raciones',
  );
  @override
  late final GeneratedColumn<int> raciones = GeneratedColumn<int>(
    'raciones',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OrigenReceta, String> origen =
      GeneratedColumn<String>(
        'origen',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OrigenReceta>($RecetasTable.$converterorigen);
  static const VerificationMeta _urlOrigenMeta = const VerificationMeta(
    'urlOrigen',
  );
  @override
  late final GeneratedColumn<String> urlOrigen = GeneratedColumn<String>(
    'url_origen',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _alergenosRevisadosMeta =
      const VerificationMeta('alergenosRevisados');
  @override
  late final GeneratedColumn<bool> alergenosRevisados = GeneratedColumn<bool>(
    'alergenos_revisados',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("alergenos_revisados" IN (0, 1))',
    ),
  );
  static const VerificationMeta _archivadaMeta = const VerificationMeta(
    'archivada',
  );
  @override
  late final GeneratedColumn<bool> archivada = GeneratedColumn<bool>(
    'archivada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archivada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fotoMeta = const VerificationMeta('foto');
  @override
  late final GeneratedColumn<String> foto = GeneratedColumn<String>(
    'foto',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Temporada, String> temporada =
      GeneratedColumn<String>(
        'temporada',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(Temporada.todoElAno.name),
      ).withConverter<Temporada>($RecetasTable.$convertertemporada);
  static const VerificationMeta _versionDeMeta = const VerificationMeta(
    'versionDe',
  );
  @override
  late final GeneratedColumn<int> versionDe = GeneratedColumn<int>(
    'version_de',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Estilo?, String> estilo =
      GeneratedColumn<String>(
        'estilo',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Estilo?>($RecetasTable.$converterestilon);
  @override
  late final GeneratedColumnWithTypeConverter<Tecnica?, String> tecnica =
      GeneratedColumn<String>(
        'tecnica',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Tecnica?>($RecetasTable.$convertertecnican);
  @override
  late final GeneratedColumnWithTypeConverter<Formato?, String> formato =
      GeneratedColumn<String>(
        'formato',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Formato?>($RecetasTable.$converterformaton);
  static const VerificationMeta _guionMeta = const VerificationMeta('guion');
  @override
  late final GeneratedColumn<String> guion = GeneratedColumn<String>(
    'guion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Cultura?, String> cultura =
      GeneratedColumn<String>(
        'cultura',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Cultura?>($RecetasTable.$converterculturan);
  @override
  late final GeneratedColumnWithTypeConverter<Coste?, String> coste =
      GeneratedColumn<String>(
        'coste',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Coste?>($RecetasTable.$convertercosten);
  static const VerificationMeta _aptaDesayunoMeta = const VerificationMeta(
    'aptaDesayuno',
  );
  @override
  late final GeneratedColumn<bool> aptaDesayuno = GeneratedColumn<bool>(
    'apta_desayuno',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("apta_desayuno" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  @override
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
    'alias',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadaEnMeta = const VerificationMeta(
    'creadaEn',
  );
  @override
  late final GeneratedColumn<String> creadaEn = GeneratedColumn<String>(
    'creada_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadaEnMeta = const VerificationMeta(
    'actualizadaEn',
  );
  @override
  late final GeneratedColumn<String> actualizadaEn = GeneratedColumn<String>(
    'actualizada_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    titulo,
    grupo,
    aptaComida,
    aptaCena,
    minutos,
    raciones,
    origen,
    urlOrigen,
    alergenosRevisados,
    archivada,
    nota,
    foto,
    temporada,
    versionDe,
    estilo,
    tecnica,
    formato,
    guion,
    cultura,
    coste,
    aptaDesayuno,
    alias,
    creadaEn,
    actualizadaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recetas';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaReceta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('apta_comida')) {
      context.handle(
        _aptaComidaMeta,
        aptaComida.isAcceptableOrUnknown(data['apta_comida']!, _aptaComidaMeta),
      );
    } else if (isInserting) {
      context.missing(_aptaComidaMeta);
    }
    if (data.containsKey('apta_cena')) {
      context.handle(
        _aptaCenaMeta,
        aptaCena.isAcceptableOrUnknown(data['apta_cena']!, _aptaCenaMeta),
      );
    } else if (isInserting) {
      context.missing(_aptaCenaMeta);
    }
    if (data.containsKey('minutos')) {
      context.handle(
        _minutosMeta,
        minutos.isAcceptableOrUnknown(data['minutos']!, _minutosMeta),
      );
    } else if (isInserting) {
      context.missing(_minutosMeta);
    }
    if (data.containsKey('raciones')) {
      context.handle(
        _racionesMeta,
        raciones.isAcceptableOrUnknown(data['raciones']!, _racionesMeta),
      );
    } else if (isInserting) {
      context.missing(_racionesMeta);
    }
    if (data.containsKey('url_origen')) {
      context.handle(
        _urlOrigenMeta,
        urlOrigen.isAcceptableOrUnknown(data['url_origen']!, _urlOrigenMeta),
      );
    }
    if (data.containsKey('alergenos_revisados')) {
      context.handle(
        _alergenosRevisadosMeta,
        alergenosRevisados.isAcceptableOrUnknown(
          data['alergenos_revisados']!,
          _alergenosRevisadosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_alergenosRevisadosMeta);
    }
    if (data.containsKey('archivada')) {
      context.handle(
        _archivadaMeta,
        archivada.isAcceptableOrUnknown(data['archivada']!, _archivadaMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('foto')) {
      context.handle(
        _fotoMeta,
        foto.isAcceptableOrUnknown(data['foto']!, _fotoMeta),
      );
    }
    if (data.containsKey('version_de')) {
      context.handle(
        _versionDeMeta,
        versionDe.isAcceptableOrUnknown(data['version_de']!, _versionDeMeta),
      );
    }
    if (data.containsKey('guion')) {
      context.handle(
        _guionMeta,
        guion.isAcceptableOrUnknown(data['guion']!, _guionMeta),
      );
    }
    if (data.containsKey('apta_desayuno')) {
      context.handle(
        _aptaDesayunoMeta,
        aptaDesayuno.isAcceptableOrUnknown(
          data['apta_desayuno']!,
          _aptaDesayunoMeta,
        ),
      );
    }
    if (data.containsKey('alias')) {
      context.handle(
        _aliasMeta,
        alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta),
      );
    }
    if (data.containsKey('creada_en')) {
      context.handle(
        _creadaEnMeta,
        creadaEn.isAcceptableOrUnknown(data['creada_en']!, _creadaEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaEnMeta);
    }
    if (data.containsKey('actualizada_en')) {
      context.handle(
        _actualizadaEnMeta,
        actualizadaEn.isAcceptableOrUnknown(
          data['actualizada_en']!,
          _actualizadaEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadaEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaReceta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaReceta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      grupo: $RecetasTable.$convertergrupo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}grupo'],
        )!,
      ),
      aptaComida: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}apta_comida'],
      )!,
      aptaCena: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}apta_cena'],
      )!,
      minutos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutos'],
      )!,
      raciones: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}raciones'],
      )!,
      origen: $RecetasTable.$converterorigen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origen'],
        )!,
      ),
      urlOrigen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url_origen'],
      ),
      alergenosRevisados: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}alergenos_revisados'],
      )!,
      archivada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archivada'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      foto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto'],
      ),
      temporada: $RecetasTable.$convertertemporada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}temporada'],
        )!,
      ),
      versionDe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_de'],
      ),
      estilo: $RecetasTable.$converterestilon.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}estilo'],
        ),
      ),
      tecnica: $RecetasTable.$convertertecnican.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tecnica'],
        ),
      ),
      formato: $RecetasTable.$converterformaton.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}formato'],
        ),
      ),
      guion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guion'],
      ),
      cultura: $RecetasTable.$converterculturan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cultura'],
        ),
      ),
      coste: $RecetasTable.$convertercosten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}coste'],
        ),
      ),
      aptaDesayuno: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}apta_desayuno'],
      )!,
      alias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias'],
      ),
      creadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creada_en'],
      )!,
      actualizadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actualizada_en'],
      )!,
    );
  }

  @override
  $RecetasTable createAlias(String alias) {
    return $RecetasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GrupoPlato, String, String> $convertergrupo =
      const EnumNameConverter<GrupoPlato>(GrupoPlato.values);
  static JsonTypeConverter2<OrigenReceta, String, String> $converterorigen =
      const EnumNameConverter<OrigenReceta>(OrigenReceta.values);
  static JsonTypeConverter2<Temporada, String, String> $convertertemporada =
      const EnumNameConverter<Temporada>(Temporada.values);
  static JsonTypeConverter2<Estilo, String, String> $converterestilo =
      const EnumNameConverter<Estilo>(Estilo.values);
  static JsonTypeConverter2<Estilo?, String?, String?> $converterestilon =
      JsonTypeConverter2.asNullable($converterestilo);
  static JsonTypeConverter2<Tecnica, String, String> $convertertecnica =
      const EnumNameConverter<Tecnica>(Tecnica.values);
  static JsonTypeConverter2<Tecnica?, String?, String?> $convertertecnican =
      JsonTypeConverter2.asNullable($convertertecnica);
  static JsonTypeConverter2<Formato, String, String> $converterformato =
      const EnumNameConverter<Formato>(Formato.values);
  static JsonTypeConverter2<Formato?, String?, String?> $converterformaton =
      JsonTypeConverter2.asNullable($converterformato);
  static JsonTypeConverter2<Cultura, String, String> $convertercultura =
      const EnumNameConverter<Cultura>(Cultura.values);
  static JsonTypeConverter2<Cultura?, String?, String?> $converterculturan =
      JsonTypeConverter2.asNullable($convertercultura);
  static JsonTypeConverter2<Coste, String, String> $convertercoste =
      const EnumNameConverter<Coste>(Coste.values);
  static JsonTypeConverter2<Coste?, String?, String?> $convertercosten =
      JsonTypeConverter2.asNullable($convertercoste);
}

class FilaReceta extends DataClass implements Insertable<FilaReceta> {
  final int id;
  final String titulo;
  final GrupoPlato grupo;
  final bool aptaComida;
  final bool aptaCena;
  final int minutos;
  final int raciones;
  final OrigenReceta origen;
  final String? urlOrigen;
  final bool alergenosRevisados;
  final bool archivada;

  /// Nota de la casa (esquema 2).
  final String? nota;

  /// Fichero de la foto en la carpeta de fotos de la app (esquema 2).
  final String? foto;

  /// Temporada en la que apetece (esquema 2).
  final Temporada temporada;

  /// Receta de la que esta es una versión (esquema 2).
  final int? versionDe;

  /// Estilo del plato (esquema 3).
  final Estilo? estilo;

  /// Técnica principal de cocción (esquema 3).
  final Tecnica? tecnica;

  /// Papel en la comida (esquema 3).
  final Formato? formato;

  /// Guion por fases en JSON compacto (esquema 4).
  final String? guion;

  /// Cultura del plato (esquema 9).
  final Cultura? cultura;

  /// Coste aproximado (esquema 9).
  final Coste? coste;

  /// Sirve también para desayuno o merienda (esquema 9).
  final bool aptaDesayuno;

  /// Alias locales en JSON (esquema 10): otros nombres del plato.
  final String? alias;
  final String creadaEn;
  final String actualizadaEn;
  const FilaReceta({
    required this.id,
    required this.titulo,
    required this.grupo,
    required this.aptaComida,
    required this.aptaCena,
    required this.minutos,
    required this.raciones,
    required this.origen,
    this.urlOrigen,
    required this.alergenosRevisados,
    required this.archivada,
    this.nota,
    this.foto,
    required this.temporada,
    this.versionDe,
    this.estilo,
    this.tecnica,
    this.formato,
    this.guion,
    this.cultura,
    this.coste,
    required this.aptaDesayuno,
    this.alias,
    required this.creadaEn,
    required this.actualizadaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['titulo'] = Variable<String>(titulo);
    {
      map['grupo'] = Variable<String>(
        $RecetasTable.$convertergrupo.toSql(grupo),
      );
    }
    map['apta_comida'] = Variable<bool>(aptaComida);
    map['apta_cena'] = Variable<bool>(aptaCena);
    map['minutos'] = Variable<int>(minutos);
    map['raciones'] = Variable<int>(raciones);
    {
      map['origen'] = Variable<String>(
        $RecetasTable.$converterorigen.toSql(origen),
      );
    }
    if (!nullToAbsent || urlOrigen != null) {
      map['url_origen'] = Variable<String>(urlOrigen);
    }
    map['alergenos_revisados'] = Variable<bool>(alergenosRevisados);
    map['archivada'] = Variable<bool>(archivada);
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    if (!nullToAbsent || foto != null) {
      map['foto'] = Variable<String>(foto);
    }
    {
      map['temporada'] = Variable<String>(
        $RecetasTable.$convertertemporada.toSql(temporada),
      );
    }
    if (!nullToAbsent || versionDe != null) {
      map['version_de'] = Variable<int>(versionDe);
    }
    if (!nullToAbsent || estilo != null) {
      map['estilo'] = Variable<String>(
        $RecetasTable.$converterestilon.toSql(estilo),
      );
    }
    if (!nullToAbsent || tecnica != null) {
      map['tecnica'] = Variable<String>(
        $RecetasTable.$convertertecnican.toSql(tecnica),
      );
    }
    if (!nullToAbsent || formato != null) {
      map['formato'] = Variable<String>(
        $RecetasTable.$converterformaton.toSql(formato),
      );
    }
    if (!nullToAbsent || guion != null) {
      map['guion'] = Variable<String>(guion);
    }
    if (!nullToAbsent || cultura != null) {
      map['cultura'] = Variable<String>(
        $RecetasTable.$converterculturan.toSql(cultura),
      );
    }
    if (!nullToAbsent || coste != null) {
      map['coste'] = Variable<String>(
        $RecetasTable.$convertercosten.toSql(coste),
      );
    }
    map['apta_desayuno'] = Variable<bool>(aptaDesayuno);
    if (!nullToAbsent || alias != null) {
      map['alias'] = Variable<String>(alias);
    }
    map['creada_en'] = Variable<String>(creadaEn);
    map['actualizada_en'] = Variable<String>(actualizadaEn);
    return map;
  }

  RecetasCompanion toCompanion(bool nullToAbsent) {
    return RecetasCompanion(
      id: Value(id),
      titulo: Value(titulo),
      grupo: Value(grupo),
      aptaComida: Value(aptaComida),
      aptaCena: Value(aptaCena),
      minutos: Value(minutos),
      raciones: Value(raciones),
      origen: Value(origen),
      urlOrigen: urlOrigen == null && nullToAbsent
          ? const Value.absent()
          : Value(urlOrigen),
      alergenosRevisados: Value(alergenosRevisados),
      archivada: Value(archivada),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      foto: foto == null && nullToAbsent ? const Value.absent() : Value(foto),
      temporada: Value(temporada),
      versionDe: versionDe == null && nullToAbsent
          ? const Value.absent()
          : Value(versionDe),
      estilo: estilo == null && nullToAbsent
          ? const Value.absent()
          : Value(estilo),
      tecnica: tecnica == null && nullToAbsent
          ? const Value.absent()
          : Value(tecnica),
      formato: formato == null && nullToAbsent
          ? const Value.absent()
          : Value(formato),
      guion: guion == null && nullToAbsent
          ? const Value.absent()
          : Value(guion),
      cultura: cultura == null && nullToAbsent
          ? const Value.absent()
          : Value(cultura),
      coste: coste == null && nullToAbsent
          ? const Value.absent()
          : Value(coste),
      aptaDesayuno: Value(aptaDesayuno),
      alias: alias == null && nullToAbsent
          ? const Value.absent()
          : Value(alias),
      creadaEn: Value(creadaEn),
      actualizadaEn: Value(actualizadaEn),
    );
  }

  factory FilaReceta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaReceta(
      id: serializer.fromJson<int>(json['id']),
      titulo: serializer.fromJson<String>(json['titulo']),
      grupo: $RecetasTable.$convertergrupo.fromJson(
        serializer.fromJson<String>(json['grupo']),
      ),
      aptaComida: serializer.fromJson<bool>(json['aptaComida']),
      aptaCena: serializer.fromJson<bool>(json['aptaCena']),
      minutos: serializer.fromJson<int>(json['minutos']),
      raciones: serializer.fromJson<int>(json['raciones']),
      origen: $RecetasTable.$converterorigen.fromJson(
        serializer.fromJson<String>(json['origen']),
      ),
      urlOrigen: serializer.fromJson<String?>(json['urlOrigen']),
      alergenosRevisados: serializer.fromJson<bool>(json['alergenosRevisados']),
      archivada: serializer.fromJson<bool>(json['archivada']),
      nota: serializer.fromJson<String?>(json['nota']),
      foto: serializer.fromJson<String?>(json['foto']),
      temporada: $RecetasTable.$convertertemporada.fromJson(
        serializer.fromJson<String>(json['temporada']),
      ),
      versionDe: serializer.fromJson<int?>(json['versionDe']),
      estilo: $RecetasTable.$converterestilon.fromJson(
        serializer.fromJson<String?>(json['estilo']),
      ),
      tecnica: $RecetasTable.$convertertecnican.fromJson(
        serializer.fromJson<String?>(json['tecnica']),
      ),
      formato: $RecetasTable.$converterformaton.fromJson(
        serializer.fromJson<String?>(json['formato']),
      ),
      guion: serializer.fromJson<String?>(json['guion']),
      cultura: $RecetasTable.$converterculturan.fromJson(
        serializer.fromJson<String?>(json['cultura']),
      ),
      coste: $RecetasTable.$convertercosten.fromJson(
        serializer.fromJson<String?>(json['coste']),
      ),
      aptaDesayuno: serializer.fromJson<bool>(json['aptaDesayuno']),
      alias: serializer.fromJson<String?>(json['alias']),
      creadaEn: serializer.fromJson<String>(json['creadaEn']),
      actualizadaEn: serializer.fromJson<String>(json['actualizadaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titulo': serializer.toJson<String>(titulo),
      'grupo': serializer.toJson<String>(
        $RecetasTable.$convertergrupo.toJson(grupo),
      ),
      'aptaComida': serializer.toJson<bool>(aptaComida),
      'aptaCena': serializer.toJson<bool>(aptaCena),
      'minutos': serializer.toJson<int>(minutos),
      'raciones': serializer.toJson<int>(raciones),
      'origen': serializer.toJson<String>(
        $RecetasTable.$converterorigen.toJson(origen),
      ),
      'urlOrigen': serializer.toJson<String?>(urlOrigen),
      'alergenosRevisados': serializer.toJson<bool>(alergenosRevisados),
      'archivada': serializer.toJson<bool>(archivada),
      'nota': serializer.toJson<String?>(nota),
      'foto': serializer.toJson<String?>(foto),
      'temporada': serializer.toJson<String>(
        $RecetasTable.$convertertemporada.toJson(temporada),
      ),
      'versionDe': serializer.toJson<int?>(versionDe),
      'estilo': serializer.toJson<String?>(
        $RecetasTable.$converterestilon.toJson(estilo),
      ),
      'tecnica': serializer.toJson<String?>(
        $RecetasTable.$convertertecnican.toJson(tecnica),
      ),
      'formato': serializer.toJson<String?>(
        $RecetasTable.$converterformaton.toJson(formato),
      ),
      'guion': serializer.toJson<String?>(guion),
      'cultura': serializer.toJson<String?>(
        $RecetasTable.$converterculturan.toJson(cultura),
      ),
      'coste': serializer.toJson<String?>(
        $RecetasTable.$convertercosten.toJson(coste),
      ),
      'aptaDesayuno': serializer.toJson<bool>(aptaDesayuno),
      'alias': serializer.toJson<String?>(alias),
      'creadaEn': serializer.toJson<String>(creadaEn),
      'actualizadaEn': serializer.toJson<String>(actualizadaEn),
    };
  }

  FilaReceta copyWith({
    int? id,
    String? titulo,
    GrupoPlato? grupo,
    bool? aptaComida,
    bool? aptaCena,
    int? minutos,
    int? raciones,
    OrigenReceta? origen,
    Value<String?> urlOrigen = const Value.absent(),
    bool? alergenosRevisados,
    bool? archivada,
    Value<String?> nota = const Value.absent(),
    Value<String?> foto = const Value.absent(),
    Temporada? temporada,
    Value<int?> versionDe = const Value.absent(),
    Value<Estilo?> estilo = const Value.absent(),
    Value<Tecnica?> tecnica = const Value.absent(),
    Value<Formato?> formato = const Value.absent(),
    Value<String?> guion = const Value.absent(),
    Value<Cultura?> cultura = const Value.absent(),
    Value<Coste?> coste = const Value.absent(),
    bool? aptaDesayuno,
    Value<String?> alias = const Value.absent(),
    String? creadaEn,
    String? actualizadaEn,
  }) => FilaReceta(
    id: id ?? this.id,
    titulo: titulo ?? this.titulo,
    grupo: grupo ?? this.grupo,
    aptaComida: aptaComida ?? this.aptaComida,
    aptaCena: aptaCena ?? this.aptaCena,
    minutos: minutos ?? this.minutos,
    raciones: raciones ?? this.raciones,
    origen: origen ?? this.origen,
    urlOrigen: urlOrigen.present ? urlOrigen.value : this.urlOrigen,
    alergenosRevisados: alergenosRevisados ?? this.alergenosRevisados,
    archivada: archivada ?? this.archivada,
    nota: nota.present ? nota.value : this.nota,
    foto: foto.present ? foto.value : this.foto,
    temporada: temporada ?? this.temporada,
    versionDe: versionDe.present ? versionDe.value : this.versionDe,
    estilo: estilo.present ? estilo.value : this.estilo,
    tecnica: tecnica.present ? tecnica.value : this.tecnica,
    formato: formato.present ? formato.value : this.formato,
    guion: guion.present ? guion.value : this.guion,
    cultura: cultura.present ? cultura.value : this.cultura,
    coste: coste.present ? coste.value : this.coste,
    aptaDesayuno: aptaDesayuno ?? this.aptaDesayuno,
    alias: alias.present ? alias.value : this.alias,
    creadaEn: creadaEn ?? this.creadaEn,
    actualizadaEn: actualizadaEn ?? this.actualizadaEn,
  );
  FilaReceta copyWithCompanion(RecetasCompanion data) {
    return FilaReceta(
      id: data.id.present ? data.id.value : this.id,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      grupo: data.grupo.present ? data.grupo.value : this.grupo,
      aptaComida: data.aptaComida.present
          ? data.aptaComida.value
          : this.aptaComida,
      aptaCena: data.aptaCena.present ? data.aptaCena.value : this.aptaCena,
      minutos: data.minutos.present ? data.minutos.value : this.minutos,
      raciones: data.raciones.present ? data.raciones.value : this.raciones,
      origen: data.origen.present ? data.origen.value : this.origen,
      urlOrigen: data.urlOrigen.present ? data.urlOrigen.value : this.urlOrigen,
      alergenosRevisados: data.alergenosRevisados.present
          ? data.alergenosRevisados.value
          : this.alergenosRevisados,
      archivada: data.archivada.present ? data.archivada.value : this.archivada,
      nota: data.nota.present ? data.nota.value : this.nota,
      foto: data.foto.present ? data.foto.value : this.foto,
      temporada: data.temporada.present ? data.temporada.value : this.temporada,
      versionDe: data.versionDe.present ? data.versionDe.value : this.versionDe,
      estilo: data.estilo.present ? data.estilo.value : this.estilo,
      tecnica: data.tecnica.present ? data.tecnica.value : this.tecnica,
      formato: data.formato.present ? data.formato.value : this.formato,
      guion: data.guion.present ? data.guion.value : this.guion,
      cultura: data.cultura.present ? data.cultura.value : this.cultura,
      coste: data.coste.present ? data.coste.value : this.coste,
      aptaDesayuno: data.aptaDesayuno.present
          ? data.aptaDesayuno.value
          : this.aptaDesayuno,
      alias: data.alias.present ? data.alias.value : this.alias,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
      actualizadaEn: data.actualizadaEn.present
          ? data.actualizadaEn.value
          : this.actualizadaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaReceta(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('grupo: $grupo, ')
          ..write('aptaComida: $aptaComida, ')
          ..write('aptaCena: $aptaCena, ')
          ..write('minutos: $minutos, ')
          ..write('raciones: $raciones, ')
          ..write('origen: $origen, ')
          ..write('urlOrigen: $urlOrigen, ')
          ..write('alergenosRevisados: $alergenosRevisados, ')
          ..write('archivada: $archivada, ')
          ..write('nota: $nota, ')
          ..write('foto: $foto, ')
          ..write('temporada: $temporada, ')
          ..write('versionDe: $versionDe, ')
          ..write('estilo: $estilo, ')
          ..write('tecnica: $tecnica, ')
          ..write('formato: $formato, ')
          ..write('guion: $guion, ')
          ..write('cultura: $cultura, ')
          ..write('coste: $coste, ')
          ..write('aptaDesayuno: $aptaDesayuno, ')
          ..write('alias: $alias, ')
          ..write('creadaEn: $creadaEn, ')
          ..write('actualizadaEn: $actualizadaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    titulo,
    grupo,
    aptaComida,
    aptaCena,
    minutos,
    raciones,
    origen,
    urlOrigen,
    alergenosRevisados,
    archivada,
    nota,
    foto,
    temporada,
    versionDe,
    estilo,
    tecnica,
    formato,
    guion,
    cultura,
    coste,
    aptaDesayuno,
    alias,
    creadaEn,
    actualizadaEn,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaReceta &&
          other.id == this.id &&
          other.titulo == this.titulo &&
          other.grupo == this.grupo &&
          other.aptaComida == this.aptaComida &&
          other.aptaCena == this.aptaCena &&
          other.minutos == this.minutos &&
          other.raciones == this.raciones &&
          other.origen == this.origen &&
          other.urlOrigen == this.urlOrigen &&
          other.alergenosRevisados == this.alergenosRevisados &&
          other.archivada == this.archivada &&
          other.nota == this.nota &&
          other.foto == this.foto &&
          other.temporada == this.temporada &&
          other.versionDe == this.versionDe &&
          other.estilo == this.estilo &&
          other.tecnica == this.tecnica &&
          other.formato == this.formato &&
          other.guion == this.guion &&
          other.cultura == this.cultura &&
          other.coste == this.coste &&
          other.aptaDesayuno == this.aptaDesayuno &&
          other.alias == this.alias &&
          other.creadaEn == this.creadaEn &&
          other.actualizadaEn == this.actualizadaEn);
}

class RecetasCompanion extends UpdateCompanion<FilaReceta> {
  final Value<int> id;
  final Value<String> titulo;
  final Value<GrupoPlato> grupo;
  final Value<bool> aptaComida;
  final Value<bool> aptaCena;
  final Value<int> minutos;
  final Value<int> raciones;
  final Value<OrigenReceta> origen;
  final Value<String?> urlOrigen;
  final Value<bool> alergenosRevisados;
  final Value<bool> archivada;
  final Value<String?> nota;
  final Value<String?> foto;
  final Value<Temporada> temporada;
  final Value<int?> versionDe;
  final Value<Estilo?> estilo;
  final Value<Tecnica?> tecnica;
  final Value<Formato?> formato;
  final Value<String?> guion;
  final Value<Cultura?> cultura;
  final Value<Coste?> coste;
  final Value<bool> aptaDesayuno;
  final Value<String?> alias;
  final Value<String> creadaEn;
  final Value<String> actualizadaEn;
  const RecetasCompanion({
    this.id = const Value.absent(),
    this.titulo = const Value.absent(),
    this.grupo = const Value.absent(),
    this.aptaComida = const Value.absent(),
    this.aptaCena = const Value.absent(),
    this.minutos = const Value.absent(),
    this.raciones = const Value.absent(),
    this.origen = const Value.absent(),
    this.urlOrigen = const Value.absent(),
    this.alergenosRevisados = const Value.absent(),
    this.archivada = const Value.absent(),
    this.nota = const Value.absent(),
    this.foto = const Value.absent(),
    this.temporada = const Value.absent(),
    this.versionDe = const Value.absent(),
    this.estilo = const Value.absent(),
    this.tecnica = const Value.absent(),
    this.formato = const Value.absent(),
    this.guion = const Value.absent(),
    this.cultura = const Value.absent(),
    this.coste = const Value.absent(),
    this.aptaDesayuno = const Value.absent(),
    this.alias = const Value.absent(),
    this.creadaEn = const Value.absent(),
    this.actualizadaEn = const Value.absent(),
  });
  RecetasCompanion.insert({
    this.id = const Value.absent(),
    required String titulo,
    required GrupoPlato grupo,
    required bool aptaComida,
    required bool aptaCena,
    required int minutos,
    required int raciones,
    required OrigenReceta origen,
    this.urlOrigen = const Value.absent(),
    required bool alergenosRevisados,
    this.archivada = const Value.absent(),
    this.nota = const Value.absent(),
    this.foto = const Value.absent(),
    this.temporada = const Value.absent(),
    this.versionDe = const Value.absent(),
    this.estilo = const Value.absent(),
    this.tecnica = const Value.absent(),
    this.formato = const Value.absent(),
    this.guion = const Value.absent(),
    this.cultura = const Value.absent(),
    this.coste = const Value.absent(),
    this.aptaDesayuno = const Value.absent(),
    this.alias = const Value.absent(),
    required String creadaEn,
    required String actualizadaEn,
  }) : titulo = Value(titulo),
       grupo = Value(grupo),
       aptaComida = Value(aptaComida),
       aptaCena = Value(aptaCena),
       minutos = Value(minutos),
       raciones = Value(raciones),
       origen = Value(origen),
       alergenosRevisados = Value(alergenosRevisados),
       creadaEn = Value(creadaEn),
       actualizadaEn = Value(actualizadaEn);
  static Insertable<FilaReceta> custom({
    Expression<int>? id,
    Expression<String>? titulo,
    Expression<String>? grupo,
    Expression<bool>? aptaComida,
    Expression<bool>? aptaCena,
    Expression<int>? minutos,
    Expression<int>? raciones,
    Expression<String>? origen,
    Expression<String>? urlOrigen,
    Expression<bool>? alergenosRevisados,
    Expression<bool>? archivada,
    Expression<String>? nota,
    Expression<String>? foto,
    Expression<String>? temporada,
    Expression<int>? versionDe,
    Expression<String>? estilo,
    Expression<String>? tecnica,
    Expression<String>? formato,
    Expression<String>? guion,
    Expression<String>? cultura,
    Expression<String>? coste,
    Expression<bool>? aptaDesayuno,
    Expression<String>? alias,
    Expression<String>? creadaEn,
    Expression<String>? actualizadaEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titulo != null) 'titulo': titulo,
      if (grupo != null) 'grupo': grupo,
      if (aptaComida != null) 'apta_comida': aptaComida,
      if (aptaCena != null) 'apta_cena': aptaCena,
      if (minutos != null) 'minutos': minutos,
      if (raciones != null) 'raciones': raciones,
      if (origen != null) 'origen': origen,
      if (urlOrigen != null) 'url_origen': urlOrigen,
      if (alergenosRevisados != null) 'alergenos_revisados': alergenosRevisados,
      if (archivada != null) 'archivada': archivada,
      if (nota != null) 'nota': nota,
      if (foto != null) 'foto': foto,
      if (temporada != null) 'temporada': temporada,
      if (versionDe != null) 'version_de': versionDe,
      if (estilo != null) 'estilo': estilo,
      if (tecnica != null) 'tecnica': tecnica,
      if (formato != null) 'formato': formato,
      if (guion != null) 'guion': guion,
      if (cultura != null) 'cultura': cultura,
      if (coste != null) 'coste': coste,
      if (aptaDesayuno != null) 'apta_desayuno': aptaDesayuno,
      if (alias != null) 'alias': alias,
      if (creadaEn != null) 'creada_en': creadaEn,
      if (actualizadaEn != null) 'actualizada_en': actualizadaEn,
    });
  }

  RecetasCompanion copyWith({
    Value<int>? id,
    Value<String>? titulo,
    Value<GrupoPlato>? grupo,
    Value<bool>? aptaComida,
    Value<bool>? aptaCena,
    Value<int>? minutos,
    Value<int>? raciones,
    Value<OrigenReceta>? origen,
    Value<String?>? urlOrigen,
    Value<bool>? alergenosRevisados,
    Value<bool>? archivada,
    Value<String?>? nota,
    Value<String?>? foto,
    Value<Temporada>? temporada,
    Value<int?>? versionDe,
    Value<Estilo?>? estilo,
    Value<Tecnica?>? tecnica,
    Value<Formato?>? formato,
    Value<String?>? guion,
    Value<Cultura?>? cultura,
    Value<Coste?>? coste,
    Value<bool>? aptaDesayuno,
    Value<String?>? alias,
    Value<String>? creadaEn,
    Value<String>? actualizadaEn,
  }) {
    return RecetasCompanion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      grupo: grupo ?? this.grupo,
      aptaComida: aptaComida ?? this.aptaComida,
      aptaCena: aptaCena ?? this.aptaCena,
      minutos: minutos ?? this.minutos,
      raciones: raciones ?? this.raciones,
      origen: origen ?? this.origen,
      urlOrigen: urlOrigen ?? this.urlOrigen,
      alergenosRevisados: alergenosRevisados ?? this.alergenosRevisados,
      archivada: archivada ?? this.archivada,
      nota: nota ?? this.nota,
      foto: foto ?? this.foto,
      temporada: temporada ?? this.temporada,
      versionDe: versionDe ?? this.versionDe,
      estilo: estilo ?? this.estilo,
      tecnica: tecnica ?? this.tecnica,
      formato: formato ?? this.formato,
      guion: guion ?? this.guion,
      cultura: cultura ?? this.cultura,
      coste: coste ?? this.coste,
      aptaDesayuno: aptaDesayuno ?? this.aptaDesayuno,
      alias: alias ?? this.alias,
      creadaEn: creadaEn ?? this.creadaEn,
      actualizadaEn: actualizadaEn ?? this.actualizadaEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (grupo.present) {
      map['grupo'] = Variable<String>(
        $RecetasTable.$convertergrupo.toSql(grupo.value),
      );
    }
    if (aptaComida.present) {
      map['apta_comida'] = Variable<bool>(aptaComida.value);
    }
    if (aptaCena.present) {
      map['apta_cena'] = Variable<bool>(aptaCena.value);
    }
    if (minutos.present) {
      map['minutos'] = Variable<int>(minutos.value);
    }
    if (raciones.present) {
      map['raciones'] = Variable<int>(raciones.value);
    }
    if (origen.present) {
      map['origen'] = Variable<String>(
        $RecetasTable.$converterorigen.toSql(origen.value),
      );
    }
    if (urlOrigen.present) {
      map['url_origen'] = Variable<String>(urlOrigen.value);
    }
    if (alergenosRevisados.present) {
      map['alergenos_revisados'] = Variable<bool>(alergenosRevisados.value);
    }
    if (archivada.present) {
      map['archivada'] = Variable<bool>(archivada.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (foto.present) {
      map['foto'] = Variable<String>(foto.value);
    }
    if (temporada.present) {
      map['temporada'] = Variable<String>(
        $RecetasTable.$convertertemporada.toSql(temporada.value),
      );
    }
    if (versionDe.present) {
      map['version_de'] = Variable<int>(versionDe.value);
    }
    if (estilo.present) {
      map['estilo'] = Variable<String>(
        $RecetasTable.$converterestilon.toSql(estilo.value),
      );
    }
    if (tecnica.present) {
      map['tecnica'] = Variable<String>(
        $RecetasTable.$convertertecnican.toSql(tecnica.value),
      );
    }
    if (formato.present) {
      map['formato'] = Variable<String>(
        $RecetasTable.$converterformaton.toSql(formato.value),
      );
    }
    if (guion.present) {
      map['guion'] = Variable<String>(guion.value);
    }
    if (cultura.present) {
      map['cultura'] = Variable<String>(
        $RecetasTable.$converterculturan.toSql(cultura.value),
      );
    }
    if (coste.present) {
      map['coste'] = Variable<String>(
        $RecetasTable.$convertercosten.toSql(coste.value),
      );
    }
    if (aptaDesayuno.present) {
      map['apta_desayuno'] = Variable<bool>(aptaDesayuno.value);
    }
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (creadaEn.present) {
      map['creada_en'] = Variable<String>(creadaEn.value);
    }
    if (actualizadaEn.present) {
      map['actualizada_en'] = Variable<String>(actualizadaEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecetasCompanion(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('grupo: $grupo, ')
          ..write('aptaComida: $aptaComida, ')
          ..write('aptaCena: $aptaCena, ')
          ..write('minutos: $minutos, ')
          ..write('raciones: $raciones, ')
          ..write('origen: $origen, ')
          ..write('urlOrigen: $urlOrigen, ')
          ..write('alergenosRevisados: $alergenosRevisados, ')
          ..write('archivada: $archivada, ')
          ..write('nota: $nota, ')
          ..write('foto: $foto, ')
          ..write('temporada: $temporada, ')
          ..write('versionDe: $versionDe, ')
          ..write('estilo: $estilo, ')
          ..write('tecnica: $tecnica, ')
          ..write('formato: $formato, ')
          ..write('guion: $guion, ')
          ..write('cultura: $cultura, ')
          ..write('coste: $coste, ')
          ..write('aptaDesayuno: $aptaDesayuno, ')
          ..write('alias: $alias, ')
          ..write('creadaEn: $creadaEn, ')
          ..write('actualizadaEn: $actualizadaEn')
          ..write(')'))
        .toString();
  }
}

class $RecetaAlergenosTable extends RecetaAlergenos
    with TableInfo<$RecetaAlergenosTable, RecetaAlergeno> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecetaAlergenosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Alergeno, String> alergeno =
      GeneratedColumn<String>(
        'alergeno',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Alergeno>($RecetaAlergenosTable.$converteralergeno);
  @override
  List<GeneratedColumn> get $columns => [recetaId, alergeno];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receta_alergenos';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecetaAlergeno> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recetaId, alergeno};
  @override
  RecetaAlergeno map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecetaAlergeno(
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      alergeno: $RecetaAlergenosTable.$converteralergeno.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}alergeno'],
        )!,
      ),
    );
  }

  @override
  $RecetaAlergenosTable createAlias(String alias) {
    return $RecetaAlergenosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Alergeno, String, String> $converteralergeno =
      const EnumNameConverter<Alergeno>(Alergeno.values);
}

class RecetaAlergeno extends DataClass implements Insertable<RecetaAlergeno> {
  final int recetaId;
  final Alergeno alergeno;
  const RecetaAlergeno({required this.recetaId, required this.alergeno});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['receta_id'] = Variable<int>(recetaId);
    {
      map['alergeno'] = Variable<String>(
        $RecetaAlergenosTable.$converteralergeno.toSql(alergeno),
      );
    }
    return map;
  }

  RecetaAlergenosCompanion toCompanion(bool nullToAbsent) {
    return RecetaAlergenosCompanion(
      recetaId: Value(recetaId),
      alergeno: Value(alergeno),
    );
  }

  factory RecetaAlergeno.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecetaAlergeno(
      recetaId: serializer.fromJson<int>(json['recetaId']),
      alergeno: $RecetaAlergenosTable.$converteralergeno.fromJson(
        serializer.fromJson<String>(json['alergeno']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recetaId': serializer.toJson<int>(recetaId),
      'alergeno': serializer.toJson<String>(
        $RecetaAlergenosTable.$converteralergeno.toJson(alergeno),
      ),
    };
  }

  RecetaAlergeno copyWith({int? recetaId, Alergeno? alergeno}) =>
      RecetaAlergeno(
        recetaId: recetaId ?? this.recetaId,
        alergeno: alergeno ?? this.alergeno,
      );
  RecetaAlergeno copyWithCompanion(RecetaAlergenosCompanion data) {
    return RecetaAlergeno(
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      alergeno: data.alergeno.present ? data.alergeno.value : this.alergeno,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecetaAlergeno(')
          ..write('recetaId: $recetaId, ')
          ..write('alergeno: $alergeno')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(recetaId, alergeno);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecetaAlergeno &&
          other.recetaId == this.recetaId &&
          other.alergeno == this.alergeno);
}

class RecetaAlergenosCompanion extends UpdateCompanion<RecetaAlergeno> {
  final Value<int> recetaId;
  final Value<Alergeno> alergeno;
  final Value<int> rowid;
  const RecetaAlergenosCompanion({
    this.recetaId = const Value.absent(),
    this.alergeno = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecetaAlergenosCompanion.insert({
    required int recetaId,
    required Alergeno alergeno,
    this.rowid = const Value.absent(),
  }) : recetaId = Value(recetaId),
       alergeno = Value(alergeno);
  static Insertable<RecetaAlergeno> custom({
    Expression<int>? recetaId,
    Expression<String>? alergeno,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recetaId != null) 'receta_id': recetaId,
      if (alergeno != null) 'alergeno': alergeno,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecetaAlergenosCompanion copyWith({
    Value<int>? recetaId,
    Value<Alergeno>? alergeno,
    Value<int>? rowid,
  }) {
    return RecetaAlergenosCompanion(
      recetaId: recetaId ?? this.recetaId,
      alergeno: alergeno ?? this.alergeno,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (alergeno.present) {
      map['alergeno'] = Variable<String>(
        $RecetaAlergenosTable.$converteralergeno.toSql(alergeno.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecetaAlergenosCompanion(')
          ..write('recetaId: $recetaId, ')
          ..write('alergeno: $alergeno, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecetaDietasTable extends RecetaDietas
    with TableInfo<$RecetaDietasTable, RecetaDieta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecetaDietasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoDieta, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoDieta>($RecetaDietasTable.$convertertipo);
  @override
  List<GeneratedColumn> get $columns => [recetaId, tipo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receta_dietas';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecetaDieta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recetaId, tipo};
  @override
  RecetaDieta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecetaDieta(
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      tipo: $RecetaDietasTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
    );
  }

  @override
  $RecetaDietasTable createAlias(String alias) {
    return $RecetaDietasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoDieta, String, String> $convertertipo =
      const EnumNameConverter<TipoDieta>(TipoDieta.values);
}

class RecetaDieta extends DataClass implements Insertable<RecetaDieta> {
  final int recetaId;
  final TipoDieta tipo;
  const RecetaDieta({required this.recetaId, required this.tipo});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['receta_id'] = Variable<int>(recetaId);
    {
      map['tipo'] = Variable<String>(
        $RecetaDietasTable.$convertertipo.toSql(tipo),
      );
    }
    return map;
  }

  RecetaDietasCompanion toCompanion(bool nullToAbsent) {
    return RecetaDietasCompanion(recetaId: Value(recetaId), tipo: Value(tipo));
  }

  factory RecetaDieta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecetaDieta(
      recetaId: serializer.fromJson<int>(json['recetaId']),
      tipo: $RecetaDietasTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recetaId': serializer.toJson<int>(recetaId),
      'tipo': serializer.toJson<String>(
        $RecetaDietasTable.$convertertipo.toJson(tipo),
      ),
    };
  }

  RecetaDieta copyWith({int? recetaId, TipoDieta? tipo}) =>
      RecetaDieta(recetaId: recetaId ?? this.recetaId, tipo: tipo ?? this.tipo);
  RecetaDieta copyWithCompanion(RecetaDietasCompanion data) {
    return RecetaDieta(
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecetaDieta(')
          ..write('recetaId: $recetaId, ')
          ..write('tipo: $tipo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(recetaId, tipo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecetaDieta &&
          other.recetaId == this.recetaId &&
          other.tipo == this.tipo);
}

class RecetaDietasCompanion extends UpdateCompanion<RecetaDieta> {
  final Value<int> recetaId;
  final Value<TipoDieta> tipo;
  final Value<int> rowid;
  const RecetaDietasCompanion({
    this.recetaId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecetaDietasCompanion.insert({
    required int recetaId,
    required TipoDieta tipo,
    this.rowid = const Value.absent(),
  }) : recetaId = Value(recetaId),
       tipo = Value(tipo);
  static Insertable<RecetaDieta> custom({
    Expression<int>? recetaId,
    Expression<String>? tipo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recetaId != null) 'receta_id': recetaId,
      if (tipo != null) 'tipo': tipo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecetaDietasCompanion copyWith({
    Value<int>? recetaId,
    Value<TipoDieta>? tipo,
    Value<int>? rowid,
  }) {
    return RecetaDietasCompanion(
      recetaId: recetaId ?? this.recetaId,
      tipo: tipo ?? this.tipo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $RecetaDietasTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecetaDietasCompanion(')
          ..write('recetaId: $recetaId, ')
          ..write('tipo: $tipo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IngredientesBaseTable extends IngredientesBase
    with TableInfo<$IngredientesBaseTable, FilaIngredienteBase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IngredientesBaseTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sinonimosMeta = const VerificationMeta(
    'sinonimos',
  );
  @override
  late final GeneratedColumn<String> sinonimos = GeneratedColumn<String>(
    'sinonimos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _basicoMeta = const VerificationMeta('basico');
  @override
  late final GeneratedColumn<bool> basico = GeneratedColumn<bool>(
    'basico',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("basico" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, sinonimos, basico];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ingredientes_base';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaIngredienteBase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('sinonimos')) {
      context.handle(
        _sinonimosMeta,
        sinonimos.isAcceptableOrUnknown(data['sinonimos']!, _sinonimosMeta),
      );
    }
    if (data.containsKey('basico')) {
      context.handle(
        _basicoMeta,
        basico.isAcceptableOrUnknown(data['basico']!, _basicoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaIngredienteBase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaIngredienteBase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      sinonimos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sinonimos'],
      )!,
      basico: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}basico'],
      )!,
    );
  }

  @override
  $IngredientesBaseTable createAlias(String alias) {
    return $IngredientesBaseTable(attachedDatabase, alias);
  }
}

class FilaIngredienteBase extends DataClass
    implements Insertable<FilaIngredienteBase> {
  final int id;
  final String nombre;

  /// Sinónimos separados por comas.
  final String sinonimos;
  final bool basico;
  const FilaIngredienteBase({
    required this.id,
    required this.nombre,
    required this.sinonimos,
    required this.basico,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['sinonimos'] = Variable<String>(sinonimos);
    map['basico'] = Variable<bool>(basico);
    return map;
  }

  IngredientesBaseCompanion toCompanion(bool nullToAbsent) {
    return IngredientesBaseCompanion(
      id: Value(id),
      nombre: Value(nombre),
      sinonimos: Value(sinonimos),
      basico: Value(basico),
    );
  }

  factory FilaIngredienteBase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaIngredienteBase(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      sinonimos: serializer.fromJson<String>(json['sinonimos']),
      basico: serializer.fromJson<bool>(json['basico']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'sinonimos': serializer.toJson<String>(sinonimos),
      'basico': serializer.toJson<bool>(basico),
    };
  }

  FilaIngredienteBase copyWith({
    int? id,
    String? nombre,
    String? sinonimos,
    bool? basico,
  }) => FilaIngredienteBase(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    sinonimos: sinonimos ?? this.sinonimos,
    basico: basico ?? this.basico,
  );
  FilaIngredienteBase copyWithCompanion(IngredientesBaseCompanion data) {
    return FilaIngredienteBase(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      sinonimos: data.sinonimos.present ? data.sinonimos.value : this.sinonimos,
      basico: data.basico.present ? data.basico.value : this.basico,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaIngredienteBase(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('sinonimos: $sinonimos, ')
          ..write('basico: $basico')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, sinonimos, basico);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaIngredienteBase &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.sinonimos == this.sinonimos &&
          other.basico == this.basico);
}

class IngredientesBaseCompanion extends UpdateCompanion<FilaIngredienteBase> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> sinonimos;
  final Value<bool> basico;
  const IngredientesBaseCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.sinonimos = const Value.absent(),
    this.basico = const Value.absent(),
  });
  IngredientesBaseCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.sinonimos = const Value.absent(),
    this.basico = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<FilaIngredienteBase> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? sinonimos,
    Expression<bool>? basico,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (sinonimos != null) 'sinonimos': sinonimos,
      if (basico != null) 'basico': basico,
    });
  }

  IngredientesBaseCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? sinonimos,
    Value<bool>? basico,
  }) {
    return IngredientesBaseCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      sinonimos: sinonimos ?? this.sinonimos,
      basico: basico ?? this.basico,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (sinonimos.present) {
      map['sinonimos'] = Variable<String>(sinonimos.value);
    }
    if (basico.present) {
      map['basico'] = Variable<bool>(basico.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IngredientesBaseCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('sinonimos: $sinonimos, ')
          ..write('basico: $basico')
          ..write(')'))
        .toString();
  }
}

class $IngredientesTable extends Ingredientes
    with TableInfo<$IngredientesTable, FilaIngrediente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IngredientesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textoMeta = const VerificationMeta('texto');
  @override
  late final GeneratedColumn<String> texto = GeneratedColumn<String>(
    'texto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseIdMeta = const VerificationMeta('baseId');
  @override
  late final GeneratedColumn<int> baseId = GeneratedColumn<int>(
    'base_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredientes_base (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, recetaId, orden, texto, baseId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ingredientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaIngrediente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    } else if (isInserting) {
      context.missing(_ordenMeta);
    }
    if (data.containsKey('texto')) {
      context.handle(
        _textoMeta,
        texto.isAcceptableOrUnknown(data['texto']!, _textoMeta),
      );
    } else if (isInserting) {
      context.missing(_textoMeta);
    }
    if (data.containsKey('base_id')) {
      context.handle(
        _baseIdMeta,
        baseId.isAcceptableOrUnknown(data['base_id']!, _baseIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaIngrediente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaIngrediente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
      texto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texto'],
      )!,
      baseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_id'],
      ),
    );
  }

  @override
  $IngredientesTable createAlias(String alias) {
    return $IngredientesTable(attachedDatabase, alias);
  }
}

class FilaIngrediente extends DataClass implements Insertable<FilaIngrediente> {
  final int id;
  final int recetaId;
  final int orden;
  final String texto;
  final int? baseId;
  const FilaIngrediente({
    required this.id,
    required this.recetaId,
    required this.orden,
    required this.texto,
    this.baseId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['receta_id'] = Variable<int>(recetaId);
    map['orden'] = Variable<int>(orden);
    map['texto'] = Variable<String>(texto);
    if (!nullToAbsent || baseId != null) {
      map['base_id'] = Variable<int>(baseId);
    }
    return map;
  }

  IngredientesCompanion toCompanion(bool nullToAbsent) {
    return IngredientesCompanion(
      id: Value(id),
      recetaId: Value(recetaId),
      orden: Value(orden),
      texto: Value(texto),
      baseId: baseId == null && nullToAbsent
          ? const Value.absent()
          : Value(baseId),
    );
  }

  factory FilaIngrediente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaIngrediente(
      id: serializer.fromJson<int>(json['id']),
      recetaId: serializer.fromJson<int>(json['recetaId']),
      orden: serializer.fromJson<int>(json['orden']),
      texto: serializer.fromJson<String>(json['texto']),
      baseId: serializer.fromJson<int?>(json['baseId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recetaId': serializer.toJson<int>(recetaId),
      'orden': serializer.toJson<int>(orden),
      'texto': serializer.toJson<String>(texto),
      'baseId': serializer.toJson<int?>(baseId),
    };
  }

  FilaIngrediente copyWith({
    int? id,
    int? recetaId,
    int? orden,
    String? texto,
    Value<int?> baseId = const Value.absent(),
  }) => FilaIngrediente(
    id: id ?? this.id,
    recetaId: recetaId ?? this.recetaId,
    orden: orden ?? this.orden,
    texto: texto ?? this.texto,
    baseId: baseId.present ? baseId.value : this.baseId,
  );
  FilaIngrediente copyWithCompanion(IngredientesCompanion data) {
    return FilaIngrediente(
      id: data.id.present ? data.id.value : this.id,
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      orden: data.orden.present ? data.orden.value : this.orden,
      texto: data.texto.present ? data.texto.value : this.texto,
      baseId: data.baseId.present ? data.baseId.value : this.baseId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaIngrediente(')
          ..write('id: $id, ')
          ..write('recetaId: $recetaId, ')
          ..write('orden: $orden, ')
          ..write('texto: $texto, ')
          ..write('baseId: $baseId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, recetaId, orden, texto, baseId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaIngrediente &&
          other.id == this.id &&
          other.recetaId == this.recetaId &&
          other.orden == this.orden &&
          other.texto == this.texto &&
          other.baseId == this.baseId);
}

class IngredientesCompanion extends UpdateCompanion<FilaIngrediente> {
  final Value<int> id;
  final Value<int> recetaId;
  final Value<int> orden;
  final Value<String> texto;
  final Value<int?> baseId;
  const IngredientesCompanion({
    this.id = const Value.absent(),
    this.recetaId = const Value.absent(),
    this.orden = const Value.absent(),
    this.texto = const Value.absent(),
    this.baseId = const Value.absent(),
  });
  IngredientesCompanion.insert({
    this.id = const Value.absent(),
    required int recetaId,
    required int orden,
    required String texto,
    this.baseId = const Value.absent(),
  }) : recetaId = Value(recetaId),
       orden = Value(orden),
       texto = Value(texto);
  static Insertable<FilaIngrediente> custom({
    Expression<int>? id,
    Expression<int>? recetaId,
    Expression<int>? orden,
    Expression<String>? texto,
    Expression<int>? baseId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recetaId != null) 'receta_id': recetaId,
      if (orden != null) 'orden': orden,
      if (texto != null) 'texto': texto,
      if (baseId != null) 'base_id': baseId,
    });
  }

  IngredientesCompanion copyWith({
    Value<int>? id,
    Value<int>? recetaId,
    Value<int>? orden,
    Value<String>? texto,
    Value<int?>? baseId,
  }) {
    return IngredientesCompanion(
      id: id ?? this.id,
      recetaId: recetaId ?? this.recetaId,
      orden: orden ?? this.orden,
      texto: texto ?? this.texto,
      baseId: baseId ?? this.baseId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (texto.present) {
      map['texto'] = Variable<String>(texto.value);
    }
    if (baseId.present) {
      map['base_id'] = Variable<int>(baseId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IngredientesCompanion(')
          ..write('id: $id, ')
          ..write('recetaId: $recetaId, ')
          ..write('orden: $orden, ')
          ..write('texto: $texto, ')
          ..write('baseId: $baseId')
          ..write(')'))
        .toString();
  }
}

class $PasosTable extends Pasos with TableInfo<$PasosTable, FilaPaso> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PasosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textoMeta = const VerificationMeta('texto');
  @override
  late final GeneratedColumn<String> texto = GeneratedColumn<String>(
    'texto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [recetaId, orden, texto];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pasos';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaPaso> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    } else if (isInserting) {
      context.missing(_ordenMeta);
    }
    if (data.containsKey('texto')) {
      context.handle(
        _textoMeta,
        texto.isAcceptableOrUnknown(data['texto']!, _textoMeta),
      );
    } else if (isInserting) {
      context.missing(_textoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recetaId, orden};
  @override
  FilaPaso map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaPaso(
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
      texto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texto'],
      )!,
    );
  }

  @override
  $PasosTable createAlias(String alias) {
    return $PasosTable(attachedDatabase, alias);
  }
}

class FilaPaso extends DataClass implements Insertable<FilaPaso> {
  final int recetaId;
  final int orden;
  final String texto;
  const FilaPaso({
    required this.recetaId,
    required this.orden,
    required this.texto,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['receta_id'] = Variable<int>(recetaId);
    map['orden'] = Variable<int>(orden);
    map['texto'] = Variable<String>(texto);
    return map;
  }

  PasosCompanion toCompanion(bool nullToAbsent) {
    return PasosCompanion(
      recetaId: Value(recetaId),
      orden: Value(orden),
      texto: Value(texto),
    );
  }

  factory FilaPaso.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaPaso(
      recetaId: serializer.fromJson<int>(json['recetaId']),
      orden: serializer.fromJson<int>(json['orden']),
      texto: serializer.fromJson<String>(json['texto']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recetaId': serializer.toJson<int>(recetaId),
      'orden': serializer.toJson<int>(orden),
      'texto': serializer.toJson<String>(texto),
    };
  }

  FilaPaso copyWith({int? recetaId, int? orden, String? texto}) => FilaPaso(
    recetaId: recetaId ?? this.recetaId,
    orden: orden ?? this.orden,
    texto: texto ?? this.texto,
  );
  FilaPaso copyWithCompanion(PasosCompanion data) {
    return FilaPaso(
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      orden: data.orden.present ? data.orden.value : this.orden,
      texto: data.texto.present ? data.texto.value : this.texto,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaPaso(')
          ..write('recetaId: $recetaId, ')
          ..write('orden: $orden, ')
          ..write('texto: $texto')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(recetaId, orden, texto);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaPaso &&
          other.recetaId == this.recetaId &&
          other.orden == this.orden &&
          other.texto == this.texto);
}

class PasosCompanion extends UpdateCompanion<FilaPaso> {
  final Value<int> recetaId;
  final Value<int> orden;
  final Value<String> texto;
  final Value<int> rowid;
  const PasosCompanion({
    this.recetaId = const Value.absent(),
    this.orden = const Value.absent(),
    this.texto = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PasosCompanion.insert({
    required int recetaId,
    required int orden,
    required String texto,
    this.rowid = const Value.absent(),
  }) : recetaId = Value(recetaId),
       orden = Value(orden),
       texto = Value(texto);
  static Insertable<FilaPaso> custom({
    Expression<int>? recetaId,
    Expression<int>? orden,
    Expression<String>? texto,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recetaId != null) 'receta_id': recetaId,
      if (orden != null) 'orden': orden,
      if (texto != null) 'texto': texto,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PasosCompanion copyWith({
    Value<int>? recetaId,
    Value<int>? orden,
    Value<String>? texto,
    Value<int>? rowid,
  }) {
    return PasosCompanion(
      recetaId: recetaId ?? this.recetaId,
      orden: orden ?? this.orden,
      texto: texto ?? this.texto,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (texto.present) {
      map['texto'] = Variable<String>(texto.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PasosCompanion(')
          ..write('recetaId: $recetaId, ')
          ..write('orden: $orden, ')
          ..write('texto: $texto, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GustosRecetaTable extends GustosReceta
    with TableInfo<$GustosRecetaTable, GustosRecetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GustosRecetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _comensalIdMeta = const VerificationMeta(
    'comensalId',
  );
  @override
  late final GeneratedColumn<int> comensalId = GeneratedColumn<int>(
    'comensal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comensales (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<GustoReceta, String> valor =
      GeneratedColumn<String>(
        'valor',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GustoReceta>($GustosRecetaTable.$convertervalor);
  @override
  List<GeneratedColumn> get $columns => [comensalId, recetaId, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gustos_receta';
  @override
  VerificationContext validateIntegrity(
    Insertable<GustosRecetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('comensal_id')) {
      context.handle(
        _comensalIdMeta,
        comensalId.isAcceptableOrUnknown(data['comensal_id']!, _comensalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comensalIdMeta);
    }
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {comensalId, recetaId};
  @override
  GustosRecetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GustosRecetaData(
      comensalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comensal_id'],
      )!,
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      valor: $GustosRecetaTable.$convertervalor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}valor'],
        )!,
      ),
    );
  }

  @override
  $GustosRecetaTable createAlias(String alias) {
    return $GustosRecetaTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GustoReceta, String, String> $convertervalor =
      const EnumNameConverter<GustoReceta>(GustoReceta.values);
}

class GustosRecetaData extends DataClass
    implements Insertable<GustosRecetaData> {
  final int comensalId;
  final int recetaId;
  final GustoReceta valor;
  const GustosRecetaData({
    required this.comensalId,
    required this.recetaId,
    required this.valor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['comensal_id'] = Variable<int>(comensalId);
    map['receta_id'] = Variable<int>(recetaId);
    {
      map['valor'] = Variable<String>(
        $GustosRecetaTable.$convertervalor.toSql(valor),
      );
    }
    return map;
  }

  GustosRecetaCompanion toCompanion(bool nullToAbsent) {
    return GustosRecetaCompanion(
      comensalId: Value(comensalId),
      recetaId: Value(recetaId),
      valor: Value(valor),
    );
  }

  factory GustosRecetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GustosRecetaData(
      comensalId: serializer.fromJson<int>(json['comensalId']),
      recetaId: serializer.fromJson<int>(json['recetaId']),
      valor: $GustosRecetaTable.$convertervalor.fromJson(
        serializer.fromJson<String>(json['valor']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'comensalId': serializer.toJson<int>(comensalId),
      'recetaId': serializer.toJson<int>(recetaId),
      'valor': serializer.toJson<String>(
        $GustosRecetaTable.$convertervalor.toJson(valor),
      ),
    };
  }

  GustosRecetaData copyWith({
    int? comensalId,
    int? recetaId,
    GustoReceta? valor,
  }) => GustosRecetaData(
    comensalId: comensalId ?? this.comensalId,
    recetaId: recetaId ?? this.recetaId,
    valor: valor ?? this.valor,
  );
  GustosRecetaData copyWithCompanion(GustosRecetaCompanion data) {
    return GustosRecetaData(
      comensalId: data.comensalId.present
          ? data.comensalId.value
          : this.comensalId,
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GustosRecetaData(')
          ..write('comensalId: $comensalId, ')
          ..write('recetaId: $recetaId, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(comensalId, recetaId, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GustosRecetaData &&
          other.comensalId == this.comensalId &&
          other.recetaId == this.recetaId &&
          other.valor == this.valor);
}

class GustosRecetaCompanion extends UpdateCompanion<GustosRecetaData> {
  final Value<int> comensalId;
  final Value<int> recetaId;
  final Value<GustoReceta> valor;
  final Value<int> rowid;
  const GustosRecetaCompanion({
    this.comensalId = const Value.absent(),
    this.recetaId = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GustosRecetaCompanion.insert({
    required int comensalId,
    required int recetaId,
    required GustoReceta valor,
    this.rowid = const Value.absent(),
  }) : comensalId = Value(comensalId),
       recetaId = Value(recetaId),
       valor = Value(valor);
  static Insertable<GustosRecetaData> custom({
    Expression<int>? comensalId,
    Expression<int>? recetaId,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (comensalId != null) 'comensal_id': comensalId,
      if (recetaId != null) 'receta_id': recetaId,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GustosRecetaCompanion copyWith({
    Value<int>? comensalId,
    Value<int>? recetaId,
    Value<GustoReceta>? valor,
    Value<int>? rowid,
  }) {
    return GustosRecetaCompanion(
      comensalId: comensalId ?? this.comensalId,
      recetaId: recetaId ?? this.recetaId,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (comensalId.present) {
      map['comensal_id'] = Variable<int>(comensalId.value);
    }
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(
        $GustosRecetaTable.$convertervalor.toSql(valor.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GustosRecetaCompanion(')
          ..write('comensalId: $comensalId, ')
          ..write('recetaId: $recetaId, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GustosIngredienteTable extends GustosIngrediente
    with TableInfo<$GustosIngredienteTable, GustosIngredienteData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GustosIngredienteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _comensalIdMeta = const VerificationMeta(
    'comensalId',
  );
  @override
  late final GeneratedColumn<int> comensalId = GeneratedColumn<int>(
    'comensal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comensales (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _baseIdMeta = const VerificationMeta('baseId');
  @override
  late final GeneratedColumn<int> baseId = GeneratedColumn<int>(
    'base_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredientes_base (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<GustoIngrediente, String> valor =
      GeneratedColumn<String>(
        'valor',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GustoIngrediente>(
        $GustosIngredienteTable.$convertervalor,
      );
  @override
  List<GeneratedColumn> get $columns => [comensalId, baseId, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gustos_ingrediente';
  @override
  VerificationContext validateIntegrity(
    Insertable<GustosIngredienteData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('comensal_id')) {
      context.handle(
        _comensalIdMeta,
        comensalId.isAcceptableOrUnknown(data['comensal_id']!, _comensalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comensalIdMeta);
    }
    if (data.containsKey('base_id')) {
      context.handle(
        _baseIdMeta,
        baseId.isAcceptableOrUnknown(data['base_id']!, _baseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_baseIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {comensalId, baseId};
  @override
  GustosIngredienteData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GustosIngredienteData(
      comensalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comensal_id'],
      )!,
      baseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_id'],
      )!,
      valor: $GustosIngredienteTable.$convertervalor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}valor'],
        )!,
      ),
    );
  }

  @override
  $GustosIngredienteTable createAlias(String alias) {
    return $GustosIngredienteTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GustoIngrediente, String, String> $convertervalor =
      const EnumNameConverter<GustoIngrediente>(GustoIngrediente.values);
}

class GustosIngredienteData extends DataClass
    implements Insertable<GustosIngredienteData> {
  final int comensalId;
  final int baseId;
  final GustoIngrediente valor;
  const GustosIngredienteData({
    required this.comensalId,
    required this.baseId,
    required this.valor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['comensal_id'] = Variable<int>(comensalId);
    map['base_id'] = Variable<int>(baseId);
    {
      map['valor'] = Variable<String>(
        $GustosIngredienteTable.$convertervalor.toSql(valor),
      );
    }
    return map;
  }

  GustosIngredienteCompanion toCompanion(bool nullToAbsent) {
    return GustosIngredienteCompanion(
      comensalId: Value(comensalId),
      baseId: Value(baseId),
      valor: Value(valor),
    );
  }

  factory GustosIngredienteData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GustosIngredienteData(
      comensalId: serializer.fromJson<int>(json['comensalId']),
      baseId: serializer.fromJson<int>(json['baseId']),
      valor: $GustosIngredienteTable.$convertervalor.fromJson(
        serializer.fromJson<String>(json['valor']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'comensalId': serializer.toJson<int>(comensalId),
      'baseId': serializer.toJson<int>(baseId),
      'valor': serializer.toJson<String>(
        $GustosIngredienteTable.$convertervalor.toJson(valor),
      ),
    };
  }

  GustosIngredienteData copyWith({
    int? comensalId,
    int? baseId,
    GustoIngrediente? valor,
  }) => GustosIngredienteData(
    comensalId: comensalId ?? this.comensalId,
    baseId: baseId ?? this.baseId,
    valor: valor ?? this.valor,
  );
  GustosIngredienteData copyWithCompanion(GustosIngredienteCompanion data) {
    return GustosIngredienteData(
      comensalId: data.comensalId.present
          ? data.comensalId.value
          : this.comensalId,
      baseId: data.baseId.present ? data.baseId.value : this.baseId,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GustosIngredienteData(')
          ..write('comensalId: $comensalId, ')
          ..write('baseId: $baseId, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(comensalId, baseId, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GustosIngredienteData &&
          other.comensalId == this.comensalId &&
          other.baseId == this.baseId &&
          other.valor == this.valor);
}

class GustosIngredienteCompanion
    extends UpdateCompanion<GustosIngredienteData> {
  final Value<int> comensalId;
  final Value<int> baseId;
  final Value<GustoIngrediente> valor;
  final Value<int> rowid;
  const GustosIngredienteCompanion({
    this.comensalId = const Value.absent(),
    this.baseId = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GustosIngredienteCompanion.insert({
    required int comensalId,
    required int baseId,
    required GustoIngrediente valor,
    this.rowid = const Value.absent(),
  }) : comensalId = Value(comensalId),
       baseId = Value(baseId),
       valor = Value(valor);
  static Insertable<GustosIngredienteData> custom({
    Expression<int>? comensalId,
    Expression<int>? baseId,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (comensalId != null) 'comensal_id': comensalId,
      if (baseId != null) 'base_id': baseId,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GustosIngredienteCompanion copyWith({
    Value<int>? comensalId,
    Value<int>? baseId,
    Value<GustoIngrediente>? valor,
    Value<int>? rowid,
  }) {
    return GustosIngredienteCompanion(
      comensalId: comensalId ?? this.comensalId,
      baseId: baseId ?? this.baseId,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (comensalId.present) {
      map['comensal_id'] = Variable<int>(comensalId.value);
    }
    if (baseId.present) {
      map['base_id'] = Variable<int>(baseId.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(
        $GustosIngredienteTable.$convertervalor.toSql(valor.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GustosIngredienteCompanion(')
          ..write('comensalId: $comensalId, ')
          ..write('baseId: $baseId, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RestosTable extends Restos with TableInfo<$RestosTable, FilaResto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RestosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _racionesMeta = const VerificationMeta(
    'raciones',
  );
  @override
  late final GeneratedColumn<double> raciones = GeneratedColumn<double>(
    'raciones',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LugarResto, String> lugar =
      GeneratedColumn<String>(
        'lugar',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LugarResto>($RestosTable.$converterlugar);
  static const VerificationMeta _guardadoElMeta = const VerificationMeta(
    'guardadoEl',
  );
  @override
  late final GeneratedColumn<String> guardadoEl = GeneratedColumn<String>(
    'guardado_el',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caducaElMeta = const VerificationMeta(
    'caducaEl',
  );
  @override
  late final GeneratedColumn<String> caducaEl = GeneratedColumn<String>(
    'caduca_el',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buscadoMeta = const VerificationMeta(
    'buscado',
  );
  @override
  late final GeneratedColumn<bool> buscado = GeneratedColumn<bool>(
    'buscado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("buscado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EstadoResto, String> estado =
      GeneratedColumn<String>(
        'estado',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EstadoResto>($RestosTable.$converterestado);
  static const VerificationMeta _cerradoElMeta = const VerificationMeta(
    'cerradoEl',
  );
  @override
  late final GeneratedColumn<String> cerradoEl = GeneratedColumn<String>(
    'cerrado_el',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Momento?, String> comidoEn =
      GeneratedColumn<String>(
        'comido_en',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Momento?>($RestosTable.$convertercomidoEnn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recetaId,
    raciones,
    lugar,
    guardadoEl,
    caducaEl,
    buscado,
    estado,
    cerradoEl,
    comidoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'restos';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaResto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    if (data.containsKey('raciones')) {
      context.handle(
        _racionesMeta,
        raciones.isAcceptableOrUnknown(data['raciones']!, _racionesMeta),
      );
    } else if (isInserting) {
      context.missing(_racionesMeta);
    }
    if (data.containsKey('guardado_el')) {
      context.handle(
        _guardadoElMeta,
        guardadoEl.isAcceptableOrUnknown(data['guardado_el']!, _guardadoElMeta),
      );
    } else if (isInserting) {
      context.missing(_guardadoElMeta);
    }
    if (data.containsKey('caduca_el')) {
      context.handle(
        _caducaElMeta,
        caducaEl.isAcceptableOrUnknown(data['caduca_el']!, _caducaElMeta),
      );
    } else if (isInserting) {
      context.missing(_caducaElMeta);
    }
    if (data.containsKey('buscado')) {
      context.handle(
        _buscadoMeta,
        buscado.isAcceptableOrUnknown(data['buscado']!, _buscadoMeta),
      );
    }
    if (data.containsKey('cerrado_el')) {
      context.handle(
        _cerradoElMeta,
        cerradoEl.isAcceptableOrUnknown(data['cerrado_el']!, _cerradoElMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaResto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaResto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      raciones: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}raciones'],
      )!,
      lugar: $RestosTable.$converterlugar.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}lugar'],
        )!,
      ),
      guardadoEl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guardado_el'],
      )!,
      caducaEl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caduca_el'],
      )!,
      buscado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}buscado'],
      )!,
      estado: $RestosTable.$converterestado.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}estado'],
        )!,
      ),
      cerradoEl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cerrado_el'],
      ),
      comidoEn: $RestosTable.$convertercomidoEnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}comido_en'],
        ),
      ),
    );
  }

  @override
  $RestosTable createAlias(String alias) {
    return $RestosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LugarResto, String, String> $converterlugar =
      const EnumNameConverter<LugarResto>(LugarResto.values);
  static JsonTypeConverter2<EstadoResto, String, String> $converterestado =
      const EnumNameConverter<EstadoResto>(EstadoResto.values);
  static JsonTypeConverter2<Momento, String, String> $convertercomidoEn =
      const EnumNameConverter<Momento>(Momento.values);
  static JsonTypeConverter2<Momento?, String?, String?> $convertercomidoEnn =
      JsonTypeConverter2.asNullable($convertercomidoEn);
}

class FilaResto extends DataClass implements Insertable<FilaResto> {
  final int id;
  final int recetaId;
  final double raciones;
  final LugarResto lugar;

  /// AAAA-MM-DD.
  final String guardadoEl;

  /// AAAA-MM-DD.
  final String caducaEl;
  final bool buscado;
  final EstadoResto estado;

  /// AAAA-MM-DD.
  final String? cerradoEl;

  /// Comida o cena en que se comió (esquema 8).
  final Momento? comidoEn;
  const FilaResto({
    required this.id,
    required this.recetaId,
    required this.raciones,
    required this.lugar,
    required this.guardadoEl,
    required this.caducaEl,
    required this.buscado,
    required this.estado,
    this.cerradoEl,
    this.comidoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['receta_id'] = Variable<int>(recetaId);
    map['raciones'] = Variable<double>(raciones);
    {
      map['lugar'] = Variable<String>(
        $RestosTable.$converterlugar.toSql(lugar),
      );
    }
    map['guardado_el'] = Variable<String>(guardadoEl);
    map['caduca_el'] = Variable<String>(caducaEl);
    map['buscado'] = Variable<bool>(buscado);
    {
      map['estado'] = Variable<String>(
        $RestosTable.$converterestado.toSql(estado),
      );
    }
    if (!nullToAbsent || cerradoEl != null) {
      map['cerrado_el'] = Variable<String>(cerradoEl);
    }
    if (!nullToAbsent || comidoEn != null) {
      map['comido_en'] = Variable<String>(
        $RestosTable.$convertercomidoEnn.toSql(comidoEn),
      );
    }
    return map;
  }

  RestosCompanion toCompanion(bool nullToAbsent) {
    return RestosCompanion(
      id: Value(id),
      recetaId: Value(recetaId),
      raciones: Value(raciones),
      lugar: Value(lugar),
      guardadoEl: Value(guardadoEl),
      caducaEl: Value(caducaEl),
      buscado: Value(buscado),
      estado: Value(estado),
      cerradoEl: cerradoEl == null && nullToAbsent
          ? const Value.absent()
          : Value(cerradoEl),
      comidoEn: comidoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(comidoEn),
    );
  }

  factory FilaResto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaResto(
      id: serializer.fromJson<int>(json['id']),
      recetaId: serializer.fromJson<int>(json['recetaId']),
      raciones: serializer.fromJson<double>(json['raciones']),
      lugar: $RestosTable.$converterlugar.fromJson(
        serializer.fromJson<String>(json['lugar']),
      ),
      guardadoEl: serializer.fromJson<String>(json['guardadoEl']),
      caducaEl: serializer.fromJson<String>(json['caducaEl']),
      buscado: serializer.fromJson<bool>(json['buscado']),
      estado: $RestosTable.$converterestado.fromJson(
        serializer.fromJson<String>(json['estado']),
      ),
      cerradoEl: serializer.fromJson<String?>(json['cerradoEl']),
      comidoEn: $RestosTable.$convertercomidoEnn.fromJson(
        serializer.fromJson<String?>(json['comidoEn']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recetaId': serializer.toJson<int>(recetaId),
      'raciones': serializer.toJson<double>(raciones),
      'lugar': serializer.toJson<String>(
        $RestosTable.$converterlugar.toJson(lugar),
      ),
      'guardadoEl': serializer.toJson<String>(guardadoEl),
      'caducaEl': serializer.toJson<String>(caducaEl),
      'buscado': serializer.toJson<bool>(buscado),
      'estado': serializer.toJson<String>(
        $RestosTable.$converterestado.toJson(estado),
      ),
      'cerradoEl': serializer.toJson<String?>(cerradoEl),
      'comidoEn': serializer.toJson<String?>(
        $RestosTable.$convertercomidoEnn.toJson(comidoEn),
      ),
    };
  }

  FilaResto copyWith({
    int? id,
    int? recetaId,
    double? raciones,
    LugarResto? lugar,
    String? guardadoEl,
    String? caducaEl,
    bool? buscado,
    EstadoResto? estado,
    Value<String?> cerradoEl = const Value.absent(),
    Value<Momento?> comidoEn = const Value.absent(),
  }) => FilaResto(
    id: id ?? this.id,
    recetaId: recetaId ?? this.recetaId,
    raciones: raciones ?? this.raciones,
    lugar: lugar ?? this.lugar,
    guardadoEl: guardadoEl ?? this.guardadoEl,
    caducaEl: caducaEl ?? this.caducaEl,
    buscado: buscado ?? this.buscado,
    estado: estado ?? this.estado,
    cerradoEl: cerradoEl.present ? cerradoEl.value : this.cerradoEl,
    comidoEn: comidoEn.present ? comidoEn.value : this.comidoEn,
  );
  FilaResto copyWithCompanion(RestosCompanion data) {
    return FilaResto(
      id: data.id.present ? data.id.value : this.id,
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      raciones: data.raciones.present ? data.raciones.value : this.raciones,
      lugar: data.lugar.present ? data.lugar.value : this.lugar,
      guardadoEl: data.guardadoEl.present
          ? data.guardadoEl.value
          : this.guardadoEl,
      caducaEl: data.caducaEl.present ? data.caducaEl.value : this.caducaEl,
      buscado: data.buscado.present ? data.buscado.value : this.buscado,
      estado: data.estado.present ? data.estado.value : this.estado,
      cerradoEl: data.cerradoEl.present ? data.cerradoEl.value : this.cerradoEl,
      comidoEn: data.comidoEn.present ? data.comidoEn.value : this.comidoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaResto(')
          ..write('id: $id, ')
          ..write('recetaId: $recetaId, ')
          ..write('raciones: $raciones, ')
          ..write('lugar: $lugar, ')
          ..write('guardadoEl: $guardadoEl, ')
          ..write('caducaEl: $caducaEl, ')
          ..write('buscado: $buscado, ')
          ..write('estado: $estado, ')
          ..write('cerradoEl: $cerradoEl, ')
          ..write('comidoEn: $comidoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    recetaId,
    raciones,
    lugar,
    guardadoEl,
    caducaEl,
    buscado,
    estado,
    cerradoEl,
    comidoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaResto &&
          other.id == this.id &&
          other.recetaId == this.recetaId &&
          other.raciones == this.raciones &&
          other.lugar == this.lugar &&
          other.guardadoEl == this.guardadoEl &&
          other.caducaEl == this.caducaEl &&
          other.buscado == this.buscado &&
          other.estado == this.estado &&
          other.cerradoEl == this.cerradoEl &&
          other.comidoEn == this.comidoEn);
}

class RestosCompanion extends UpdateCompanion<FilaResto> {
  final Value<int> id;
  final Value<int> recetaId;
  final Value<double> raciones;
  final Value<LugarResto> lugar;
  final Value<String> guardadoEl;
  final Value<String> caducaEl;
  final Value<bool> buscado;
  final Value<EstadoResto> estado;
  final Value<String?> cerradoEl;
  final Value<Momento?> comidoEn;
  const RestosCompanion({
    this.id = const Value.absent(),
    this.recetaId = const Value.absent(),
    this.raciones = const Value.absent(),
    this.lugar = const Value.absent(),
    this.guardadoEl = const Value.absent(),
    this.caducaEl = const Value.absent(),
    this.buscado = const Value.absent(),
    this.estado = const Value.absent(),
    this.cerradoEl = const Value.absent(),
    this.comidoEn = const Value.absent(),
  });
  RestosCompanion.insert({
    this.id = const Value.absent(),
    required int recetaId,
    required double raciones,
    required LugarResto lugar,
    required String guardadoEl,
    required String caducaEl,
    this.buscado = const Value.absent(),
    required EstadoResto estado,
    this.cerradoEl = const Value.absent(),
    this.comidoEn = const Value.absent(),
  }) : recetaId = Value(recetaId),
       raciones = Value(raciones),
       lugar = Value(lugar),
       guardadoEl = Value(guardadoEl),
       caducaEl = Value(caducaEl),
       estado = Value(estado);
  static Insertable<FilaResto> custom({
    Expression<int>? id,
    Expression<int>? recetaId,
    Expression<double>? raciones,
    Expression<String>? lugar,
    Expression<String>? guardadoEl,
    Expression<String>? caducaEl,
    Expression<bool>? buscado,
    Expression<String>? estado,
    Expression<String>? cerradoEl,
    Expression<String>? comidoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recetaId != null) 'receta_id': recetaId,
      if (raciones != null) 'raciones': raciones,
      if (lugar != null) 'lugar': lugar,
      if (guardadoEl != null) 'guardado_el': guardadoEl,
      if (caducaEl != null) 'caduca_el': caducaEl,
      if (buscado != null) 'buscado': buscado,
      if (estado != null) 'estado': estado,
      if (cerradoEl != null) 'cerrado_el': cerradoEl,
      if (comidoEn != null) 'comido_en': comidoEn,
    });
  }

  RestosCompanion copyWith({
    Value<int>? id,
    Value<int>? recetaId,
    Value<double>? raciones,
    Value<LugarResto>? lugar,
    Value<String>? guardadoEl,
    Value<String>? caducaEl,
    Value<bool>? buscado,
    Value<EstadoResto>? estado,
    Value<String?>? cerradoEl,
    Value<Momento?>? comidoEn,
  }) {
    return RestosCompanion(
      id: id ?? this.id,
      recetaId: recetaId ?? this.recetaId,
      raciones: raciones ?? this.raciones,
      lugar: lugar ?? this.lugar,
      guardadoEl: guardadoEl ?? this.guardadoEl,
      caducaEl: caducaEl ?? this.caducaEl,
      buscado: buscado ?? this.buscado,
      estado: estado ?? this.estado,
      cerradoEl: cerradoEl ?? this.cerradoEl,
      comidoEn: comidoEn ?? this.comidoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (raciones.present) {
      map['raciones'] = Variable<double>(raciones.value);
    }
    if (lugar.present) {
      map['lugar'] = Variable<String>(
        $RestosTable.$converterlugar.toSql(lugar.value),
      );
    }
    if (guardadoEl.present) {
      map['guardado_el'] = Variable<String>(guardadoEl.value);
    }
    if (caducaEl.present) {
      map['caduca_el'] = Variable<String>(caducaEl.value);
    }
    if (buscado.present) {
      map['buscado'] = Variable<bool>(buscado.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(
        $RestosTable.$converterestado.toSql(estado.value),
      );
    }
    if (cerradoEl.present) {
      map['cerrado_el'] = Variable<String>(cerradoEl.value);
    }
    if (comidoEn.present) {
      map['comido_en'] = Variable<String>(
        $RestosTable.$convertercomidoEnn.toSql(comidoEn.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RestosCompanion(')
          ..write('id: $id, ')
          ..write('recetaId: $recetaId, ')
          ..write('raciones: $raciones, ')
          ..write('lugar: $lugar, ')
          ..write('guardadoEl: $guardadoEl, ')
          ..write('caducaEl: $caducaEl, ')
          ..write('buscado: $buscado, ')
          ..write('estado: $estado, ')
          ..write('cerradoEl: $cerradoEl, ')
          ..write('comidoEn: $comidoEn')
          ..write(')'))
        .toString();
  }
}

class $SobrasTable extends Sobras with TableInfo<$SobrasTable, FilaSobra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SobrasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _diaMeta = const VerificationMeta('dia');
  @override
  late final GeneratedColumn<String> dia = GeneratedColumn<String>(
    'dia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CantidadResto, String> cantidad =
      GeneratedColumn<String>(
        'cantidad',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CantidadResto>($SobrasTable.$convertercantidad);
  static const VerificationMeta _buscadoMeta = const VerificationMeta(
    'buscado',
  );
  @override
  late final GeneratedColumn<bool> buscado = GeneratedColumn<bool>(
    'buscado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("buscado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, recetaId, dia, cantidad, buscado];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sobras';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaSobra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    if (data.containsKey('dia')) {
      context.handle(
        _diaMeta,
        dia.isAcceptableOrUnknown(data['dia']!, _diaMeta),
      );
    } else if (isInserting) {
      context.missing(_diaMeta);
    }
    if (data.containsKey('buscado')) {
      context.handle(
        _buscadoMeta,
        buscado.isAcceptableOrUnknown(data['buscado']!, _buscadoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaSobra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaSobra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      dia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dia'],
      )!,
      cantidad: $SobrasTable.$convertercantidad.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cantidad'],
        )!,
      ),
      buscado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}buscado'],
      )!,
    );
  }

  @override
  $SobrasTable createAlias(String alias) {
    return $SobrasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CantidadResto, String, String> $convertercantidad =
      const EnumNameConverter<CantidadResto>(CantidadResto.values);
}

class FilaSobra extends DataClass implements Insertable<FilaSobra> {
  final int id;
  final int recetaId;

  /// AAAA-MM-DD.
  final String dia;
  final CantidadResto cantidad;
  final bool buscado;
  const FilaSobra({
    required this.id,
    required this.recetaId,
    required this.dia,
    required this.cantidad,
    required this.buscado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['receta_id'] = Variable<int>(recetaId);
    map['dia'] = Variable<String>(dia);
    {
      map['cantidad'] = Variable<String>(
        $SobrasTable.$convertercantidad.toSql(cantidad),
      );
    }
    map['buscado'] = Variable<bool>(buscado);
    return map;
  }

  SobrasCompanion toCompanion(bool nullToAbsent) {
    return SobrasCompanion(
      id: Value(id),
      recetaId: Value(recetaId),
      dia: Value(dia),
      cantidad: Value(cantidad),
      buscado: Value(buscado),
    );
  }

  factory FilaSobra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaSobra(
      id: serializer.fromJson<int>(json['id']),
      recetaId: serializer.fromJson<int>(json['recetaId']),
      dia: serializer.fromJson<String>(json['dia']),
      cantidad: $SobrasTable.$convertercantidad.fromJson(
        serializer.fromJson<String>(json['cantidad']),
      ),
      buscado: serializer.fromJson<bool>(json['buscado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recetaId': serializer.toJson<int>(recetaId),
      'dia': serializer.toJson<String>(dia),
      'cantidad': serializer.toJson<String>(
        $SobrasTable.$convertercantidad.toJson(cantidad),
      ),
      'buscado': serializer.toJson<bool>(buscado),
    };
  }

  FilaSobra copyWith({
    int? id,
    int? recetaId,
    String? dia,
    CantidadResto? cantidad,
    bool? buscado,
  }) => FilaSobra(
    id: id ?? this.id,
    recetaId: recetaId ?? this.recetaId,
    dia: dia ?? this.dia,
    cantidad: cantidad ?? this.cantidad,
    buscado: buscado ?? this.buscado,
  );
  FilaSobra copyWithCompanion(SobrasCompanion data) {
    return FilaSobra(
      id: data.id.present ? data.id.value : this.id,
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      dia: data.dia.present ? data.dia.value : this.dia,
      cantidad: data.cantidad.present ? data.cantidad.value : this.cantidad,
      buscado: data.buscado.present ? data.buscado.value : this.buscado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaSobra(')
          ..write('id: $id, ')
          ..write('recetaId: $recetaId, ')
          ..write('dia: $dia, ')
          ..write('cantidad: $cantidad, ')
          ..write('buscado: $buscado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, recetaId, dia, cantidad, buscado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaSobra &&
          other.id == this.id &&
          other.recetaId == this.recetaId &&
          other.dia == this.dia &&
          other.cantidad == this.cantidad &&
          other.buscado == this.buscado);
}

class SobrasCompanion extends UpdateCompanion<FilaSobra> {
  final Value<int> id;
  final Value<int> recetaId;
  final Value<String> dia;
  final Value<CantidadResto> cantidad;
  final Value<bool> buscado;
  const SobrasCompanion({
    this.id = const Value.absent(),
    this.recetaId = const Value.absent(),
    this.dia = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.buscado = const Value.absent(),
  });
  SobrasCompanion.insert({
    this.id = const Value.absent(),
    required int recetaId,
    required String dia,
    required CantidadResto cantidad,
    this.buscado = const Value.absent(),
  }) : recetaId = Value(recetaId),
       dia = Value(dia),
       cantidad = Value(cantidad);
  static Insertable<FilaSobra> custom({
    Expression<int>? id,
    Expression<int>? recetaId,
    Expression<String>? dia,
    Expression<String>? cantidad,
    Expression<bool>? buscado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recetaId != null) 'receta_id': recetaId,
      if (dia != null) 'dia': dia,
      if (cantidad != null) 'cantidad': cantidad,
      if (buscado != null) 'buscado': buscado,
    });
  }

  SobrasCompanion copyWith({
    Value<int>? id,
    Value<int>? recetaId,
    Value<String>? dia,
    Value<CantidadResto>? cantidad,
    Value<bool>? buscado,
  }) {
    return SobrasCompanion(
      id: id ?? this.id,
      recetaId: recetaId ?? this.recetaId,
      dia: dia ?? this.dia,
      cantidad: cantidad ?? this.cantidad,
      buscado: buscado ?? this.buscado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (dia.present) {
      map['dia'] = Variable<String>(dia.value);
    }
    if (cantidad.present) {
      map['cantidad'] = Variable<String>(
        $SobrasTable.$convertercantidad.toSql(cantidad.value),
      );
    }
    if (buscado.present) {
      map['buscado'] = Variable<bool>(buscado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SobrasCompanion(')
          ..write('id: $id, ')
          ..write('recetaId: $recetaId, ')
          ..write('dia: $dia, ')
          ..write('cantidad: $cantidad, ')
          ..write('buscado: $buscado')
          ..write(')'))
        .toString();
  }
}

class $GastosTable extends Gastos with TableInfo<$GastosTable, FilaGasto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GastosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _diaMeta = const VerificationMeta('dia');
  @override
  late final GeneratedColumn<String> dia = GeneratedColumn<String>(
    'dia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textoMeta = const VerificationMeta('texto');
  @override
  late final GeneratedColumn<String> texto = GeneratedColumn<String>(
    'texto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CategoriaGasto, String>
  categoria = GeneratedColumn<String>(
    'categoria',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<CategoriaGasto>($GastosTable.$convertercategoria);
  static const VerificationMeta _importeMeta = const VerificationMeta(
    'importe',
  );
  @override
  late final GeneratedColumn<double> importe = GeneratedColumn<double>(
    'importe',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoGasto, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoGasto>($GastosTable.$convertertipo);
  static const VerificationMeta _baseIdMeta = const VerificationMeta('baseId');
  @override
  late final GeneratedColumn<int> baseId = GeneratedColumn<int>(
    'base_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredientes_base (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dia,
    texto,
    categoria,
    importe,
    tipo,
    baseId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gastos';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaGasto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dia')) {
      context.handle(
        _diaMeta,
        dia.isAcceptableOrUnknown(data['dia']!, _diaMeta),
      );
    } else if (isInserting) {
      context.missing(_diaMeta);
    }
    if (data.containsKey('texto')) {
      context.handle(
        _textoMeta,
        texto.isAcceptableOrUnknown(data['texto']!, _textoMeta),
      );
    } else if (isInserting) {
      context.missing(_textoMeta);
    }
    if (data.containsKey('importe')) {
      context.handle(
        _importeMeta,
        importe.isAcceptableOrUnknown(data['importe']!, _importeMeta),
      );
    } else if (isInserting) {
      context.missing(_importeMeta);
    }
    if (data.containsKey('base_id')) {
      context.handle(
        _baseIdMeta,
        baseId.isAcceptableOrUnknown(data['base_id']!, _baseIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaGasto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaGasto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dia'],
      )!,
      texto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texto'],
      )!,
      categoria: $GastosTable.$convertercategoria.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}categoria'],
        )!,
      ),
      importe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}importe'],
      )!,
      tipo: $GastosTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      baseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_id'],
      ),
    );
  }

  @override
  $GastosTable createAlias(String alias) {
    return $GastosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CategoriaGasto, String, String>
  $convertercategoria = const EnumNameConverter<CategoriaGasto>(
    CategoriaGasto.values,
  );
  static JsonTypeConverter2<TipoGasto, String, String> $convertertipo =
      const EnumNameConverter<TipoGasto>(TipoGasto.values);
}

class FilaGasto extends DataClass implements Insertable<FilaGasto> {
  final int id;

  /// AAAA-MM-DD.
  final String dia;
  final String texto;
  final CategoriaGasto categoria;
  final double importe;
  final TipoGasto tipo;
  final int? baseId;
  const FilaGasto({
    required this.id,
    required this.dia,
    required this.texto,
    required this.categoria,
    required this.importe,
    required this.tipo,
    this.baseId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dia'] = Variable<String>(dia);
    map['texto'] = Variable<String>(texto);
    {
      map['categoria'] = Variable<String>(
        $GastosTable.$convertercategoria.toSql(categoria),
      );
    }
    map['importe'] = Variable<double>(importe);
    {
      map['tipo'] = Variable<String>($GastosTable.$convertertipo.toSql(tipo));
    }
    if (!nullToAbsent || baseId != null) {
      map['base_id'] = Variable<int>(baseId);
    }
    return map;
  }

  GastosCompanion toCompanion(bool nullToAbsent) {
    return GastosCompanion(
      id: Value(id),
      dia: Value(dia),
      texto: Value(texto),
      categoria: Value(categoria),
      importe: Value(importe),
      tipo: Value(tipo),
      baseId: baseId == null && nullToAbsent
          ? const Value.absent()
          : Value(baseId),
    );
  }

  factory FilaGasto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaGasto(
      id: serializer.fromJson<int>(json['id']),
      dia: serializer.fromJson<String>(json['dia']),
      texto: serializer.fromJson<String>(json['texto']),
      categoria: $GastosTable.$convertercategoria.fromJson(
        serializer.fromJson<String>(json['categoria']),
      ),
      importe: serializer.fromJson<double>(json['importe']),
      tipo: $GastosTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      baseId: serializer.fromJson<int?>(json['baseId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dia': serializer.toJson<String>(dia),
      'texto': serializer.toJson<String>(texto),
      'categoria': serializer.toJson<String>(
        $GastosTable.$convertercategoria.toJson(categoria),
      ),
      'importe': serializer.toJson<double>(importe),
      'tipo': serializer.toJson<String>(
        $GastosTable.$convertertipo.toJson(tipo),
      ),
      'baseId': serializer.toJson<int?>(baseId),
    };
  }

  FilaGasto copyWith({
    int? id,
    String? dia,
    String? texto,
    CategoriaGasto? categoria,
    double? importe,
    TipoGasto? tipo,
    Value<int?> baseId = const Value.absent(),
  }) => FilaGasto(
    id: id ?? this.id,
    dia: dia ?? this.dia,
    texto: texto ?? this.texto,
    categoria: categoria ?? this.categoria,
    importe: importe ?? this.importe,
    tipo: tipo ?? this.tipo,
    baseId: baseId.present ? baseId.value : this.baseId,
  );
  FilaGasto copyWithCompanion(GastosCompanion data) {
    return FilaGasto(
      id: data.id.present ? data.id.value : this.id,
      dia: data.dia.present ? data.dia.value : this.dia,
      texto: data.texto.present ? data.texto.value : this.texto,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      importe: data.importe.present ? data.importe.value : this.importe,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      baseId: data.baseId.present ? data.baseId.value : this.baseId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaGasto(')
          ..write('id: $id, ')
          ..write('dia: $dia, ')
          ..write('texto: $texto, ')
          ..write('categoria: $categoria, ')
          ..write('importe: $importe, ')
          ..write('tipo: $tipo, ')
          ..write('baseId: $baseId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, dia, texto, categoria, importe, tipo, baseId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaGasto &&
          other.id == this.id &&
          other.dia == this.dia &&
          other.texto == this.texto &&
          other.categoria == this.categoria &&
          other.importe == this.importe &&
          other.tipo == this.tipo &&
          other.baseId == this.baseId);
}

class GastosCompanion extends UpdateCompanion<FilaGasto> {
  final Value<int> id;
  final Value<String> dia;
  final Value<String> texto;
  final Value<CategoriaGasto> categoria;
  final Value<double> importe;
  final Value<TipoGasto> tipo;
  final Value<int?> baseId;
  const GastosCompanion({
    this.id = const Value.absent(),
    this.dia = const Value.absent(),
    this.texto = const Value.absent(),
    this.categoria = const Value.absent(),
    this.importe = const Value.absent(),
    this.tipo = const Value.absent(),
    this.baseId = const Value.absent(),
  });
  GastosCompanion.insert({
    this.id = const Value.absent(),
    required String dia,
    required String texto,
    required CategoriaGasto categoria,
    required double importe,
    required TipoGasto tipo,
    this.baseId = const Value.absent(),
  }) : dia = Value(dia),
       texto = Value(texto),
       categoria = Value(categoria),
       importe = Value(importe),
       tipo = Value(tipo);
  static Insertable<FilaGasto> custom({
    Expression<int>? id,
    Expression<String>? dia,
    Expression<String>? texto,
    Expression<String>? categoria,
    Expression<double>? importe,
    Expression<String>? tipo,
    Expression<int>? baseId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dia != null) 'dia': dia,
      if (texto != null) 'texto': texto,
      if (categoria != null) 'categoria': categoria,
      if (importe != null) 'importe': importe,
      if (tipo != null) 'tipo': tipo,
      if (baseId != null) 'base_id': baseId,
    });
  }

  GastosCompanion copyWith({
    Value<int>? id,
    Value<String>? dia,
    Value<String>? texto,
    Value<CategoriaGasto>? categoria,
    Value<double>? importe,
    Value<TipoGasto>? tipo,
    Value<int?>? baseId,
  }) {
    return GastosCompanion(
      id: id ?? this.id,
      dia: dia ?? this.dia,
      texto: texto ?? this.texto,
      categoria: categoria ?? this.categoria,
      importe: importe ?? this.importe,
      tipo: tipo ?? this.tipo,
      baseId: baseId ?? this.baseId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dia.present) {
      map['dia'] = Variable<String>(dia.value);
    }
    if (texto.present) {
      map['texto'] = Variable<String>(texto.value);
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(
        $GastosTable.$convertercategoria.toSql(categoria.value),
      );
    }
    if (importe.present) {
      map['importe'] = Variable<double>(importe.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $GastosTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (baseId.present) {
      map['base_id'] = Variable<int>(baseId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GastosCompanion(')
          ..write('id: $id, ')
          ..write('dia: $dia, ')
          ..write('texto: $texto, ')
          ..write('categoria: $categoria, ')
          ..write('importe: $importe, ')
          ..write('tipo: $tipo, ')
          ..write('baseId: $baseId')
          ..write(')'))
        .toString();
  }
}

class $TicketAprendidoTable extends TicketAprendido
    with TableInfo<$TicketAprendidoTable, FilaTicketAprendido> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TicketAprendidoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DestinoLinea, String> destino =
      GeneratedColumn<String>(
        'destino',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DestinoLinea>($TicketAprendidoTable.$converterdestino);
  @override
  late final GeneratedColumnWithTypeConverter<CategoriaGasto, String>
  categoria = GeneratedColumn<String>(
    'categoria',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<CategoriaGasto>($TicketAprendidoTable.$convertercategoria);
  @override
  List<GeneratedColumn> get $columns => [clave, destino, categoria];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ticket_aprendido';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaTicketAprendido> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  FilaTicketAprendido map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaTicketAprendido(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      destino: $TicketAprendidoTable.$converterdestino.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}destino'],
        )!,
      ),
      categoria: $TicketAprendidoTable.$convertercategoria.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}categoria'],
        )!,
      ),
    );
  }

  @override
  $TicketAprendidoTable createAlias(String alias) {
    return $TicketAprendidoTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DestinoLinea, String, String> $converterdestino =
      const EnumNameConverter<DestinoLinea>(DestinoLinea.values);
  static JsonTypeConverter2<CategoriaGasto, String, String>
  $convertercategoria = const EnumNameConverter<CategoriaGasto>(
    CategoriaGasto.values,
  );
}

class FilaTicketAprendido extends DataClass
    implements Insertable<FilaTicketAprendido> {
  final String clave;
  final DestinoLinea destino;
  final CategoriaGasto categoria;
  const FilaTicketAprendido({
    required this.clave,
    required this.destino,
    required this.categoria,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    {
      map['destino'] = Variable<String>(
        $TicketAprendidoTable.$converterdestino.toSql(destino),
      );
    }
    {
      map['categoria'] = Variable<String>(
        $TicketAprendidoTable.$convertercategoria.toSql(categoria),
      );
    }
    return map;
  }

  TicketAprendidoCompanion toCompanion(bool nullToAbsent) {
    return TicketAprendidoCompanion(
      clave: Value(clave),
      destino: Value(destino),
      categoria: Value(categoria),
    );
  }

  factory FilaTicketAprendido.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaTicketAprendido(
      clave: serializer.fromJson<String>(json['clave']),
      destino: $TicketAprendidoTable.$converterdestino.fromJson(
        serializer.fromJson<String>(json['destino']),
      ),
      categoria: $TicketAprendidoTable.$convertercategoria.fromJson(
        serializer.fromJson<String>(json['categoria']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'destino': serializer.toJson<String>(
        $TicketAprendidoTable.$converterdestino.toJson(destino),
      ),
      'categoria': serializer.toJson<String>(
        $TicketAprendidoTable.$convertercategoria.toJson(categoria),
      ),
    };
  }

  FilaTicketAprendido copyWith({
    String? clave,
    DestinoLinea? destino,
    CategoriaGasto? categoria,
  }) => FilaTicketAprendido(
    clave: clave ?? this.clave,
    destino: destino ?? this.destino,
    categoria: categoria ?? this.categoria,
  );
  FilaTicketAprendido copyWithCompanion(TicketAprendidoCompanion data) {
    return FilaTicketAprendido(
      clave: data.clave.present ? data.clave.value : this.clave,
      destino: data.destino.present ? data.destino.value : this.destino,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaTicketAprendido(')
          ..write('clave: $clave, ')
          ..write('destino: $destino, ')
          ..write('categoria: $categoria')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, destino, categoria);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaTicketAprendido &&
          other.clave == this.clave &&
          other.destino == this.destino &&
          other.categoria == this.categoria);
}

class TicketAprendidoCompanion extends UpdateCompanion<FilaTicketAprendido> {
  final Value<String> clave;
  final Value<DestinoLinea> destino;
  final Value<CategoriaGasto> categoria;
  final Value<int> rowid;
  const TicketAprendidoCompanion({
    this.clave = const Value.absent(),
    this.destino = const Value.absent(),
    this.categoria = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TicketAprendidoCompanion.insert({
    required String clave,
    required DestinoLinea destino,
    required CategoriaGasto categoria,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       destino = Value(destino),
       categoria = Value(categoria);
  static Insertable<FilaTicketAprendido> custom({
    Expression<String>? clave,
    Expression<String>? destino,
    Expression<String>? categoria,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (destino != null) 'destino': destino,
      if (categoria != null) 'categoria': categoria,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TicketAprendidoCompanion copyWith({
    Value<String>? clave,
    Value<DestinoLinea>? destino,
    Value<CategoriaGasto>? categoria,
    Value<int>? rowid,
  }) {
    return TicketAprendidoCompanion(
      clave: clave ?? this.clave,
      destino: destino ?? this.destino,
      categoria: categoria ?? this.categoria,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (destino.present) {
      map['destino'] = Variable<String>(
        $TicketAprendidoTable.$converterdestino.toSql(destino.value),
      );
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(
        $TicketAprendidoTable.$convertercategoria.toSql(categoria.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TicketAprendidoCompanion(')
          ..write('clave: $clave, ')
          ..write('destino: $destino, ')
          ..write('categoria: $categoria, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListaCompraTable extends ListaCompra
    with TableInfo<$ListaCompraTable, FilaListaCompra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListaCompraTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _textoMeta = const VerificationMeta('texto');
  @override
  late final GeneratedColumn<String> texto = GeneratedColumn<String>(
    'texto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CategoriaGasto, String> seccion =
      GeneratedColumn<String>(
        'seccion',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CategoriaGasto>($ListaCompraTable.$converterseccion);
  @override
  late final GeneratedColumnWithTypeConverter<OrigenLista, String> origen =
      GeneratedColumn<String>(
        'origen',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OrigenLista>($ListaCompraTable.$converterorigen);
  static const VerificationMeta _compradoMeta = const VerificationMeta(
    'comprado',
  );
  @override
  late final GeneratedColumn<bool> comprado = GeneratedColumn<bool>(
    'comprado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("comprado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _baseIdMeta = const VerificationMeta('baseId');
  @override
  late final GeneratedColumn<int> baseId = GeneratedColumn<int>(
    'base_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredientes_base (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    texto,
    seccion,
    origen,
    comprado,
    baseId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lista_compra';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaListaCompra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('texto')) {
      context.handle(
        _textoMeta,
        texto.isAcceptableOrUnknown(data['texto']!, _textoMeta),
      );
    } else if (isInserting) {
      context.missing(_textoMeta);
    }
    if (data.containsKey('comprado')) {
      context.handle(
        _compradoMeta,
        comprado.isAcceptableOrUnknown(data['comprado']!, _compradoMeta),
      );
    }
    if (data.containsKey('base_id')) {
      context.handle(
        _baseIdMeta,
        baseId.isAcceptableOrUnknown(data['base_id']!, _baseIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaListaCompra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaListaCompra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      texto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texto'],
      )!,
      seccion: $ListaCompraTable.$converterseccion.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}seccion'],
        )!,
      ),
      origen: $ListaCompraTable.$converterorigen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origen'],
        )!,
      ),
      comprado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}comprado'],
      )!,
      baseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_id'],
      ),
    );
  }

  @override
  $ListaCompraTable createAlias(String alias) {
    return $ListaCompraTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CategoriaGasto, String, String> $converterseccion =
      const EnumNameConverter<CategoriaGasto>(CategoriaGasto.values);
  static JsonTypeConverter2<OrigenLista, String, String> $converterorigen =
      const EnumNameConverter<OrigenLista>(OrigenLista.values);
}

class FilaListaCompra extends DataClass implements Insertable<FilaListaCompra> {
  final int id;
  final String texto;
  final CategoriaGasto seccion;
  final OrigenLista origen;
  final bool comprado;
  final int? baseId;
  const FilaListaCompra({
    required this.id,
    required this.texto,
    required this.seccion,
    required this.origen,
    required this.comprado,
    this.baseId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['texto'] = Variable<String>(texto);
    {
      map['seccion'] = Variable<String>(
        $ListaCompraTable.$converterseccion.toSql(seccion),
      );
    }
    {
      map['origen'] = Variable<String>(
        $ListaCompraTable.$converterorigen.toSql(origen),
      );
    }
    map['comprado'] = Variable<bool>(comprado);
    if (!nullToAbsent || baseId != null) {
      map['base_id'] = Variable<int>(baseId);
    }
    return map;
  }

  ListaCompraCompanion toCompanion(bool nullToAbsent) {
    return ListaCompraCompanion(
      id: Value(id),
      texto: Value(texto),
      seccion: Value(seccion),
      origen: Value(origen),
      comprado: Value(comprado),
      baseId: baseId == null && nullToAbsent
          ? const Value.absent()
          : Value(baseId),
    );
  }

  factory FilaListaCompra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaListaCompra(
      id: serializer.fromJson<int>(json['id']),
      texto: serializer.fromJson<String>(json['texto']),
      seccion: $ListaCompraTable.$converterseccion.fromJson(
        serializer.fromJson<String>(json['seccion']),
      ),
      origen: $ListaCompraTable.$converterorigen.fromJson(
        serializer.fromJson<String>(json['origen']),
      ),
      comprado: serializer.fromJson<bool>(json['comprado']),
      baseId: serializer.fromJson<int?>(json['baseId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'texto': serializer.toJson<String>(texto),
      'seccion': serializer.toJson<String>(
        $ListaCompraTable.$converterseccion.toJson(seccion),
      ),
      'origen': serializer.toJson<String>(
        $ListaCompraTable.$converterorigen.toJson(origen),
      ),
      'comprado': serializer.toJson<bool>(comprado),
      'baseId': serializer.toJson<int?>(baseId),
    };
  }

  FilaListaCompra copyWith({
    int? id,
    String? texto,
    CategoriaGasto? seccion,
    OrigenLista? origen,
    bool? comprado,
    Value<int?> baseId = const Value.absent(),
  }) => FilaListaCompra(
    id: id ?? this.id,
    texto: texto ?? this.texto,
    seccion: seccion ?? this.seccion,
    origen: origen ?? this.origen,
    comprado: comprado ?? this.comprado,
    baseId: baseId.present ? baseId.value : this.baseId,
  );
  FilaListaCompra copyWithCompanion(ListaCompraCompanion data) {
    return FilaListaCompra(
      id: data.id.present ? data.id.value : this.id,
      texto: data.texto.present ? data.texto.value : this.texto,
      seccion: data.seccion.present ? data.seccion.value : this.seccion,
      origen: data.origen.present ? data.origen.value : this.origen,
      comprado: data.comprado.present ? data.comprado.value : this.comprado,
      baseId: data.baseId.present ? data.baseId.value : this.baseId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaListaCompra(')
          ..write('id: $id, ')
          ..write('texto: $texto, ')
          ..write('seccion: $seccion, ')
          ..write('origen: $origen, ')
          ..write('comprado: $comprado, ')
          ..write('baseId: $baseId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, texto, seccion, origen, comprado, baseId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaListaCompra &&
          other.id == this.id &&
          other.texto == this.texto &&
          other.seccion == this.seccion &&
          other.origen == this.origen &&
          other.comprado == this.comprado &&
          other.baseId == this.baseId);
}

class ListaCompraCompanion extends UpdateCompanion<FilaListaCompra> {
  final Value<int> id;
  final Value<String> texto;
  final Value<CategoriaGasto> seccion;
  final Value<OrigenLista> origen;
  final Value<bool> comprado;
  final Value<int?> baseId;
  const ListaCompraCompanion({
    this.id = const Value.absent(),
    this.texto = const Value.absent(),
    this.seccion = const Value.absent(),
    this.origen = const Value.absent(),
    this.comprado = const Value.absent(),
    this.baseId = const Value.absent(),
  });
  ListaCompraCompanion.insert({
    this.id = const Value.absent(),
    required String texto,
    required CategoriaGasto seccion,
    required OrigenLista origen,
    this.comprado = const Value.absent(),
    this.baseId = const Value.absent(),
  }) : texto = Value(texto),
       seccion = Value(seccion),
       origen = Value(origen);
  static Insertable<FilaListaCompra> custom({
    Expression<int>? id,
    Expression<String>? texto,
    Expression<String>? seccion,
    Expression<String>? origen,
    Expression<bool>? comprado,
    Expression<int>? baseId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (texto != null) 'texto': texto,
      if (seccion != null) 'seccion': seccion,
      if (origen != null) 'origen': origen,
      if (comprado != null) 'comprado': comprado,
      if (baseId != null) 'base_id': baseId,
    });
  }

  ListaCompraCompanion copyWith({
    Value<int>? id,
    Value<String>? texto,
    Value<CategoriaGasto>? seccion,
    Value<OrigenLista>? origen,
    Value<bool>? comprado,
    Value<int?>? baseId,
  }) {
    return ListaCompraCompanion(
      id: id ?? this.id,
      texto: texto ?? this.texto,
      seccion: seccion ?? this.seccion,
      origen: origen ?? this.origen,
      comprado: comprado ?? this.comprado,
      baseId: baseId ?? this.baseId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (texto.present) {
      map['texto'] = Variable<String>(texto.value);
    }
    if (seccion.present) {
      map['seccion'] = Variable<String>(
        $ListaCompraTable.$converterseccion.toSql(seccion.value),
      );
    }
    if (origen.present) {
      map['origen'] = Variable<String>(
        $ListaCompraTable.$converterorigen.toSql(origen.value),
      );
    }
    if (comprado.present) {
      map['comprado'] = Variable<bool>(comprado.value);
    }
    if (baseId.present) {
      map['base_id'] = Variable<int>(baseId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListaCompraCompanion(')
          ..write('id: $id, ')
          ..write('texto: $texto, ')
          ..write('seccion: $seccion, ')
          ..write('origen: $origen, ')
          ..write('comprado: $comprado, ')
          ..write('baseId: $baseId')
          ..write(')'))
        .toString();
  }
}

class $ComidasTable extends Comidas with TableInfo<$ComidasTable, FilaComida> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComidasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Momento, String> momento =
      GeneratedColumn<String>(
        'momento',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Momento>($ComidasTable.$convertermomento);
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _registradaEnMeta = const VerificationMeta(
    'registradaEn',
  );
  @override
  late final GeneratedColumn<String> registradaEn = GeneratedColumn<String>(
    'registrada_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fecha,
    momento,
    recetaId,
    registradaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comidas';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaComida> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    if (data.containsKey('registrada_en')) {
      context.handle(
        _registradaEnMeta,
        registradaEn.isAcceptableOrUnknown(
          data['registrada_en']!,
          _registradaEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registradaEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {fecha, momento, recetaId},
  ];
  @override
  FilaComida map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaComida(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
      momento: $ComidasTable.$convertermomento.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}momento'],
        )!,
      ),
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      registradaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registrada_en'],
      )!,
    );
  }

  @override
  $ComidasTable createAlias(String alias) {
    return $ComidasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Momento, String, String> $convertermomento =
      const EnumNameConverter<Momento>(Momento.values);
}

class FilaComida extends DataClass implements Insertable<FilaComida> {
  final int id;
  final String fecha;
  final Momento momento;
  final int recetaId;
  final String registradaEn;
  const FilaComida({
    required this.id,
    required this.fecha,
    required this.momento,
    required this.recetaId,
    required this.registradaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fecha'] = Variable<String>(fecha);
    {
      map['momento'] = Variable<String>(
        $ComidasTable.$convertermomento.toSql(momento),
      );
    }
    map['receta_id'] = Variable<int>(recetaId);
    map['registrada_en'] = Variable<String>(registradaEn);
    return map;
  }

  ComidasCompanion toCompanion(bool nullToAbsent) {
    return ComidasCompanion(
      id: Value(id),
      fecha: Value(fecha),
      momento: Value(momento),
      recetaId: Value(recetaId),
      registradaEn: Value(registradaEn),
    );
  }

  factory FilaComida.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaComida(
      id: serializer.fromJson<int>(json['id']),
      fecha: serializer.fromJson<String>(json['fecha']),
      momento: $ComidasTable.$convertermomento.fromJson(
        serializer.fromJson<String>(json['momento']),
      ),
      recetaId: serializer.fromJson<int>(json['recetaId']),
      registradaEn: serializer.fromJson<String>(json['registradaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fecha': serializer.toJson<String>(fecha),
      'momento': serializer.toJson<String>(
        $ComidasTable.$convertermomento.toJson(momento),
      ),
      'recetaId': serializer.toJson<int>(recetaId),
      'registradaEn': serializer.toJson<String>(registradaEn),
    };
  }

  FilaComida copyWith({
    int? id,
    String? fecha,
    Momento? momento,
    int? recetaId,
    String? registradaEn,
  }) => FilaComida(
    id: id ?? this.id,
    fecha: fecha ?? this.fecha,
    momento: momento ?? this.momento,
    recetaId: recetaId ?? this.recetaId,
    registradaEn: registradaEn ?? this.registradaEn,
  );
  FilaComida copyWithCompanion(ComidasCompanion data) {
    return FilaComida(
      id: data.id.present ? data.id.value : this.id,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      momento: data.momento.present ? data.momento.value : this.momento,
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      registradaEn: data.registradaEn.present
          ? data.registradaEn.value
          : this.registradaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaComida(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('momento: $momento, ')
          ..write('recetaId: $recetaId, ')
          ..write('registradaEn: $registradaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fecha, momento, recetaId, registradaEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaComida &&
          other.id == this.id &&
          other.fecha == this.fecha &&
          other.momento == this.momento &&
          other.recetaId == this.recetaId &&
          other.registradaEn == this.registradaEn);
}

class ComidasCompanion extends UpdateCompanion<FilaComida> {
  final Value<int> id;
  final Value<String> fecha;
  final Value<Momento> momento;
  final Value<int> recetaId;
  final Value<String> registradaEn;
  const ComidasCompanion({
    this.id = const Value.absent(),
    this.fecha = const Value.absent(),
    this.momento = const Value.absent(),
    this.recetaId = const Value.absent(),
    this.registradaEn = const Value.absent(),
  });
  ComidasCompanion.insert({
    this.id = const Value.absent(),
    required String fecha,
    required Momento momento,
    required int recetaId,
    required String registradaEn,
  }) : fecha = Value(fecha),
       momento = Value(momento),
       recetaId = Value(recetaId),
       registradaEn = Value(registradaEn);
  static Insertable<FilaComida> custom({
    Expression<int>? id,
    Expression<String>? fecha,
    Expression<String>? momento,
    Expression<int>? recetaId,
    Expression<String>? registradaEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fecha != null) 'fecha': fecha,
      if (momento != null) 'momento': momento,
      if (recetaId != null) 'receta_id': recetaId,
      if (registradaEn != null) 'registrada_en': registradaEn,
    });
  }

  ComidasCompanion copyWith({
    Value<int>? id,
    Value<String>? fecha,
    Value<Momento>? momento,
    Value<int>? recetaId,
    Value<String>? registradaEn,
  }) {
    return ComidasCompanion(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      momento: momento ?? this.momento,
      recetaId: recetaId ?? this.recetaId,
      registradaEn: registradaEn ?? this.registradaEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (momento.present) {
      map['momento'] = Variable<String>(
        $ComidasTable.$convertermomento.toSql(momento.value),
      );
    }
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (registradaEn.present) {
      map['registrada_en'] = Variable<String>(registradaEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComidasCompanion(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('momento: $momento, ')
          ..write('recetaId: $recetaId, ')
          ..write('registradaEn: $registradaEn')
          ..write(')'))
        .toString();
  }
}

class $ComidaComensalesTable extends ComidaComensales
    with TableInfo<$ComidaComensalesTable, ComidaComensale> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComidaComensalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _comidaIdMeta = const VerificationMeta(
    'comidaId',
  );
  @override
  late final GeneratedColumn<int> comidaId = GeneratedColumn<int>(
    'comida_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comidas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _comensalIdMeta = const VerificationMeta(
    'comensalId',
  );
  @override
  late final GeneratedColumn<int> comensalId = GeneratedColumn<int>(
    'comensal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comensales (id) ON DELETE RESTRICT',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [comidaId, comensalId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comida_comensales';
  @override
  VerificationContext validateIntegrity(
    Insertable<ComidaComensale> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('comida_id')) {
      context.handle(
        _comidaIdMeta,
        comidaId.isAcceptableOrUnknown(data['comida_id']!, _comidaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comidaIdMeta);
    }
    if (data.containsKey('comensal_id')) {
      context.handle(
        _comensalIdMeta,
        comensalId.isAcceptableOrUnknown(data['comensal_id']!, _comensalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comensalIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {comidaId, comensalId};
  @override
  ComidaComensale map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ComidaComensale(
      comidaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comida_id'],
      )!,
      comensalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comensal_id'],
      )!,
    );
  }

  @override
  $ComidaComensalesTable createAlias(String alias) {
    return $ComidaComensalesTable(attachedDatabase, alias);
  }
}

class ComidaComensale extends DataClass implements Insertable<ComidaComensale> {
  final int comidaId;
  final int comensalId;
  const ComidaComensale({required this.comidaId, required this.comensalId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['comida_id'] = Variable<int>(comidaId);
    map['comensal_id'] = Variable<int>(comensalId);
    return map;
  }

  ComidaComensalesCompanion toCompanion(bool nullToAbsent) {
    return ComidaComensalesCompanion(
      comidaId: Value(comidaId),
      comensalId: Value(comensalId),
    );
  }

  factory ComidaComensale.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ComidaComensale(
      comidaId: serializer.fromJson<int>(json['comidaId']),
      comensalId: serializer.fromJson<int>(json['comensalId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'comidaId': serializer.toJson<int>(comidaId),
      'comensalId': serializer.toJson<int>(comensalId),
    };
  }

  ComidaComensale copyWith({int? comidaId, int? comensalId}) => ComidaComensale(
    comidaId: comidaId ?? this.comidaId,
    comensalId: comensalId ?? this.comensalId,
  );
  ComidaComensale copyWithCompanion(ComidaComensalesCompanion data) {
    return ComidaComensale(
      comidaId: data.comidaId.present ? data.comidaId.value : this.comidaId,
      comensalId: data.comensalId.present
          ? data.comensalId.value
          : this.comensalId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ComidaComensale(')
          ..write('comidaId: $comidaId, ')
          ..write('comensalId: $comensalId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(comidaId, comensalId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ComidaComensale &&
          other.comidaId == this.comidaId &&
          other.comensalId == this.comensalId);
}

class ComidaComensalesCompanion extends UpdateCompanion<ComidaComensale> {
  final Value<int> comidaId;
  final Value<int> comensalId;
  final Value<int> rowid;
  const ComidaComensalesCompanion({
    this.comidaId = const Value.absent(),
    this.comensalId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ComidaComensalesCompanion.insert({
    required int comidaId,
    required int comensalId,
    this.rowid = const Value.absent(),
  }) : comidaId = Value(comidaId),
       comensalId = Value(comensalId);
  static Insertable<ComidaComensale> custom({
    Expression<int>? comidaId,
    Expression<int>? comensalId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (comidaId != null) 'comida_id': comidaId,
      if (comensalId != null) 'comensal_id': comensalId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ComidaComensalesCompanion copyWith({
    Value<int>? comidaId,
    Value<int>? comensalId,
    Value<int>? rowid,
  }) {
    return ComidaComensalesCompanion(
      comidaId: comidaId ?? this.comidaId,
      comensalId: comensalId ?? this.comensalId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (comidaId.present) {
      map['comida_id'] = Variable<int>(comidaId.value);
    }
    if (comensalId.present) {
      map['comensal_id'] = Variable<int>(comensalId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComidaComensalesCompanion(')
          ..write('comidaId: $comidaId, ')
          ..write('comensalId: $comensalId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AjustesTable extends Ajustes with TableInfo<$AjustesTable, Ajuste> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ajuste> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  Ajuste map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ajuste(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $AjustesTable createAlias(String alias) {
    return $AjustesTable(attachedDatabase, alias);
  }
}

class Ajuste extends DataClass implements Insertable<Ajuste> {
  final String clave;
  final String valor;
  const Ajuste({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  AjustesCompanion toCompanion(bool nullToAbsent) {
    return AjustesCompanion(clave: Value(clave), valor: Value(valor));
  }

  factory Ajuste.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ajuste(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  Ajuste copyWith({String? clave, String? valor}) =>
      Ajuste(clave: clave ?? this.clave, valor: valor ?? this.valor);
  Ajuste copyWithCompanion(AjustesCompanion data) {
    return Ajuste(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ajuste(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ajuste &&
          other.clave == this.clave &&
          other.valor == this.valor);
}

class AjustesCompanion extends UpdateCompanion<Ajuste> {
  final Value<String> clave;
  final Value<String> valor;
  final Value<int> rowid;
  const AjustesCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesCompanion.insert({
    required String clave,
    required String valor,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valor = Value(valor);
  static Insertable<Ajuste> custom({
    Expression<String>? clave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesCompanion copyWith({
    Value<String>? clave,
    Value<String>? valor,
    Value<int>? rowid,
  }) {
    return AjustesCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EtiquetasTable extends Etiquetas
    with TableInfo<$EtiquetasTable, FilaEtiqueta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EtiquetasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 24,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'etiquetas';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaEtiqueta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaEtiqueta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaEtiqueta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
    );
  }

  @override
  $EtiquetasTable createAlias(String alias) {
    return $EtiquetasTable(attachedDatabase, alias);
  }
}

class FilaEtiqueta extends DataClass implements Insertable<FilaEtiqueta> {
  final int id;
  final String nombre;
  const FilaEtiqueta({required this.id, required this.nombre});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    return map;
  }

  EtiquetasCompanion toCompanion(bool nullToAbsent) {
    return EtiquetasCompanion(id: Value(id), nombre: Value(nombre));
  }

  factory FilaEtiqueta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaEtiqueta(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
    };
  }

  FilaEtiqueta copyWith({int? id, String? nombre}) =>
      FilaEtiqueta(id: id ?? this.id, nombre: nombre ?? this.nombre);
  FilaEtiqueta copyWithCompanion(EtiquetasCompanion data) {
    return FilaEtiqueta(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaEtiqueta(')
          ..write('id: $id, ')
          ..write('nombre: $nombre')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaEtiqueta &&
          other.id == this.id &&
          other.nombre == this.nombre);
}

class EtiquetasCompanion extends UpdateCompanion<FilaEtiqueta> {
  final Value<int> id;
  final Value<String> nombre;
  const EtiquetasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
  });
  EtiquetasCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
  }) : nombre = Value(nombre);
  static Insertable<FilaEtiqueta> custom({
    Expression<int>? id,
    Expression<String>? nombre,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
    });
  }

  EtiquetasCompanion copyWith({Value<int>? id, Value<String>? nombre}) {
    return EtiquetasCompanion(id: id ?? this.id, nombre: nombre ?? this.nombre);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EtiquetasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre')
          ..write(')'))
        .toString();
  }
}

class $RecetaEtiquetasTable extends RecetaEtiquetas
    with TableInfo<$RecetaEtiquetasTable, RecetaEtiqueta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecetaEtiquetasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _etiquetaIdMeta = const VerificationMeta(
    'etiquetaId',
  );
  @override
  late final GeneratedColumn<int> etiquetaId = GeneratedColumn<int>(
    'etiqueta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES etiquetas (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [recetaId, etiquetaId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receta_etiquetas';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecetaEtiqueta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    if (data.containsKey('etiqueta_id')) {
      context.handle(
        _etiquetaIdMeta,
        etiquetaId.isAcceptableOrUnknown(data['etiqueta_id']!, _etiquetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_etiquetaIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recetaId, etiquetaId};
  @override
  RecetaEtiqueta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecetaEtiqueta(
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      etiquetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}etiqueta_id'],
      )!,
    );
  }

  @override
  $RecetaEtiquetasTable createAlias(String alias) {
    return $RecetaEtiquetasTable(attachedDatabase, alias);
  }
}

class RecetaEtiqueta extends DataClass implements Insertable<RecetaEtiqueta> {
  final int recetaId;
  final int etiquetaId;
  const RecetaEtiqueta({required this.recetaId, required this.etiquetaId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['receta_id'] = Variable<int>(recetaId);
    map['etiqueta_id'] = Variable<int>(etiquetaId);
    return map;
  }

  RecetaEtiquetasCompanion toCompanion(bool nullToAbsent) {
    return RecetaEtiquetasCompanion(
      recetaId: Value(recetaId),
      etiquetaId: Value(etiquetaId),
    );
  }

  factory RecetaEtiqueta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecetaEtiqueta(
      recetaId: serializer.fromJson<int>(json['recetaId']),
      etiquetaId: serializer.fromJson<int>(json['etiquetaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recetaId': serializer.toJson<int>(recetaId),
      'etiquetaId': serializer.toJson<int>(etiquetaId),
    };
  }

  RecetaEtiqueta copyWith({int? recetaId, int? etiquetaId}) => RecetaEtiqueta(
    recetaId: recetaId ?? this.recetaId,
    etiquetaId: etiquetaId ?? this.etiquetaId,
  );
  RecetaEtiqueta copyWithCompanion(RecetaEtiquetasCompanion data) {
    return RecetaEtiqueta(
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      etiquetaId: data.etiquetaId.present
          ? data.etiquetaId.value
          : this.etiquetaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecetaEtiqueta(')
          ..write('recetaId: $recetaId, ')
          ..write('etiquetaId: $etiquetaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(recetaId, etiquetaId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecetaEtiqueta &&
          other.recetaId == this.recetaId &&
          other.etiquetaId == this.etiquetaId);
}

class RecetaEtiquetasCompanion extends UpdateCompanion<RecetaEtiqueta> {
  final Value<int> recetaId;
  final Value<int> etiquetaId;
  final Value<int> rowid;
  const RecetaEtiquetasCompanion({
    this.recetaId = const Value.absent(),
    this.etiquetaId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecetaEtiquetasCompanion.insert({
    required int recetaId,
    required int etiquetaId,
    this.rowid = const Value.absent(),
  }) : recetaId = Value(recetaId),
       etiquetaId = Value(etiquetaId);
  static Insertable<RecetaEtiqueta> custom({
    Expression<int>? recetaId,
    Expression<int>? etiquetaId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recetaId != null) 'receta_id': recetaId,
      if (etiquetaId != null) 'etiqueta_id': etiquetaId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecetaEtiquetasCompanion copyWith({
    Value<int>? recetaId,
    Value<int>? etiquetaId,
    Value<int>? rowid,
  }) {
    return RecetaEtiquetasCompanion(
      recetaId: recetaId ?? this.recetaId,
      etiquetaId: etiquetaId ?? this.etiquetaId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (etiquetaId.present) {
      map['etiqueta_id'] = Variable<int>(etiquetaId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecetaEtiquetasCompanion(')
          ..write('recetaId: $recetaId, ')
          ..write('etiquetaId: $etiquetaId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DespensaTable extends Despensa
    with TableInfo<$DespensaTable, FilaDespensa> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DespensaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _baseIdMeta = const VerificationMeta('baseId');
  @override
  late final GeneratedColumn<int> baseId = GeneratedColumn<int>(
    'base_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredientes_base (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EstadoDespensa, String> estado =
      GeneratedColumn<String>(
        'estado',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EstadoDespensa>($DespensaTable.$converterestado);
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FuenteDespensa, String> fuente =
      GeneratedColumn<String>(
        'fuente',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FuenteDespensa>($DespensaTable.$converterfuente);
  static const VerificationMeta _confianzaMeta = const VerificationMeta(
    'confianza',
  );
  @override
  late final GeneratedColumn<double> confianza = GeneratedColumn<double>(
    'confianza',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    baseId,
    estado,
    fecha,
    fuente,
    confianza,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'despensa';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaDespensa> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('base_id')) {
      context.handle(
        _baseIdMeta,
        baseId.isAcceptableOrUnknown(data['base_id']!, _baseIdMeta),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('confianza')) {
      context.handle(
        _confianzaMeta,
        confianza.isAcceptableOrUnknown(data['confianza']!, _confianzaMeta),
      );
    } else if (isInserting) {
      context.missing(_confianzaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {baseId};
  @override
  FilaDespensa map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaDespensa(
      baseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_id'],
      )!,
      estado: $DespensaTable.$converterestado.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}estado'],
        )!,
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
      fuente: $DespensaTable.$converterfuente.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fuente'],
        )!,
      ),
      confianza: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confianza'],
      )!,
    );
  }

  @override
  $DespensaTable createAlias(String alias) {
    return $DespensaTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EstadoDespensa, String, String> $converterestado =
      const EnumNameConverter<EstadoDespensa>(EstadoDespensa.values);
  static JsonTypeConverter2<FuenteDespensa, String, String> $converterfuente =
      const EnumNameConverter<FuenteDespensa>(FuenteDespensa.values);
}

class FilaDespensa extends DataClass implements Insertable<FilaDespensa> {
  final int baseId;
  final EstadoDespensa estado;

  /// Día del dato, AAAA-MM-DD.
  final String fecha;
  final FuenteDespensa fuente;
  final double confianza;
  const FilaDespensa({
    required this.baseId,
    required this.estado,
    required this.fecha,
    required this.fuente,
    required this.confianza,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['base_id'] = Variable<int>(baseId);
    {
      map['estado'] = Variable<String>(
        $DespensaTable.$converterestado.toSql(estado),
      );
    }
    map['fecha'] = Variable<String>(fecha);
    {
      map['fuente'] = Variable<String>(
        $DespensaTable.$converterfuente.toSql(fuente),
      );
    }
    map['confianza'] = Variable<double>(confianza);
    return map;
  }

  DespensaCompanion toCompanion(bool nullToAbsent) {
    return DespensaCompanion(
      baseId: Value(baseId),
      estado: Value(estado),
      fecha: Value(fecha),
      fuente: Value(fuente),
      confianza: Value(confianza),
    );
  }

  factory FilaDespensa.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaDespensa(
      baseId: serializer.fromJson<int>(json['baseId']),
      estado: $DespensaTable.$converterestado.fromJson(
        serializer.fromJson<String>(json['estado']),
      ),
      fecha: serializer.fromJson<String>(json['fecha']),
      fuente: $DespensaTable.$converterfuente.fromJson(
        serializer.fromJson<String>(json['fuente']),
      ),
      confianza: serializer.fromJson<double>(json['confianza']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'baseId': serializer.toJson<int>(baseId),
      'estado': serializer.toJson<String>(
        $DespensaTable.$converterestado.toJson(estado),
      ),
      'fecha': serializer.toJson<String>(fecha),
      'fuente': serializer.toJson<String>(
        $DespensaTable.$converterfuente.toJson(fuente),
      ),
      'confianza': serializer.toJson<double>(confianza),
    };
  }

  FilaDespensa copyWith({
    int? baseId,
    EstadoDespensa? estado,
    String? fecha,
    FuenteDespensa? fuente,
    double? confianza,
  }) => FilaDespensa(
    baseId: baseId ?? this.baseId,
    estado: estado ?? this.estado,
    fecha: fecha ?? this.fecha,
    fuente: fuente ?? this.fuente,
    confianza: confianza ?? this.confianza,
  );
  FilaDespensa copyWithCompanion(DespensaCompanion data) {
    return FilaDespensa(
      baseId: data.baseId.present ? data.baseId.value : this.baseId,
      estado: data.estado.present ? data.estado.value : this.estado,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      fuente: data.fuente.present ? data.fuente.value : this.fuente,
      confianza: data.confianza.present ? data.confianza.value : this.confianza,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaDespensa(')
          ..write('baseId: $baseId, ')
          ..write('estado: $estado, ')
          ..write('fecha: $fecha, ')
          ..write('fuente: $fuente, ')
          ..write('confianza: $confianza')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(baseId, estado, fecha, fuente, confianza);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaDespensa &&
          other.baseId == this.baseId &&
          other.estado == this.estado &&
          other.fecha == this.fecha &&
          other.fuente == this.fuente &&
          other.confianza == this.confianza);
}

class DespensaCompanion extends UpdateCompanion<FilaDespensa> {
  final Value<int> baseId;
  final Value<EstadoDespensa> estado;
  final Value<String> fecha;
  final Value<FuenteDespensa> fuente;
  final Value<double> confianza;
  const DespensaCompanion({
    this.baseId = const Value.absent(),
    this.estado = const Value.absent(),
    this.fecha = const Value.absent(),
    this.fuente = const Value.absent(),
    this.confianza = const Value.absent(),
  });
  DespensaCompanion.insert({
    this.baseId = const Value.absent(),
    required EstadoDespensa estado,
    required String fecha,
    required FuenteDespensa fuente,
    required double confianza,
  }) : estado = Value(estado),
       fecha = Value(fecha),
       fuente = Value(fuente),
       confianza = Value(confianza);
  static Insertable<FilaDespensa> custom({
    Expression<int>? baseId,
    Expression<String>? estado,
    Expression<String>? fecha,
    Expression<String>? fuente,
    Expression<double>? confianza,
  }) {
    return RawValuesInsertable({
      if (baseId != null) 'base_id': baseId,
      if (estado != null) 'estado': estado,
      if (fecha != null) 'fecha': fecha,
      if (fuente != null) 'fuente': fuente,
      if (confianza != null) 'confianza': confianza,
    });
  }

  DespensaCompanion copyWith({
    Value<int>? baseId,
    Value<EstadoDespensa>? estado,
    Value<String>? fecha,
    Value<FuenteDespensa>? fuente,
    Value<double>? confianza,
  }) {
    return DespensaCompanion(
      baseId: baseId ?? this.baseId,
      estado: estado ?? this.estado,
      fecha: fecha ?? this.fecha,
      fuente: fuente ?? this.fuente,
      confianza: confianza ?? this.confianza,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (baseId.present) {
      map['base_id'] = Variable<int>(baseId.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(
        $DespensaTable.$converterestado.toSql(estado.value),
      );
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (fuente.present) {
      map['fuente'] = Variable<String>(
        $DespensaTable.$converterfuente.toSql(fuente.value),
      );
    }
    if (confianza.present) {
      map['confianza'] = Variable<double>(confianza.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DespensaCompanion(')
          ..write('baseId: $baseId, ')
          ..write('estado: $estado, ')
          ..write('fecha: $fecha, ')
          ..write('fuente: $fuente, ')
          ..write('confianza: $confianza')
          ..write(')'))
        .toString();
  }
}

class $SenalesTable extends Senales with TableInfo<$SenalesTable, FilaSenal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SenalesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _comensalIdMeta = const VerificationMeta(
    'comensalId',
  );
  @override
  late final GeneratedColumn<int> comensalId = GeneratedColumn<int>(
    'comensal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES comensales (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoSenal, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoSenal>($SenalesTable.$convertertipo);
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, comensalId, recetaId, tipo, fecha];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'senales';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaSenal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('comensal_id')) {
      context.handle(
        _comensalIdMeta,
        comensalId.isAcceptableOrUnknown(data['comensal_id']!, _comensalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_comensalIdMeta);
    }
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaSenal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaSenal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      comensalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comensal_id'],
      )!,
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      tipo: $SenalesTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
    );
  }

  @override
  $SenalesTable createAlias(String alias) {
    return $SenalesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoSenal, String, String> $convertertipo =
      const EnumNameConverter<TipoSenal>(TipoSenal.values);
}

class FilaSenal extends DataClass implements Insertable<FilaSenal> {
  final int id;
  final int comensalId;
  final int recetaId;
  final TipoSenal tipo;

  /// AAAA-MM-DD.
  final String fecha;
  const FilaSenal({
    required this.id,
    required this.comensalId,
    required this.recetaId,
    required this.tipo,
    required this.fecha,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['comensal_id'] = Variable<int>(comensalId);
    map['receta_id'] = Variable<int>(recetaId);
    {
      map['tipo'] = Variable<String>($SenalesTable.$convertertipo.toSql(tipo));
    }
    map['fecha'] = Variable<String>(fecha);
    return map;
  }

  SenalesCompanion toCompanion(bool nullToAbsent) {
    return SenalesCompanion(
      id: Value(id),
      comensalId: Value(comensalId),
      recetaId: Value(recetaId),
      tipo: Value(tipo),
      fecha: Value(fecha),
    );
  }

  factory FilaSenal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaSenal(
      id: serializer.fromJson<int>(json['id']),
      comensalId: serializer.fromJson<int>(json['comensalId']),
      recetaId: serializer.fromJson<int>(json['recetaId']),
      tipo: $SenalesTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      fecha: serializer.fromJson<String>(json['fecha']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'comensalId': serializer.toJson<int>(comensalId),
      'recetaId': serializer.toJson<int>(recetaId),
      'tipo': serializer.toJson<String>(
        $SenalesTable.$convertertipo.toJson(tipo),
      ),
      'fecha': serializer.toJson<String>(fecha),
    };
  }

  FilaSenal copyWith({
    int? id,
    int? comensalId,
    int? recetaId,
    TipoSenal? tipo,
    String? fecha,
  }) => FilaSenal(
    id: id ?? this.id,
    comensalId: comensalId ?? this.comensalId,
    recetaId: recetaId ?? this.recetaId,
    tipo: tipo ?? this.tipo,
    fecha: fecha ?? this.fecha,
  );
  FilaSenal copyWithCompanion(SenalesCompanion data) {
    return FilaSenal(
      id: data.id.present ? data.id.value : this.id,
      comensalId: data.comensalId.present
          ? data.comensalId.value
          : this.comensalId,
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaSenal(')
          ..write('id: $id, ')
          ..write('comensalId: $comensalId, ')
          ..write('recetaId: $recetaId, ')
          ..write('tipo: $tipo, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, comensalId, recetaId, tipo, fecha);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaSenal &&
          other.id == this.id &&
          other.comensalId == this.comensalId &&
          other.recetaId == this.recetaId &&
          other.tipo == this.tipo &&
          other.fecha == this.fecha);
}

class SenalesCompanion extends UpdateCompanion<FilaSenal> {
  final Value<int> id;
  final Value<int> comensalId;
  final Value<int> recetaId;
  final Value<TipoSenal> tipo;
  final Value<String> fecha;
  const SenalesCompanion({
    this.id = const Value.absent(),
    this.comensalId = const Value.absent(),
    this.recetaId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.fecha = const Value.absent(),
  });
  SenalesCompanion.insert({
    this.id = const Value.absent(),
    required int comensalId,
    required int recetaId,
    required TipoSenal tipo,
    required String fecha,
  }) : comensalId = Value(comensalId),
       recetaId = Value(recetaId),
       tipo = Value(tipo),
       fecha = Value(fecha);
  static Insertable<FilaSenal> custom({
    Expression<int>? id,
    Expression<int>? comensalId,
    Expression<int>? recetaId,
    Expression<String>? tipo,
    Expression<String>? fecha,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (comensalId != null) 'comensal_id': comensalId,
      if (recetaId != null) 'receta_id': recetaId,
      if (tipo != null) 'tipo': tipo,
      if (fecha != null) 'fecha': fecha,
    });
  }

  SenalesCompanion copyWith({
    Value<int>? id,
    Value<int>? comensalId,
    Value<int>? recetaId,
    Value<TipoSenal>? tipo,
    Value<String>? fecha,
  }) {
    return SenalesCompanion(
      id: id ?? this.id,
      comensalId: comensalId ?? this.comensalId,
      recetaId: recetaId ?? this.recetaId,
      tipo: tipo ?? this.tipo,
      fecha: fecha ?? this.fecha,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (comensalId.present) {
      map['comensal_id'] = Variable<int>(comensalId.value);
    }
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $SenalesTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SenalesCompanion(')
          ..write('id: $id, ')
          ..write('comensalId: $comensalId, ')
          ..write('recetaId: $recetaId, ')
          ..write('tipo: $tipo, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }
}

class $PropuestasMostradasTable extends PropuestasMostradas
    with TableInfo<$PropuestasMostradasTable, FilaMostrada> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PropuestasMostradasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _diaMeta = const VerificationMeta('dia');
  @override
  late final GeneratedColumn<String> dia = GeneratedColumn<String>(
    'dia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Momento, String> momento =
      GeneratedColumn<String>(
        'momento',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Momento>($PropuestasMostradasTable.$convertermomento);
  static const VerificationMeta _recetaIdMeta = const VerificationMeta(
    'recetaId',
  );
  @override
  late final GeneratedColumn<int> recetaId = GeneratedColumn<int>(
    'receta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recetas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _posicionMeta = const VerificationMeta(
    'posicion',
  );
  @override
  late final GeneratedColumn<int> posicion = GeneratedColumn<int>(
    'posicion',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rondaMeta = const VerificationMeta('ronda');
  @override
  late final GeneratedColumn<int> ronda = GeneratedColumn<int>(
    'ronda',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _paraProbarMeta = const VerificationMeta(
    'paraProbar',
  );
  @override
  late final GeneratedColumn<bool> paraProbar = GeneratedColumn<bool>(
    'para_probar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("para_probar" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cansancioMeta = const VerificationMeta(
    'cansancio',
  );
  @override
  late final GeneratedColumn<double> cansancio = GeneratedColumn<double>(
    'cansancio',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _elegidaMeta = const VerificationMeta(
    'elegida',
  );
  @override
  late final GeneratedColumn<bool> elegida = GeneratedColumn<bool>(
    'elegida',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("elegida" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dia,
    momento,
    recetaId,
    posicion,
    ronda,
    paraProbar,
    cansancio,
    elegida,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'propuestas_mostradas';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilaMostrada> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dia')) {
      context.handle(
        _diaMeta,
        dia.isAcceptableOrUnknown(data['dia']!, _diaMeta),
      );
    } else if (isInserting) {
      context.missing(_diaMeta);
    }
    if (data.containsKey('receta_id')) {
      context.handle(
        _recetaIdMeta,
        recetaId.isAcceptableOrUnknown(data['receta_id']!, _recetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recetaIdMeta);
    }
    if (data.containsKey('posicion')) {
      context.handle(
        _posicionMeta,
        posicion.isAcceptableOrUnknown(data['posicion']!, _posicionMeta),
      );
    } else if (isInserting) {
      context.missing(_posicionMeta);
    }
    if (data.containsKey('ronda')) {
      context.handle(
        _rondaMeta,
        ronda.isAcceptableOrUnknown(data['ronda']!, _rondaMeta),
      );
    }
    if (data.containsKey('para_probar')) {
      context.handle(
        _paraProbarMeta,
        paraProbar.isAcceptableOrUnknown(data['para_probar']!, _paraProbarMeta),
      );
    }
    if (data.containsKey('cansancio')) {
      context.handle(
        _cansancioMeta,
        cansancio.isAcceptableOrUnknown(data['cansancio']!, _cansancioMeta),
      );
    }
    if (data.containsKey('elegida')) {
      context.handle(
        _elegidaMeta,
        elegida.isAcceptableOrUnknown(data['elegida']!, _elegidaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaMostrada map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaMostrada(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dia'],
      )!,
      momento: $PropuestasMostradasTable.$convertermomento.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}momento'],
        )!,
      ),
      recetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receta_id'],
      )!,
      posicion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}posicion'],
      )!,
      ronda: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ronda'],
      )!,
      paraProbar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}para_probar'],
      )!,
      cansancio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cansancio'],
      )!,
      elegida: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}elegida'],
      )!,
    );
  }

  @override
  $PropuestasMostradasTable createAlias(String alias) {
    return $PropuestasMostradasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Momento, String, String> $convertermomento =
      const EnumNameConverter<Momento>(Momento.values);
}

class FilaMostrada extends DataClass implements Insertable<FilaMostrada> {
  final int id;

  /// AAAA-MM-DD.
  final String dia;
  final Momento momento;
  final int recetaId;
  final int posicion;
  final int ronda;
  final bool paraProbar;
  final double cansancio;
  final bool elegida;
  const FilaMostrada({
    required this.id,
    required this.dia,
    required this.momento,
    required this.recetaId,
    required this.posicion,
    required this.ronda,
    required this.paraProbar,
    required this.cansancio,
    required this.elegida,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dia'] = Variable<String>(dia);
    {
      map['momento'] = Variable<String>(
        $PropuestasMostradasTable.$convertermomento.toSql(momento),
      );
    }
    map['receta_id'] = Variable<int>(recetaId);
    map['posicion'] = Variable<int>(posicion);
    map['ronda'] = Variable<int>(ronda);
    map['para_probar'] = Variable<bool>(paraProbar);
    map['cansancio'] = Variable<double>(cansancio);
    map['elegida'] = Variable<bool>(elegida);
    return map;
  }

  PropuestasMostradasCompanion toCompanion(bool nullToAbsent) {
    return PropuestasMostradasCompanion(
      id: Value(id),
      dia: Value(dia),
      momento: Value(momento),
      recetaId: Value(recetaId),
      posicion: Value(posicion),
      ronda: Value(ronda),
      paraProbar: Value(paraProbar),
      cansancio: Value(cansancio),
      elegida: Value(elegida),
    );
  }

  factory FilaMostrada.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaMostrada(
      id: serializer.fromJson<int>(json['id']),
      dia: serializer.fromJson<String>(json['dia']),
      momento: $PropuestasMostradasTable.$convertermomento.fromJson(
        serializer.fromJson<String>(json['momento']),
      ),
      recetaId: serializer.fromJson<int>(json['recetaId']),
      posicion: serializer.fromJson<int>(json['posicion']),
      ronda: serializer.fromJson<int>(json['ronda']),
      paraProbar: serializer.fromJson<bool>(json['paraProbar']),
      cansancio: serializer.fromJson<double>(json['cansancio']),
      elegida: serializer.fromJson<bool>(json['elegida']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dia': serializer.toJson<String>(dia),
      'momento': serializer.toJson<String>(
        $PropuestasMostradasTable.$convertermomento.toJson(momento),
      ),
      'recetaId': serializer.toJson<int>(recetaId),
      'posicion': serializer.toJson<int>(posicion),
      'ronda': serializer.toJson<int>(ronda),
      'paraProbar': serializer.toJson<bool>(paraProbar),
      'cansancio': serializer.toJson<double>(cansancio),
      'elegida': serializer.toJson<bool>(elegida),
    };
  }

  FilaMostrada copyWith({
    int? id,
    String? dia,
    Momento? momento,
    int? recetaId,
    int? posicion,
    int? ronda,
    bool? paraProbar,
    double? cansancio,
    bool? elegida,
  }) => FilaMostrada(
    id: id ?? this.id,
    dia: dia ?? this.dia,
    momento: momento ?? this.momento,
    recetaId: recetaId ?? this.recetaId,
    posicion: posicion ?? this.posicion,
    ronda: ronda ?? this.ronda,
    paraProbar: paraProbar ?? this.paraProbar,
    cansancio: cansancio ?? this.cansancio,
    elegida: elegida ?? this.elegida,
  );
  FilaMostrada copyWithCompanion(PropuestasMostradasCompanion data) {
    return FilaMostrada(
      id: data.id.present ? data.id.value : this.id,
      dia: data.dia.present ? data.dia.value : this.dia,
      momento: data.momento.present ? data.momento.value : this.momento,
      recetaId: data.recetaId.present ? data.recetaId.value : this.recetaId,
      posicion: data.posicion.present ? data.posicion.value : this.posicion,
      ronda: data.ronda.present ? data.ronda.value : this.ronda,
      paraProbar: data.paraProbar.present
          ? data.paraProbar.value
          : this.paraProbar,
      cansancio: data.cansancio.present ? data.cansancio.value : this.cansancio,
      elegida: data.elegida.present ? data.elegida.value : this.elegida,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaMostrada(')
          ..write('id: $id, ')
          ..write('dia: $dia, ')
          ..write('momento: $momento, ')
          ..write('recetaId: $recetaId, ')
          ..write('posicion: $posicion, ')
          ..write('ronda: $ronda, ')
          ..write('paraProbar: $paraProbar, ')
          ..write('cansancio: $cansancio, ')
          ..write('elegida: $elegida')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dia,
    momento,
    recetaId,
    posicion,
    ronda,
    paraProbar,
    cansancio,
    elegida,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaMostrada &&
          other.id == this.id &&
          other.dia == this.dia &&
          other.momento == this.momento &&
          other.recetaId == this.recetaId &&
          other.posicion == this.posicion &&
          other.ronda == this.ronda &&
          other.paraProbar == this.paraProbar &&
          other.cansancio == this.cansancio &&
          other.elegida == this.elegida);
}

class PropuestasMostradasCompanion extends UpdateCompanion<FilaMostrada> {
  final Value<int> id;
  final Value<String> dia;
  final Value<Momento> momento;
  final Value<int> recetaId;
  final Value<int> posicion;
  final Value<int> ronda;
  final Value<bool> paraProbar;
  final Value<double> cansancio;
  final Value<bool> elegida;
  const PropuestasMostradasCompanion({
    this.id = const Value.absent(),
    this.dia = const Value.absent(),
    this.momento = const Value.absent(),
    this.recetaId = const Value.absent(),
    this.posicion = const Value.absent(),
    this.ronda = const Value.absent(),
    this.paraProbar = const Value.absent(),
    this.cansancio = const Value.absent(),
    this.elegida = const Value.absent(),
  });
  PropuestasMostradasCompanion.insert({
    this.id = const Value.absent(),
    required String dia,
    required Momento momento,
    required int recetaId,
    required int posicion,
    this.ronda = const Value.absent(),
    this.paraProbar = const Value.absent(),
    this.cansancio = const Value.absent(),
    this.elegida = const Value.absent(),
  }) : dia = Value(dia),
       momento = Value(momento),
       recetaId = Value(recetaId),
       posicion = Value(posicion);
  static Insertable<FilaMostrada> custom({
    Expression<int>? id,
    Expression<String>? dia,
    Expression<String>? momento,
    Expression<int>? recetaId,
    Expression<int>? posicion,
    Expression<int>? ronda,
    Expression<bool>? paraProbar,
    Expression<double>? cansancio,
    Expression<bool>? elegida,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dia != null) 'dia': dia,
      if (momento != null) 'momento': momento,
      if (recetaId != null) 'receta_id': recetaId,
      if (posicion != null) 'posicion': posicion,
      if (ronda != null) 'ronda': ronda,
      if (paraProbar != null) 'para_probar': paraProbar,
      if (cansancio != null) 'cansancio': cansancio,
      if (elegida != null) 'elegida': elegida,
    });
  }

  PropuestasMostradasCompanion copyWith({
    Value<int>? id,
    Value<String>? dia,
    Value<Momento>? momento,
    Value<int>? recetaId,
    Value<int>? posicion,
    Value<int>? ronda,
    Value<bool>? paraProbar,
    Value<double>? cansancio,
    Value<bool>? elegida,
  }) {
    return PropuestasMostradasCompanion(
      id: id ?? this.id,
      dia: dia ?? this.dia,
      momento: momento ?? this.momento,
      recetaId: recetaId ?? this.recetaId,
      posicion: posicion ?? this.posicion,
      ronda: ronda ?? this.ronda,
      paraProbar: paraProbar ?? this.paraProbar,
      cansancio: cansancio ?? this.cansancio,
      elegida: elegida ?? this.elegida,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dia.present) {
      map['dia'] = Variable<String>(dia.value);
    }
    if (momento.present) {
      map['momento'] = Variable<String>(
        $PropuestasMostradasTable.$convertermomento.toSql(momento.value),
      );
    }
    if (recetaId.present) {
      map['receta_id'] = Variable<int>(recetaId.value);
    }
    if (posicion.present) {
      map['posicion'] = Variable<int>(posicion.value);
    }
    if (ronda.present) {
      map['ronda'] = Variable<int>(ronda.value);
    }
    if (paraProbar.present) {
      map['para_probar'] = Variable<bool>(paraProbar.value);
    }
    if (cansancio.present) {
      map['cansancio'] = Variable<double>(cansancio.value);
    }
    if (elegida.present) {
      map['elegida'] = Variable<bool>(elegida.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PropuestasMostradasCompanion(')
          ..write('id: $id, ')
          ..write('dia: $dia, ')
          ..write('momento: $momento, ')
          ..write('recetaId: $recetaId, ')
          ..write('posicion: $posicion, ')
          ..write('ronda: $ronda, ')
          ..write('paraProbar: $paraProbar, ')
          ..write('cansancio: $cansancio, ')
          ..write('elegida: $elegida')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseDatos extends GeneratedDatabase {
  _$BaseDatos(QueryExecutor e) : super(e);
  $BaseDatosManager get managers => $BaseDatosManager(this);
  late final $ComensalesTable comensales = $ComensalesTable(this);
  late final $ComensalAlergenosTable comensalAlergenos =
      $ComensalAlergenosTable(this);
  late final $DietasTable dietas = $DietasTable(this);
  late final $DiasEspecialesTable diasEspeciales = $DiasEspecialesTable(this);
  late final $RecetasTable recetas = $RecetasTable(this);
  late final $RecetaAlergenosTable recetaAlergenos = $RecetaAlergenosTable(
    this,
  );
  late final $RecetaDietasTable recetaDietas = $RecetaDietasTable(this);
  late final $IngredientesBaseTable ingredientesBase = $IngredientesBaseTable(
    this,
  );
  late final $IngredientesTable ingredientes = $IngredientesTable(this);
  late final $PasosTable pasos = $PasosTable(this);
  late final $GustosRecetaTable gustosReceta = $GustosRecetaTable(this);
  late final $GustosIngredienteTable gustosIngrediente =
      $GustosIngredienteTable(this);
  late final $RestosTable restos = $RestosTable(this);
  late final $SobrasTable sobras = $SobrasTable(this);
  late final $GastosTable gastos = $GastosTable(this);
  late final $TicketAprendidoTable ticketAprendido = $TicketAprendidoTable(
    this,
  );
  late final $ListaCompraTable listaCompra = $ListaCompraTable(this);
  late final $ComidasTable comidas = $ComidasTable(this);
  late final $ComidaComensalesTable comidaComensales = $ComidaComensalesTable(
    this,
  );
  late final $AjustesTable ajustes = $AjustesTable(this);
  late final $EtiquetasTable etiquetas = $EtiquetasTable(this);
  late final $RecetaEtiquetasTable recetaEtiquetas = $RecetaEtiquetasTable(
    this,
  );
  late final $DespensaTable despensa = $DespensaTable(this);
  late final $SenalesTable senales = $SenalesTable(this);
  late final $PropuestasMostradasTable propuestasMostradas =
      $PropuestasMostradasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    comensales,
    comensalAlergenos,
    dietas,
    diasEspeciales,
    recetas,
    recetaAlergenos,
    recetaDietas,
    ingredientesBase,
    ingredientes,
    pasos,
    gustosReceta,
    gustosIngrediente,
    restos,
    sobras,
    gastos,
    ticketAprendido,
    listaCompra,
    comidas,
    comidaComensales,
    ajustes,
    etiquetas,
    recetaEtiquetas,
    despensa,
    senales,
    propuestasMostradas,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comensales',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('comensal_alergenos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comensales',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dietas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recetas', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('receta_alergenos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('receta_dietas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ingredientes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ingredientes_base',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ingredientes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pasos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comensales',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('gustos_receta', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('gustos_receta', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comensales',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('gustos_ingrediente', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ingredientes_base',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('gustos_ingrediente', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('restos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sobras', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ingredientes_base',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('gastos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ingredientes_base',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lista_compra', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comidas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('comida_comensales', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('receta_etiquetas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'etiquetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('receta_etiquetas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ingredientes_base',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('despensa', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'comensales',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('senales', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('senales', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recetas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('propuestas_mostradas', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ComensalesTableCreateCompanionBuilder = ComensalesCompanion Function({
  Value<int> id,
  required String nombre,
  Value<bool> activo,
  Value<NivelCocina?> nivelCocina,
  required String creadoEn,
});
typedef $$ComensalesTableUpdateCompanionBuilder = ComensalesCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<bool> activo,
  Value<NivelCocina?> nivelCocina,
  Value<String> creadoEn,
});

final class $$ComensalesTableReferences
    extends BaseReferences<_$BaseDatos, $ComensalesTable, FilaComensal> {
  $$ComensalesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ComensalAlergenosTable, List<ComensalAlergeno>>
  _comensalAlergenosRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.comensalAlergenos,
    aliasName: 'comensales__id__comensal_alergenos__comensal_id',
  );

  $$ComensalAlergenosTableProcessedTableManager get comensalAlergenosRefs {
    final manager = $$ComensalAlergenosTableTableManager(
      $_db,
      $_db.comensalAlergenos,
    ).filter((f) => f.comensalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _comensalAlergenosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DietasTable, List<FilaDieta>> _dietasRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.dietas,
    aliasName: 'comensales__id__dietas__comensal_id',
  );

  $$DietasTableProcessedTableManager get dietasRefs {
    final manager = $$DietasTableTableManager(
      $_db,
      $_db.dietas,
    ).filter((f) => f.comensalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_dietasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GustosRecetaTable, List<GustosRecetaData>>
  _gustosRecetaRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.gustosReceta,
    aliasName: 'comensales__id__gustos_receta__comensal_id',
  );

  $$GustosRecetaTableProcessedTableManager get gustosRecetaRefs {
    final manager = $$GustosRecetaTableTableManager(
      $_db,
      $_db.gustosReceta,
    ).filter((f) => f.comensalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_gustosRecetaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $GustosIngredienteTable,
    List<GustosIngredienteData>
  >
  _gustosIngredienteRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.gustosIngrediente,
    aliasName: 'comensales__id__gustos_ingrediente__comensal_id',
  );

  $$GustosIngredienteTableProcessedTableManager get gustosIngredienteRefs {
    final manager = $$GustosIngredienteTableTableManager(
      $_db,
      $_db.gustosIngrediente,
    ).filter((f) => f.comensalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _gustosIngredienteRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ComidaComensalesTable, List<ComidaComensale>>
  _comidaComensalesRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.comidaComensales,
    aliasName: 'comensales__id__comida_comensales__comensal_id',
  );

  $$ComidaComensalesTableProcessedTableManager get comidaComensalesRefs {
    final manager = $$ComidaComensalesTableTableManager(
      $_db,
      $_db.comidaComensales,
    ).filter((f) => f.comensalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _comidaComensalesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SenalesTable, List<FilaSenal>> _senalesRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.senales,
    aliasName: 'comensales__id__senales__comensal_id',
  );

  $$SenalesTableProcessedTableManager get senalesRefs {
    final manager = $$SenalesTableTableManager(
      $_db,
      $_db.senales,
    ).filter((f) => f.comensalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_senalesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ComensalesTableFilterComposer
    extends Composer<_$BaseDatos, $ComensalesTable> {
  $$ComensalesTableFilterComposer({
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

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<NivelCocina?, NivelCocina, String>
  get nivelCocina => $composableBuilder(
    column: $table.nivelCocina,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> comensalAlergenosRefs(
    Expression<bool> Function($$ComensalAlergenosTableFilterComposer f) f,
  ) {
    final $$ComensalAlergenosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comensalAlergenos,
      getReferencedColumn: (t) => t.comensalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalAlergenosTableFilterComposer(
            $db: $db,
            $table: $db.comensalAlergenos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dietasRefs(
    Expression<bool> Function($$DietasTableFilterComposer f) f,
  ) {
    final $$DietasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dietas,
      getReferencedColumn: (t) => t.comensalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DietasTableFilterComposer(
            $db: $db,
            $table: $db.dietas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gustosRecetaRefs(
    Expression<bool> Function($$GustosRecetaTableFilterComposer f) f,
  ) {
    final $$GustosRecetaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gustosReceta,
      getReferencedColumn: (t) => t.comensalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GustosRecetaTableFilterComposer(
            $db: $db,
            $table: $db.gustosReceta,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gustosIngredienteRefs(
    Expression<bool> Function($$GustosIngredienteTableFilterComposer f) f,
  ) {
    final $$GustosIngredienteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gustosIngrediente,
      getReferencedColumn: (t) => t.comensalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GustosIngredienteTableFilterComposer(
            $db: $db,
            $table: $db.gustosIngrediente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> comidaComensalesRefs(
    Expression<bool> Function($$ComidaComensalesTableFilterComposer f) f,
  ) {
    final $$ComidaComensalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comidaComensales,
      getReferencedColumn: (t) => t.comensalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComidaComensalesTableFilterComposer(
            $db: $db,
            $table: $db.comidaComensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> senalesRefs(
    Expression<bool> Function($$SenalesTableFilterComposer f) f,
  ) {
    final $$SenalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.senales,
      getReferencedColumn: (t) => t.comensalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SenalesTableFilterComposer(
            $db: $db,
            $table: $db.senales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComensalesTableOrderingComposer
    extends Composer<_$BaseDatos, $ComensalesTable> {
  $$ComensalesTableOrderingComposer({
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

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nivelCocina => $composableBuilder(
    column: $table.nivelCocina,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ComensalesTableAnnotationComposer
    extends Composer<_$BaseDatos, $ComensalesTable> {
  $$ComensalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<NivelCocina?, String> get nivelCocina =>
      $composableBuilder(
        column: $table.nivelCocina,
        builder: (column) => column,
      );

  GeneratedColumn<String> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  Expression<T> comensalAlergenosRefs<T extends Object>(
    Expression<T> Function($$ComensalAlergenosTableAnnotationComposer a) f,
  ) {
    final $$ComensalAlergenosTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.comensalAlergenos,
          getReferencedColumn: (t) => t.comensalId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ComensalAlergenosTableAnnotationComposer(
                $db: $db,
                $table: $db.comensalAlergenos,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> dietasRefs<T extends Object>(
    Expression<T> Function($$DietasTableAnnotationComposer a) f,
  ) {
    final $$DietasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dietas,
      getReferencedColumn: (t) => t.comensalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DietasTableAnnotationComposer(
            $db: $db,
            $table: $db.dietas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gustosRecetaRefs<T extends Object>(
    Expression<T> Function($$GustosRecetaTableAnnotationComposer a) f,
  ) {
    final $$GustosRecetaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gustosReceta,
      getReferencedColumn: (t) => t.comensalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GustosRecetaTableAnnotationComposer(
            $db: $db,
            $table: $db.gustosReceta,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gustosIngredienteRefs<T extends Object>(
    Expression<T> Function($$GustosIngredienteTableAnnotationComposer a) f,
  ) {
    final $$GustosIngredienteTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.gustosIngrediente,
          getReferencedColumn: (t) => t.comensalId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$GustosIngredienteTableAnnotationComposer(
                $db: $db,
                $table: $db.gustosIngrediente,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> comidaComensalesRefs<T extends Object>(
    Expression<T> Function($$ComidaComensalesTableAnnotationComposer a) f,
  ) {
    final $$ComidaComensalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comidaComensales,
      getReferencedColumn: (t) => t.comensalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComidaComensalesTableAnnotationComposer(
            $db: $db,
            $table: $db.comidaComensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> senalesRefs<T extends Object>(
    Expression<T> Function($$SenalesTableAnnotationComposer a) f,
  ) {
    final $$SenalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.senales,
      getReferencedColumn: (t) => t.comensalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SenalesTableAnnotationComposer(
            $db: $db,
            $table: $db.senales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComensalesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ComensalesTable,
          FilaComensal,
          $$ComensalesTableFilterComposer,
          $$ComensalesTableOrderingComposer,
          $$ComensalesTableAnnotationComposer,
          $$ComensalesTableCreateCompanionBuilder,
          $$ComensalesTableUpdateCompanionBuilder,
          (FilaComensal, $$ComensalesTableReferences),
          FilaComensal,
          PrefetchHooks Function({
            bool comensalAlergenosRefs,
            bool dietasRefs,
            bool gustosRecetaRefs,
            bool gustosIngredienteRefs,
            bool comidaComensalesRefs,
            bool senalesRefs,
          })
        > {
  $$ComensalesTableTableManager(_$BaseDatos db, $ComensalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComensalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComensalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComensalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<NivelCocina?> nivelCocina = const Value.absent(),
                Value<String> creadoEn = const Value.absent(),
              }) => ComensalesCompanion(
                id: id,
                nombre: nombre,
                activo: activo,
                nivelCocina: nivelCocina,
                creadoEn: creadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                Value<bool> activo = const Value.absent(),
                Value<NivelCocina?> nivelCocina = const Value.absent(),
                required String creadoEn,
              }) => ComensalesCompanion.insert(
                id: id,
                nombre: nombre,
                activo: activo,
                nivelCocina: nivelCocina,
                creadoEn: creadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComensalesTable, FilaComensal>(table),
                  $$ComensalesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                comensalAlergenosRefs = false,
                dietasRefs = false,
                gustosRecetaRefs = false,
                gustosIngredienteRefs = false,
                comidaComensalesRefs = false,
                senalesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (comensalAlergenosRefs) db.comensalAlergenos,
                    if (dietasRefs) db.dietas,
                    if (gustosRecetaRefs) db.gustosReceta,
                    if (gustosIngredienteRefs) db.gustosIngrediente,
                    if (comidaComensalesRefs) db.comidaComensales,
                    if (senalesRefs) db.senales,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (comensalAlergenosRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaComensal,
                          $ComensalesTable,
                          ComensalAlergeno,
                          $ComensalAlergenosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComensalesTableReferences
                              ._comensalAlergenosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComensalesTableReferences(
                                db,
                                table,
                                p0,
                              ).comensalAlergenosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comensal_id',
                          typedResults: items,
                        ),
                      if (dietasRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaComensal,
                          $ComensalesTable,
                          FilaDieta,
                          $DietasTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComensalesTableReferences
                              ._dietasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComensalesTableReferences(
                                db,
                                table,
                                p0,
                              ).dietasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comensal_id',
                          typedResults: items,
                        ),
                      if (gustosRecetaRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaComensal,
                          $ComensalesTable,
                          GustosRecetaData,
                          $GustosRecetaTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComensalesTableReferences
                              ._gustosRecetaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComensalesTableReferences(
                                db,
                                table,
                                p0,
                              ).gustosRecetaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comensal_id',
                          typedResults: items,
                        ),
                      if (gustosIngredienteRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaComensal,
                          $ComensalesTable,
                          GustosIngredienteData,
                          $GustosIngredienteTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComensalesTableReferences
                              ._gustosIngredienteRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComensalesTableReferences(
                                db,
                                table,
                                p0,
                              ).gustosIngredienteRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comensal_id',
                          typedResults: items,
                        ),
                      if (comidaComensalesRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaComensal,
                          $ComensalesTable,
                          ComidaComensale,
                          $ComidaComensalesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComensalesTableReferences
                              ._comidaComensalesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComensalesTableReferences(
                                db,
                                table,
                                p0,
                              ).comidaComensalesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comensal_id',
                          typedResults: items,
                        ),
                      if (senalesRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaComensal,
                          $ComensalesTable,
                          FilaSenal,
                          $SenalesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComensalesTableReferences
                              ._senalesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComensalesTableReferences(
                                db,
                                table,
                                p0,
                              ).senalesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comensal_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ComensalesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ComensalesTable,
      FilaComensal,
      $$ComensalesTableFilterComposer,
      $$ComensalesTableOrderingComposer,
      $$ComensalesTableAnnotationComposer,
      $$ComensalesTableCreateCompanionBuilder,
      $$ComensalesTableUpdateCompanionBuilder,
      (FilaComensal, $$ComensalesTableReferences),
      FilaComensal,
      PrefetchHooks Function({
        bool comensalAlergenosRefs,
        bool dietasRefs,
        bool gustosRecetaRefs,
        bool gustosIngredienteRefs,
        bool comidaComensalesRefs,
        bool senalesRefs,
      })
    >;
typedef $$ComensalAlergenosTableCreateCompanionBuilder =
    ComensalAlergenosCompanion Function({
      required int comensalId,
      required Alergeno alergeno,
      Value<int> rowid,
    });
typedef $$ComensalAlergenosTableUpdateCompanionBuilder =
    ComensalAlergenosCompanion Function({
      Value<int> comensalId,
      Value<Alergeno> alergeno,
      Value<int> rowid,
    });

final class $$ComensalAlergenosTableReferences
    extends
        BaseReferences<_$BaseDatos, $ComensalAlergenosTable, ComensalAlergeno> {
  $$ComensalAlergenosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ComensalesTable _comensalIdTable(_$BaseDatos db) => db.comensales
      .createAlias('comensal_alergenos__comensal_id__comensales__id');

  $$ComensalesTableProcessedTableManager get comensalId {
    final $_column = $_itemColumn<int>('comensal_id')!;

    final manager = $$ComensalesTableTableManager(
      $_db,
      $_db.comensales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comensalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ComensalAlergenosTableFilterComposer
    extends Composer<_$BaseDatos, $ComensalAlergenosTable> {
  $$ComensalAlergenosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Alergeno, Alergeno, String> get alergeno =>
      $composableBuilder(
        column: $table.alergeno,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ComensalesTableFilterComposer get comensalId {
    final $$ComensalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableFilterComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComensalAlergenosTableOrderingComposer
    extends Composer<_$BaseDatos, $ComensalAlergenosTable> {
  $$ComensalAlergenosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get alergeno => $composableBuilder(
    column: $table.alergeno,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComensalesTableOrderingComposer get comensalId {
    final $$ComensalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableOrderingComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComensalAlergenosTableAnnotationComposer
    extends Composer<_$BaseDatos, $ComensalAlergenosTable> {
  $$ComensalAlergenosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Alergeno, String> get alergeno =>
      $composableBuilder(column: $table.alergeno, builder: (column) => column);

  $$ComensalesTableAnnotationComposer get comensalId {
    final $$ComensalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableAnnotationComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComensalAlergenosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ComensalAlergenosTable,
          ComensalAlergeno,
          $$ComensalAlergenosTableFilterComposer,
          $$ComensalAlergenosTableOrderingComposer,
          $$ComensalAlergenosTableAnnotationComposer,
          $$ComensalAlergenosTableCreateCompanionBuilder,
          $$ComensalAlergenosTableUpdateCompanionBuilder,
          (ComensalAlergeno, $$ComensalAlergenosTableReferences),
          ComensalAlergeno,
          PrefetchHooks Function({bool comensalId})
        > {
  $$ComensalAlergenosTableTableManager(
    _$BaseDatos db,
    $ComensalAlergenosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComensalAlergenosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComensalAlergenosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComensalAlergenosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> comensalId = const Value.absent(),
                Value<Alergeno> alergeno = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ComensalAlergenosCompanion(
                comensalId: comensalId,
                alergeno: alergeno,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int comensalId,
                required Alergeno alergeno,
                Value<int> rowid = const Value.absent(),
              }) => ComensalAlergenosCompanion.insert(
                comensalId: comensalId,
                alergeno: alergeno,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComensalAlergenosTable, ComensalAlergeno>(table),
                  $$ComensalAlergenosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comensalId = false}) {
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
                    if (comensalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comensalId,
                        referencedTable: $$ComensalAlergenosTableReferences
                            ._comensalIdTable(db),
                        referencedColumn: $$ComensalAlergenosTableReferences
                            ._comensalIdTable(db)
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

typedef $$ComensalAlergenosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ComensalAlergenosTable,
      ComensalAlergeno,
      $$ComensalAlergenosTableFilterComposer,
      $$ComensalAlergenosTableOrderingComposer,
      $$ComensalAlergenosTableAnnotationComposer,
      $$ComensalAlergenosTableCreateCompanionBuilder,
      $$ComensalAlergenosTableUpdateCompanionBuilder,
      (ComensalAlergeno, $$ComensalAlergenosTableReferences),
      ComensalAlergeno,
      PrefetchHooks Function({bool comensalId})
    >;
typedef $$DietasTableCreateCompanionBuilder = DietasCompanion Function({
  Value<int> id,
  required int comensalId,
  required TipoDieta tipo,
  required Flexibilidad flexibilidad,
  Value<bool> libreFinesSemana,
  Value<String?> desde,
  Value<String?> hasta,
});
typedef $$DietasTableUpdateCompanionBuilder = DietasCompanion Function({
  Value<int> id,
  Value<int> comensalId,
  Value<TipoDieta> tipo,
  Value<Flexibilidad> flexibilidad,
  Value<bool> libreFinesSemana,
  Value<String?> desde,
  Value<String?> hasta,
});

final class $$DietasTableReferences
    extends BaseReferences<_$BaseDatos, $DietasTable, FilaDieta> {
  $$DietasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComensalesTable _comensalIdTable(_$BaseDatos db) =>
      db.comensales.createAlias('dietas__comensal_id__comensales__id');

  $$ComensalesTableProcessedTableManager get comensalId {
    final $_column = $_itemColumn<int>('comensal_id')!;

    final manager = $$ComensalesTableTableManager(
      $_db,
      $_db.comensales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comensalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DietasTableFilterComposer extends Composer<_$BaseDatos, $DietasTable> {
  $$DietasTableFilterComposer({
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

  ColumnWithTypeConverterFilters<TipoDieta, TipoDieta, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Flexibilidad, Flexibilidad, String>
  get flexibilidad => $composableBuilder(
    column: $table.flexibilidad,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get libreFinesSemana => $composableBuilder(
    column: $table.libreFinesSemana,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desde => $composableBuilder(
    column: $table.desde,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hasta => $composableBuilder(
    column: $table.hasta,
    builder: (column) => ColumnFilters(column),
  );

  $$ComensalesTableFilterComposer get comensalId {
    final $$ComensalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableFilterComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DietasTableOrderingComposer
    extends Composer<_$BaseDatos, $DietasTable> {
  $$DietasTableOrderingComposer({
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

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flexibilidad => $composableBuilder(
    column: $table.flexibilidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get libreFinesSemana => $composableBuilder(
    column: $table.libreFinesSemana,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desde => $composableBuilder(
    column: $table.desde,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hasta => $composableBuilder(
    column: $table.hasta,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComensalesTableOrderingComposer get comensalId {
    final $$ComensalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableOrderingComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DietasTableAnnotationComposer
    extends Composer<_$BaseDatos, $DietasTable> {
  $$DietasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoDieta, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Flexibilidad, String> get flexibilidad =>
      $composableBuilder(
        column: $table.flexibilidad,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get libreFinesSemana => $composableBuilder(
    column: $table.libreFinesSemana,
    builder: (column) => column,
  );

  GeneratedColumn<String> get desde =>
      $composableBuilder(column: $table.desde, builder: (column) => column);

  GeneratedColumn<String> get hasta =>
      $composableBuilder(column: $table.hasta, builder: (column) => column);

  $$ComensalesTableAnnotationComposer get comensalId {
    final $$ComensalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableAnnotationComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DietasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $DietasTable,
          FilaDieta,
          $$DietasTableFilterComposer,
          $$DietasTableOrderingComposer,
          $$DietasTableAnnotationComposer,
          $$DietasTableCreateCompanionBuilder,
          $$DietasTableUpdateCompanionBuilder,
          (FilaDieta, $$DietasTableReferences),
          FilaDieta,
          PrefetchHooks Function({bool comensalId})
        > {
  $$DietasTableTableManager(_$BaseDatos db, $DietasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DietasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DietasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DietasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> comensalId = const Value.absent(),
                Value<TipoDieta> tipo = const Value.absent(),
                Value<Flexibilidad> flexibilidad = const Value.absent(),
                Value<bool> libreFinesSemana = const Value.absent(),
                Value<String?> desde = const Value.absent(),
                Value<String?> hasta = const Value.absent(),
              }) => DietasCompanion(
                id: id,
                comensalId: comensalId,
                tipo: tipo,
                flexibilidad: flexibilidad,
                libreFinesSemana: libreFinesSemana,
                desde: desde,
                hasta: hasta,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int comensalId,
                required TipoDieta tipo,
                required Flexibilidad flexibilidad,
                Value<bool> libreFinesSemana = const Value.absent(),
                Value<String?> desde = const Value.absent(),
                Value<String?> hasta = const Value.absent(),
              }) => DietasCompanion.insert(
                id: id,
                comensalId: comensalId,
                tipo: tipo,
                flexibilidad: flexibilidad,
                libreFinesSemana: libreFinesSemana,
                desde: desde,
                hasta: hasta,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DietasTable, FilaDieta>(table),
                  $$DietasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comensalId = false}) {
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
                    if (comensalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comensalId,
                        referencedTable: $$DietasTableReferences
                            ._comensalIdTable(db),
                        referencedColumn: $$DietasTableReferences
                            ._comensalIdTable(db)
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

typedef $$DietasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $DietasTable,
      FilaDieta,
      $$DietasTableFilterComposer,
      $$DietasTableOrderingComposer,
      $$DietasTableAnnotationComposer,
      $$DietasTableCreateCompanionBuilder,
      $$DietasTableUpdateCompanionBuilder,
      (FilaDieta, $$DietasTableReferences),
      FilaDieta,
      PrefetchHooks Function({bool comensalId})
    >;
typedef $$DiasEspecialesTableCreateCompanionBuilder =
    DiasEspecialesCompanion Function({
      Value<int> id,
      required String fecha,
      Value<Momento?> momento,
      Value<String?> motivo,
    });
typedef $$DiasEspecialesTableUpdateCompanionBuilder =
    DiasEspecialesCompanion Function({
      Value<int> id,
      Value<String> fecha,
      Value<Momento?> momento,
      Value<String?> motivo,
    });

class $$DiasEspecialesTableFilterComposer
    extends Composer<_$BaseDatos, $DiasEspecialesTable> {
  $$DiasEspecialesTableFilterComposer({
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

  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Momento?, Momento, String> get momento =>
      $composableBuilder(
        column: $table.momento,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DiasEspecialesTableOrderingComposer
    extends Composer<_$BaseDatos, $DiasEspecialesTable> {
  $$DiasEspecialesTableOrderingComposer({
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

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get momento => $composableBuilder(
    column: $table.momento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DiasEspecialesTableAnnotationComposer
    extends Composer<_$BaseDatos, $DiasEspecialesTable> {
  $$DiasEspecialesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Momento?, String> get momento =>
      $composableBuilder(column: $table.momento, builder: (column) => column);

  GeneratedColumn<String> get motivo =>
      $composableBuilder(column: $table.motivo, builder: (column) => column);
}

class $$DiasEspecialesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $DiasEspecialesTable,
          FilaDiaEspecial,
          $$DiasEspecialesTableFilterComposer,
          $$DiasEspecialesTableOrderingComposer,
          $$DiasEspecialesTableAnnotationComposer,
          $$DiasEspecialesTableCreateCompanionBuilder,
          $$DiasEspecialesTableUpdateCompanionBuilder,
          (
            FilaDiaEspecial,
            BaseReferences<_$BaseDatos, $DiasEspecialesTable, FilaDiaEspecial>,
          ),
          FilaDiaEspecial,
          PrefetchHooks Function()
        > {
  $$DiasEspecialesTableTableManager(_$BaseDatos db, $DiasEspecialesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiasEspecialesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiasEspecialesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiasEspecialesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fecha = const Value.absent(),
                Value<Momento?> momento = const Value.absent(),
                Value<String?> motivo = const Value.absent(),
              }) => DiasEspecialesCompanion(
                id: id,
                fecha: fecha,
                momento: momento,
                motivo: motivo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fecha,
                Value<Momento?> momento = const Value.absent(),
                Value<String?> motivo = const Value.absent(),
              }) => DiasEspecialesCompanion.insert(
                id: id,
                fecha: fecha,
                momento: momento,
                motivo: motivo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DiasEspecialesTable, FilaDiaEspecial>(table),
                  BaseReferences<
                    _$BaseDatos,
                    $DiasEspecialesTable,
                    FilaDiaEspecial
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DiasEspecialesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $DiasEspecialesTable,
      FilaDiaEspecial,
      $$DiasEspecialesTableFilterComposer,
      $$DiasEspecialesTableOrderingComposer,
      $$DiasEspecialesTableAnnotationComposer,
      $$DiasEspecialesTableCreateCompanionBuilder,
      $$DiasEspecialesTableUpdateCompanionBuilder,
      (
        FilaDiaEspecial,
        BaseReferences<_$BaseDatos, $DiasEspecialesTable, FilaDiaEspecial>,
      ),
      FilaDiaEspecial,
      PrefetchHooks Function()
    >;
typedef $$RecetasTableCreateCompanionBuilder = RecetasCompanion Function({
  Value<int> id,
  required String titulo,
  required GrupoPlato grupo,
  required bool aptaComida,
  required bool aptaCena,
  required int minutos,
  required int raciones,
  required OrigenReceta origen,
  Value<String?> urlOrigen,
  required bool alergenosRevisados,
  Value<bool> archivada,
  Value<String?> nota,
  Value<String?> foto,
  Value<Temporada> temporada,
  Value<int?> versionDe,
  Value<Estilo?> estilo,
  Value<Tecnica?> tecnica,
  Value<Formato?> formato,
  Value<String?> guion,
  Value<Cultura?> cultura,
  Value<Coste?> coste,
  Value<bool> aptaDesayuno,
  Value<String?> alias,
  required String creadaEn,
  required String actualizadaEn,
});
typedef $$RecetasTableUpdateCompanionBuilder = RecetasCompanion Function({
  Value<int> id,
  Value<String> titulo,
  Value<GrupoPlato> grupo,
  Value<bool> aptaComida,
  Value<bool> aptaCena,
  Value<int> minutos,
  Value<int> raciones,
  Value<OrigenReceta> origen,
  Value<String?> urlOrigen,
  Value<bool> alergenosRevisados,
  Value<bool> archivada,
  Value<String?> nota,
  Value<String?> foto,
  Value<Temporada> temporada,
  Value<int?> versionDe,
  Value<Estilo?> estilo,
  Value<Tecnica?> tecnica,
  Value<Formato?> formato,
  Value<String?> guion,
  Value<Cultura?> cultura,
  Value<Coste?> coste,
  Value<bool> aptaDesayuno,
  Value<String?> alias,
  Value<String> creadaEn,
  Value<String> actualizadaEn,
});

final class $$RecetasTableReferences
    extends BaseReferences<_$BaseDatos, $RecetasTable, FilaReceta> {
  $$RecetasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RecetasTable _versionDeTable(_$BaseDatos db) =>
      db.recetas.createAlias('recetas__version_de__recetas__id');

  $$RecetasTableProcessedTableManager? get versionDe {
    final $_column = $_itemColumn<int>('version_de');
    if ($_column == null) return null;
    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_versionDeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RecetaAlergenosTable, List<RecetaAlergeno>>
  _recetaAlergenosRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.recetaAlergenos,
    aliasName: 'recetas__id__receta_alergenos__receta_id',
  );

  $$RecetaAlergenosTableProcessedTableManager get recetaAlergenosRefs {
    final manager = $$RecetaAlergenosTableTableManager(
      $_db,
      $_db.recetaAlergenos,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recetaAlergenosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecetaDietasTable, List<RecetaDieta>>
  _recetaDietasRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.recetaDietas,
    aliasName: 'recetas__id__receta_dietas__receta_id',
  );

  $$RecetaDietasTableProcessedTableManager get recetaDietasRefs {
    final manager = $$RecetaDietasTableTableManager(
      $_db,
      $_db.recetaDietas,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recetaDietasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IngredientesTable, List<FilaIngrediente>>
  _ingredientesRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.ingredientes,
    aliasName: 'recetas__id__ingredientes__receta_id',
  );

  $$IngredientesTableProcessedTableManager get ingredientesRefs {
    final manager = $$IngredientesTableTableManager(
      $_db,
      $_db.ingredientes,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ingredientesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PasosTable, List<FilaPaso>> _pasosRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.pasos,
    aliasName: 'recetas__id__pasos__receta_id',
  );

  $$PasosTableProcessedTableManager get pasosRefs {
    final manager = $$PasosTableTableManager(
      $_db,
      $_db.pasos,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pasosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GustosRecetaTable, List<GustosRecetaData>>
  _gustosRecetaRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.gustosReceta,
    aliasName: 'recetas__id__gustos_receta__receta_id',
  );

  $$GustosRecetaTableProcessedTableManager get gustosRecetaRefs {
    final manager = $$GustosRecetaTableTableManager(
      $_db,
      $_db.gustosReceta,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_gustosRecetaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RestosTable, List<FilaResto>> _restosRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.restos,
    aliasName: 'recetas__id__restos__receta_id',
  );

  $$RestosTableProcessedTableManager get restosRefs {
    final manager = $$RestosTableTableManager(
      $_db,
      $_db.restos,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_restosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SobrasTable, List<FilaSobra>> _sobrasRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.sobras,
    aliasName: 'recetas__id__sobras__receta_id',
  );

  $$SobrasTableProcessedTableManager get sobrasRefs {
    final manager = $$SobrasTableTableManager(
      $_db,
      $_db.sobras,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sobrasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ComidasTable, List<FilaComida>> _comidasRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.comidas,
    aliasName: 'recetas__id__comidas__receta_id',
  );

  $$ComidasTableProcessedTableManager get comidasRefs {
    final manager = $$ComidasTableTableManager(
      $_db,
      $_db.comidas,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_comidasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecetaEtiquetasTable, List<RecetaEtiqueta>>
  _recetaEtiquetasRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.recetaEtiquetas,
    aliasName: 'recetas__id__receta_etiquetas__receta_id',
  );

  $$RecetaEtiquetasTableProcessedTableManager get recetaEtiquetasRefs {
    final manager = $$RecetaEtiquetasTableTableManager(
      $_db,
      $_db.recetaEtiquetas,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recetaEtiquetasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SenalesTable, List<FilaSenal>> _senalesRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.senales,
    aliasName: 'recetas__id__senales__receta_id',
  );

  $$SenalesTableProcessedTableManager get senalesRefs {
    final manager = $$SenalesTableTableManager(
      $_db,
      $_db.senales,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_senalesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PropuestasMostradasTable, List<FilaMostrada>>
  _propuestasMostradasRefsTable(_$BaseDatos db) =>
      MultiTypedResultKey.fromTable(
        db.propuestasMostradas,
        aliasName: 'recetas__id__propuestas_mostradas__receta_id',
      );

  $$PropuestasMostradasTableProcessedTableManager get propuestasMostradasRefs {
    final manager = $$PropuestasMostradasTableTableManager(
      $_db,
      $_db.propuestasMostradas,
    ).filter((f) => f.recetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _propuestasMostradasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecetasTableFilterComposer
    extends Composer<_$BaseDatos, $RecetasTable> {
  $$RecetasTableFilterComposer({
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

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GrupoPlato, GrupoPlato, String> get grupo =>
      $composableBuilder(
        column: $table.grupo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get aptaComida => $composableBuilder(
    column: $table.aptaComida,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aptaCena => $composableBuilder(
    column: $table.aptaCena,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutos => $composableBuilder(
    column: $table.minutos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get raciones => $composableBuilder(
    column: $table.raciones,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OrigenReceta, OrigenReceta, String>
  get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get urlOrigen => $composableBuilder(
    column: $table.urlOrigen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get alergenosRevisados => $composableBuilder(
    column: $table.alergenosRevisados,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archivada => $composableBuilder(
    column: $table.archivada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foto => $composableBuilder(
    column: $table.foto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Temporada, Temporada, String> get temporada =>
      $composableBuilder(
        column: $table.temporada,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Estilo?, Estilo, String> get estilo =>
      $composableBuilder(
        column: $table.estilo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Tecnica?, Tecnica, String> get tecnica =>
      $composableBuilder(
        column: $table.tecnica,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Formato?, Formato, String> get formato =>
      $composableBuilder(
        column: $table.formato,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get guion => $composableBuilder(
    column: $table.guion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Cultura?, Cultura, String> get cultura =>
      $composableBuilder(
        column: $table.cultura,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Coste?, Coste, String> get coste =>
      $composableBuilder(
        column: $table.coste,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get aptaDesayuno => $composableBuilder(
    column: $table.aptaDesayuno,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actualizadaEn => $composableBuilder(
    column: $table.actualizadaEn,
    builder: (column) => ColumnFilters(column),
  );

  $$RecetasTableFilterComposer get versionDe {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.versionDe,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> recetaAlergenosRefs(
    Expression<bool> Function($$RecetaAlergenosTableFilterComposer f) f,
  ) {
    final $$RecetaAlergenosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recetaAlergenos,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetaAlergenosTableFilterComposer(
            $db: $db,
            $table: $db.recetaAlergenos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recetaDietasRefs(
    Expression<bool> Function($$RecetaDietasTableFilterComposer f) f,
  ) {
    final $$RecetaDietasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recetaDietas,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetaDietasTableFilterComposer(
            $db: $db,
            $table: $db.recetaDietas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ingredientesRefs(
    Expression<bool> Function($$IngredientesTableFilterComposer f) f,
  ) {
    final $$IngredientesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ingredientes,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesTableFilterComposer(
            $db: $db,
            $table: $db.ingredientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pasosRefs(
    Expression<bool> Function($$PasosTableFilterComposer f) f,
  ) {
    final $$PasosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pasos,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PasosTableFilterComposer(
            $db: $db,
            $table: $db.pasos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gustosRecetaRefs(
    Expression<bool> Function($$GustosRecetaTableFilterComposer f) f,
  ) {
    final $$GustosRecetaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gustosReceta,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GustosRecetaTableFilterComposer(
            $db: $db,
            $table: $db.gustosReceta,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> restosRefs(
    Expression<bool> Function($$RestosTableFilterComposer f) f,
  ) {
    final $$RestosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.restos,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RestosTableFilterComposer(
            $db: $db,
            $table: $db.restos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sobrasRefs(
    Expression<bool> Function($$SobrasTableFilterComposer f) f,
  ) {
    final $$SobrasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sobras,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SobrasTableFilterComposer(
            $db: $db,
            $table: $db.sobras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> comidasRefs(
    Expression<bool> Function($$ComidasTableFilterComposer f) f,
  ) {
    final $$ComidasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comidas,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComidasTableFilterComposer(
            $db: $db,
            $table: $db.comidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recetaEtiquetasRefs(
    Expression<bool> Function($$RecetaEtiquetasTableFilterComposer f) f,
  ) {
    final $$RecetaEtiquetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recetaEtiquetas,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetaEtiquetasTableFilterComposer(
            $db: $db,
            $table: $db.recetaEtiquetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> senalesRefs(
    Expression<bool> Function($$SenalesTableFilterComposer f) f,
  ) {
    final $$SenalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.senales,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SenalesTableFilterComposer(
            $db: $db,
            $table: $db.senales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> propuestasMostradasRefs(
    Expression<bool> Function($$PropuestasMostradasTableFilterComposer f) f,
  ) {
    final $$PropuestasMostradasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.propuestasMostradas,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PropuestasMostradasTableFilterComposer(
            $db: $db,
            $table: $db.propuestasMostradas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecetasTableOrderingComposer
    extends Composer<_$BaseDatos, $RecetasTable> {
  $$RecetasTableOrderingComposer({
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

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grupo => $composableBuilder(
    column: $table.grupo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aptaComida => $composableBuilder(
    column: $table.aptaComida,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aptaCena => $composableBuilder(
    column: $table.aptaCena,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutos => $composableBuilder(
    column: $table.minutos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get raciones => $composableBuilder(
    column: $table.raciones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urlOrigen => $composableBuilder(
    column: $table.urlOrigen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get alergenosRevisados => $composableBuilder(
    column: $table.alergenosRevisados,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archivada => $composableBuilder(
    column: $table.archivada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foto => $composableBuilder(
    column: $table.foto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get temporada => $composableBuilder(
    column: $table.temporada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estilo => $composableBuilder(
    column: $table.estilo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tecnica => $composableBuilder(
    column: $table.tecnica,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formato => $composableBuilder(
    column: $table.formato,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get guion => $composableBuilder(
    column: $table.guion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cultura => $composableBuilder(
    column: $table.cultura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coste => $composableBuilder(
    column: $table.coste,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aptaDesayuno => $composableBuilder(
    column: $table.aptaDesayuno,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actualizadaEn => $composableBuilder(
    column: $table.actualizadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecetasTableOrderingComposer get versionDe {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.versionDe,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecetasTableAnnotationComposer
    extends Composer<_$BaseDatos, $RecetasTable> {
  $$RecetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GrupoPlato, String> get grupo =>
      $composableBuilder(column: $table.grupo, builder: (column) => column);

  GeneratedColumn<bool> get aptaComida => $composableBuilder(
    column: $table.aptaComida,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get aptaCena =>
      $composableBuilder(column: $table.aptaCena, builder: (column) => column);

  GeneratedColumn<int> get minutos =>
      $composableBuilder(column: $table.minutos, builder: (column) => column);

  GeneratedColumn<int> get raciones =>
      $composableBuilder(column: $table.raciones, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OrigenReceta, String> get origen =>
      $composableBuilder(column: $table.origen, builder: (column) => column);

  GeneratedColumn<String> get urlOrigen =>
      $composableBuilder(column: $table.urlOrigen, builder: (column) => column);

  GeneratedColumn<bool> get alergenosRevisados => $composableBuilder(
    column: $table.alergenosRevisados,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archivada =>
      $composableBuilder(column: $table.archivada, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<String> get foto =>
      $composableBuilder(column: $table.foto, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Temporada, String> get temporada =>
      $composableBuilder(column: $table.temporada, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Estilo?, String> get estilo =>
      $composableBuilder(column: $table.estilo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Tecnica?, String> get tecnica =>
      $composableBuilder(column: $table.tecnica, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Formato?, String> get formato =>
      $composableBuilder(column: $table.formato, builder: (column) => column);

  GeneratedColumn<String> get guion =>
      $composableBuilder(column: $table.guion, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Cultura?, String> get cultura =>
      $composableBuilder(column: $table.cultura, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Coste?, String> get coste =>
      $composableBuilder(column: $table.coste, builder: (column) => column);

  GeneratedColumn<bool> get aptaDesayuno => $composableBuilder(
    column: $table.aptaDesayuno,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  GeneratedColumn<String> get creadaEn =>
      $composableBuilder(column: $table.creadaEn, builder: (column) => column);

  GeneratedColumn<String> get actualizadaEn => $composableBuilder(
    column: $table.actualizadaEn,
    builder: (column) => column,
  );

  $$RecetasTableAnnotationComposer get versionDe {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.versionDe,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> recetaAlergenosRefs<T extends Object>(
    Expression<T> Function($$RecetaAlergenosTableAnnotationComposer a) f,
  ) {
    final $$RecetaAlergenosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recetaAlergenos,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetaAlergenosTableAnnotationComposer(
            $db: $db,
            $table: $db.recetaAlergenos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recetaDietasRefs<T extends Object>(
    Expression<T> Function($$RecetaDietasTableAnnotationComposer a) f,
  ) {
    final $$RecetaDietasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recetaDietas,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetaDietasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetaDietas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ingredientesRefs<T extends Object>(
    Expression<T> Function($$IngredientesTableAnnotationComposer a) f,
  ) {
    final $$IngredientesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ingredientes,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pasosRefs<T extends Object>(
    Expression<T> Function($$PasosTableAnnotationComposer a) f,
  ) {
    final $$PasosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pasos,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PasosTableAnnotationComposer(
            $db: $db,
            $table: $db.pasos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gustosRecetaRefs<T extends Object>(
    Expression<T> Function($$GustosRecetaTableAnnotationComposer a) f,
  ) {
    final $$GustosRecetaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gustosReceta,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GustosRecetaTableAnnotationComposer(
            $db: $db,
            $table: $db.gustosReceta,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> restosRefs<T extends Object>(
    Expression<T> Function($$RestosTableAnnotationComposer a) f,
  ) {
    final $$RestosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.restos,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RestosTableAnnotationComposer(
            $db: $db,
            $table: $db.restos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sobrasRefs<T extends Object>(
    Expression<T> Function($$SobrasTableAnnotationComposer a) f,
  ) {
    final $$SobrasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sobras,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SobrasTableAnnotationComposer(
            $db: $db,
            $table: $db.sobras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> comidasRefs<T extends Object>(
    Expression<T> Function($$ComidasTableAnnotationComposer a) f,
  ) {
    final $$ComidasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comidas,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComidasTableAnnotationComposer(
            $db: $db,
            $table: $db.comidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recetaEtiquetasRefs<T extends Object>(
    Expression<T> Function($$RecetaEtiquetasTableAnnotationComposer a) f,
  ) {
    final $$RecetaEtiquetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recetaEtiquetas,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetaEtiquetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetaEtiquetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> senalesRefs<T extends Object>(
    Expression<T> Function($$SenalesTableAnnotationComposer a) f,
  ) {
    final $$SenalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.senales,
      getReferencedColumn: (t) => t.recetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SenalesTableAnnotationComposer(
            $db: $db,
            $table: $db.senales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> propuestasMostradasRefs<T extends Object>(
    Expression<T> Function($$PropuestasMostradasTableAnnotationComposer a) f,
  ) {
    final $$PropuestasMostradasTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.propuestasMostradas,
          getReferencedColumn: (t) => t.recetaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PropuestasMostradasTableAnnotationComposer(
                $db: $db,
                $table: $db.propuestasMostradas,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RecetasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $RecetasTable,
          FilaReceta,
          $$RecetasTableFilterComposer,
          $$RecetasTableOrderingComposer,
          $$RecetasTableAnnotationComposer,
          $$RecetasTableCreateCompanionBuilder,
          $$RecetasTableUpdateCompanionBuilder,
          (FilaReceta, $$RecetasTableReferences),
          FilaReceta,
          PrefetchHooks Function({
            bool versionDe,
            bool recetaAlergenosRefs,
            bool recetaDietasRefs,
            bool ingredientesRefs,
            bool pasosRefs,
            bool gustosRecetaRefs,
            bool restosRefs,
            bool sobrasRefs,
            bool comidasRefs,
            bool recetaEtiquetasRefs,
            bool senalesRefs,
            bool propuestasMostradasRefs,
          })
        > {
  $$RecetasTableTableManager(_$BaseDatos db, $RecetasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<GrupoPlato> grupo = const Value.absent(),
                Value<bool> aptaComida = const Value.absent(),
                Value<bool> aptaCena = const Value.absent(),
                Value<int> minutos = const Value.absent(),
                Value<int> raciones = const Value.absent(),
                Value<OrigenReceta> origen = const Value.absent(),
                Value<String?> urlOrigen = const Value.absent(),
                Value<bool> alergenosRevisados = const Value.absent(),
                Value<bool> archivada = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<String?> foto = const Value.absent(),
                Value<Temporada> temporada = const Value.absent(),
                Value<int?> versionDe = const Value.absent(),
                Value<Estilo?> estilo = const Value.absent(),
                Value<Tecnica?> tecnica = const Value.absent(),
                Value<Formato?> formato = const Value.absent(),
                Value<String?> guion = const Value.absent(),
                Value<Cultura?> cultura = const Value.absent(),
                Value<Coste?> coste = const Value.absent(),
                Value<bool> aptaDesayuno = const Value.absent(),
                Value<String?> alias = const Value.absent(),
                Value<String> creadaEn = const Value.absent(),
                Value<String> actualizadaEn = const Value.absent(),
              }) => RecetasCompanion(
                id: id,
                titulo: titulo,
                grupo: grupo,
                aptaComida: aptaComida,
                aptaCena: aptaCena,
                minutos: minutos,
                raciones: raciones,
                origen: origen,
                urlOrigen: urlOrigen,
                alergenosRevisados: alergenosRevisados,
                archivada: archivada,
                nota: nota,
                foto: foto,
                temporada: temporada,
                versionDe: versionDe,
                estilo: estilo,
                tecnica: tecnica,
                formato: formato,
                guion: guion,
                cultura: cultura,
                coste: coste,
                aptaDesayuno: aptaDesayuno,
                alias: alias,
                creadaEn: creadaEn,
                actualizadaEn: actualizadaEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String titulo,
                required GrupoPlato grupo,
                required bool aptaComida,
                required bool aptaCena,
                required int minutos,
                required int raciones,
                required OrigenReceta origen,
                Value<String?> urlOrigen = const Value.absent(),
                required bool alergenosRevisados,
                Value<bool> archivada = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<String?> foto = const Value.absent(),
                Value<Temporada> temporada = const Value.absent(),
                Value<int?> versionDe = const Value.absent(),
                Value<Estilo?> estilo = const Value.absent(),
                Value<Tecnica?> tecnica = const Value.absent(),
                Value<Formato?> formato = const Value.absent(),
                Value<String?> guion = const Value.absent(),
                Value<Cultura?> cultura = const Value.absent(),
                Value<Coste?> coste = const Value.absent(),
                Value<bool> aptaDesayuno = const Value.absent(),
                Value<String?> alias = const Value.absent(),
                required String creadaEn,
                required String actualizadaEn,
              }) => RecetasCompanion.insert(
                id: id,
                titulo: titulo,
                grupo: grupo,
                aptaComida: aptaComida,
                aptaCena: aptaCena,
                minutos: minutos,
                raciones: raciones,
                origen: origen,
                urlOrigen: urlOrigen,
                alergenosRevisados: alergenosRevisados,
                archivada: archivada,
                nota: nota,
                foto: foto,
                temporada: temporada,
                versionDe: versionDe,
                estilo: estilo,
                tecnica: tecnica,
                formato: formato,
                guion: guion,
                cultura: cultura,
                coste: coste,
                aptaDesayuno: aptaDesayuno,
                alias: alias,
                creadaEn: creadaEn,
                actualizadaEn: actualizadaEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecetasTable, FilaReceta>(table),
                  $$RecetasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                versionDe = false,
                recetaAlergenosRefs = false,
                recetaDietasRefs = false,
                ingredientesRefs = false,
                pasosRefs = false,
                gustosRecetaRefs = false,
                restosRefs = false,
                sobrasRefs = false,
                comidasRefs = false,
                recetaEtiquetasRefs = false,
                senalesRefs = false,
                propuestasMostradasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recetaAlergenosRefs) db.recetaAlergenos,
                    if (recetaDietasRefs) db.recetaDietas,
                    if (ingredientesRefs) db.ingredientes,
                    if (pasosRefs) db.pasos,
                    if (gustosRecetaRefs) db.gustosReceta,
                    if (restosRefs) db.restos,
                    if (sobrasRefs) db.sobras,
                    if (comidasRefs) db.comidas,
                    if (recetaEtiquetasRefs) db.recetaEtiquetas,
                    if (senalesRefs) db.senales,
                    if (propuestasMostradasRefs) db.propuestasMostradas,
                  ],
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
                        if (versionDe) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.versionDe,
                            referencedTable: $$RecetasTableReferences
                                ._versionDeTable(db),
                            referencedColumn: $$RecetasTableReferences
                                ._versionDeTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recetaAlergenosRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          RecetaAlergeno,
                          $RecetaAlergenosTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._recetaAlergenosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(
                                db,
                                table,
                                p0,
                              ).recetaAlergenosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                      if (recetaDietasRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          RecetaDieta,
                          $RecetaDietasTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._recetaDietasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(
                                db,
                                table,
                                p0,
                              ).recetaDietasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                      if (ingredientesRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          FilaIngrediente,
                          $IngredientesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._ingredientesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(
                                db,
                                table,
                                p0,
                              ).ingredientesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                      if (pasosRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          FilaPaso,
                          $PasosTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._pasosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(db, table, p0).pasosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                      if (gustosRecetaRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          GustosRecetaData,
                          $GustosRecetaTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._gustosRecetaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(
                                db,
                                table,
                                p0,
                              ).gustosRecetaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                      if (restosRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          FilaResto,
                          $RestosTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._restosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(
                                db,
                                table,
                                p0,
                              ).restosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                      if (sobrasRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          FilaSobra,
                          $SobrasTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._sobrasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(
                                db,
                                table,
                                p0,
                              ).sobrasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                      if (comidasRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          FilaComida,
                          $ComidasTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._comidasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(
                                db,
                                table,
                                p0,
                              ).comidasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                      if (recetaEtiquetasRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          RecetaEtiqueta,
                          $RecetaEtiquetasTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._recetaEtiquetasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(
                                db,
                                table,
                                p0,
                              ).recetaEtiquetasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                      if (senalesRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          FilaSenal,
                          $SenalesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._senalesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(
                                db,
                                table,
                                p0,
                              ).senalesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                      if (propuestasMostradasRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaReceta,
                          $RecetasTable,
                          FilaMostrada,
                          $PropuestasMostradasTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecetasTableReferences
                              ._propuestasMostradasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecetasTableReferences(
                                db,
                                table,
                                p0,
                              ).propuestasMostradasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receta_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecetasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $RecetasTable,
      FilaReceta,
      $$RecetasTableFilterComposer,
      $$RecetasTableOrderingComposer,
      $$RecetasTableAnnotationComposer,
      $$RecetasTableCreateCompanionBuilder,
      $$RecetasTableUpdateCompanionBuilder,
      (FilaReceta, $$RecetasTableReferences),
      FilaReceta,
      PrefetchHooks Function({
        bool versionDe,
        bool recetaAlergenosRefs,
        bool recetaDietasRefs,
        bool ingredientesRefs,
        bool pasosRefs,
        bool gustosRecetaRefs,
        bool restosRefs,
        bool sobrasRefs,
        bool comidasRefs,
        bool recetaEtiquetasRefs,
        bool senalesRefs,
        bool propuestasMostradasRefs,
      })
    >;
typedef $$RecetaAlergenosTableCreateCompanionBuilder =
    RecetaAlergenosCompanion Function({
      required int recetaId,
      required Alergeno alergeno,
      Value<int> rowid,
    });
typedef $$RecetaAlergenosTableUpdateCompanionBuilder =
    RecetaAlergenosCompanion Function({
      Value<int> recetaId,
      Value<Alergeno> alergeno,
      Value<int> rowid,
    });

final class $$RecetaAlergenosTableReferences
    extends BaseReferences<_$BaseDatos, $RecetaAlergenosTable, RecetaAlergeno> {
  $$RecetaAlergenosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('receta_alergenos__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecetaAlergenosTableFilterComposer
    extends Composer<_$BaseDatos, $RecetaAlergenosTable> {
  $$RecetaAlergenosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Alergeno, Alergeno, String> get alergeno =>
      $composableBuilder(
        column: $table.alergeno,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecetaAlergenosTableOrderingComposer
    extends Composer<_$BaseDatos, $RecetaAlergenosTable> {
  $$RecetaAlergenosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get alergeno => $composableBuilder(
    column: $table.alergeno,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecetaAlergenosTableAnnotationComposer
    extends Composer<_$BaseDatos, $RecetaAlergenosTable> {
  $$RecetaAlergenosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Alergeno, String> get alergeno =>
      $composableBuilder(column: $table.alergeno, builder: (column) => column);

  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecetaAlergenosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $RecetaAlergenosTable,
          RecetaAlergeno,
          $$RecetaAlergenosTableFilterComposer,
          $$RecetaAlergenosTableOrderingComposer,
          $$RecetaAlergenosTableAnnotationComposer,
          $$RecetaAlergenosTableCreateCompanionBuilder,
          $$RecetaAlergenosTableUpdateCompanionBuilder,
          (RecetaAlergeno, $$RecetaAlergenosTableReferences),
          RecetaAlergeno,
          PrefetchHooks Function({bool recetaId})
        > {
  $$RecetaAlergenosTableTableManager(
    _$BaseDatos db,
    $RecetaAlergenosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecetaAlergenosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecetaAlergenosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecetaAlergenosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> recetaId = const Value.absent(),
                Value<Alergeno> alergeno = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecetaAlergenosCompanion(
                recetaId: recetaId,
                alergeno: alergeno,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int recetaId,
                required Alergeno alergeno,
                Value<int> rowid = const Value.absent(),
              }) => RecetaAlergenosCompanion.insert(
                recetaId: recetaId,
                alergeno: alergeno,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecetaAlergenosTable, RecetaAlergeno>(table),
                  $$RecetaAlergenosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recetaId = false}) {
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
                    if (recetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recetaId,
                        referencedTable: $$RecetaAlergenosTableReferences
                            ._recetaIdTable(db),
                        referencedColumn: $$RecetaAlergenosTableReferences
                            ._recetaIdTable(db)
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

typedef $$RecetaAlergenosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $RecetaAlergenosTable,
      RecetaAlergeno,
      $$RecetaAlergenosTableFilterComposer,
      $$RecetaAlergenosTableOrderingComposer,
      $$RecetaAlergenosTableAnnotationComposer,
      $$RecetaAlergenosTableCreateCompanionBuilder,
      $$RecetaAlergenosTableUpdateCompanionBuilder,
      (RecetaAlergeno, $$RecetaAlergenosTableReferences),
      RecetaAlergeno,
      PrefetchHooks Function({bool recetaId})
    >;
typedef $$RecetaDietasTableCreateCompanionBuilder =
    RecetaDietasCompanion Function({
      required int recetaId,
      required TipoDieta tipo,
      Value<int> rowid,
    });
typedef $$RecetaDietasTableUpdateCompanionBuilder =
    RecetaDietasCompanion Function({
      Value<int> recetaId,
      Value<TipoDieta> tipo,
      Value<int> rowid,
    });

final class $$RecetaDietasTableReferences
    extends BaseReferences<_$BaseDatos, $RecetaDietasTable, RecetaDieta> {
  $$RecetaDietasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('receta_dietas__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecetaDietasTableFilterComposer
    extends Composer<_$BaseDatos, $RecetaDietasTable> {
  $$RecetaDietasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<TipoDieta, TipoDieta, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecetaDietasTableOrderingComposer
    extends Composer<_$BaseDatos, $RecetaDietasTable> {
  $$RecetaDietasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecetaDietasTableAnnotationComposer
    extends Composer<_$BaseDatos, $RecetaDietasTable> {
  $$RecetaDietasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<TipoDieta, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecetaDietasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $RecetaDietasTable,
          RecetaDieta,
          $$RecetaDietasTableFilterComposer,
          $$RecetaDietasTableOrderingComposer,
          $$RecetaDietasTableAnnotationComposer,
          $$RecetaDietasTableCreateCompanionBuilder,
          $$RecetaDietasTableUpdateCompanionBuilder,
          (RecetaDieta, $$RecetaDietasTableReferences),
          RecetaDieta,
          PrefetchHooks Function({bool recetaId})
        > {
  $$RecetaDietasTableTableManager(_$BaseDatos db, $RecetaDietasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecetaDietasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecetaDietasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecetaDietasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> recetaId = const Value.absent(),
                Value<TipoDieta> tipo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecetaDietasCompanion(
                recetaId: recetaId,
                tipo: tipo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int recetaId,
                required TipoDieta tipo,
                Value<int> rowid = const Value.absent(),
              }) => RecetaDietasCompanion.insert(
                recetaId: recetaId,
                tipo: tipo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecetaDietasTable, RecetaDieta>(table),
                  $$RecetaDietasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recetaId = false}) {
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
                    if (recetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recetaId,
                        referencedTable: $$RecetaDietasTableReferences
                            ._recetaIdTable(db),
                        referencedColumn: $$RecetaDietasTableReferences
                            ._recetaIdTable(db)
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

typedef $$RecetaDietasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $RecetaDietasTable,
      RecetaDieta,
      $$RecetaDietasTableFilterComposer,
      $$RecetaDietasTableOrderingComposer,
      $$RecetaDietasTableAnnotationComposer,
      $$RecetaDietasTableCreateCompanionBuilder,
      $$RecetaDietasTableUpdateCompanionBuilder,
      (RecetaDieta, $$RecetaDietasTableReferences),
      RecetaDieta,
      PrefetchHooks Function({bool recetaId})
    >;
typedef $$IngredientesBaseTableCreateCompanionBuilder =
    IngredientesBaseCompanion Function({
      Value<int> id,
      required String nombre,
      Value<String> sinonimos,
      Value<bool> basico,
    });
typedef $$IngredientesBaseTableUpdateCompanionBuilder =
    IngredientesBaseCompanion Function({
      Value<int> id,
      Value<String> nombre,
      Value<String> sinonimos,
      Value<bool> basico,
    });

final class $$IngredientesBaseTableReferences
    extends
        BaseReferences<
          _$BaseDatos,
          $IngredientesBaseTable,
          FilaIngredienteBase
        > {
  $$IngredientesBaseTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$IngredientesTable, List<FilaIngrediente>>
  _ingredientesRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.ingredientes,
    aliasName: 'ingredientes_base__id__ingredientes__base_id',
  );

  $$IngredientesTableProcessedTableManager get ingredientesRefs {
    final manager = $$IngredientesTableTableManager(
      $_db,
      $_db.ingredientes,
    ).filter((f) => f.baseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ingredientesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $GustosIngredienteTable,
    List<GustosIngredienteData>
  >
  _gustosIngredienteRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.gustosIngrediente,
    aliasName: 'ingredientes_base__id__gustos_ingrediente__base_id',
  );

  $$GustosIngredienteTableProcessedTableManager get gustosIngredienteRefs {
    final manager = $$GustosIngredienteTableTableManager(
      $_db,
      $_db.gustosIngrediente,
    ).filter((f) => f.baseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _gustosIngredienteRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GastosTable, List<FilaGasto>> _gastosRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.gastos,
    aliasName: 'ingredientes_base__id__gastos__base_id',
  );

  $$GastosTableProcessedTableManager get gastosRefs {
    final manager = $$GastosTableTableManager(
      $_db,
      $_db.gastos,
    ).filter((f) => f.baseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_gastosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ListaCompraTable, List<FilaListaCompra>>
  _listaCompraRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.listaCompra,
    aliasName: 'ingredientes_base__id__lista_compra__base_id',
  );

  $$ListaCompraTableProcessedTableManager get listaCompraRefs {
    final manager = $$ListaCompraTableTableManager(
      $_db,
      $_db.listaCompra,
    ).filter((f) => f.baseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_listaCompraRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DespensaTable, List<FilaDespensa>>
  _despensaRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.despensa,
    aliasName: 'ingredientes_base__id__despensa__base_id',
  );

  $$DespensaTableProcessedTableManager get despensaRefs {
    final manager = $$DespensaTableTableManager(
      $_db,
      $_db.despensa,
    ).filter((f) => f.baseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_despensaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IngredientesBaseTableFilterComposer
    extends Composer<_$BaseDatos, $IngredientesBaseTable> {
  $$IngredientesBaseTableFilterComposer({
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

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sinonimos => $composableBuilder(
    column: $table.sinonimos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get basico => $composableBuilder(
    column: $table.basico,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ingredientesRefs(
    Expression<bool> Function($$IngredientesTableFilterComposer f) f,
  ) {
    final $$IngredientesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ingredientes,
      getReferencedColumn: (t) => t.baseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesTableFilterComposer(
            $db: $db,
            $table: $db.ingredientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gustosIngredienteRefs(
    Expression<bool> Function($$GustosIngredienteTableFilterComposer f) f,
  ) {
    final $$GustosIngredienteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gustosIngrediente,
      getReferencedColumn: (t) => t.baseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GustosIngredienteTableFilterComposer(
            $db: $db,
            $table: $db.gustosIngrediente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gastosRefs(
    Expression<bool> Function($$GastosTableFilterComposer f) f,
  ) {
    final $$GastosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastos,
      getReferencedColumn: (t) => t.baseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosTableFilterComposer(
            $db: $db,
            $table: $db.gastos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> listaCompraRefs(
    Expression<bool> Function($$ListaCompraTableFilterComposer f) f,
  ) {
    final $$ListaCompraTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listaCompra,
      getReferencedColumn: (t) => t.baseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListaCompraTableFilterComposer(
            $db: $db,
            $table: $db.listaCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> despensaRefs(
    Expression<bool> Function($$DespensaTableFilterComposer f) f,
  ) {
    final $$DespensaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.despensa,
      getReferencedColumn: (t) => t.baseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DespensaTableFilterComposer(
            $db: $db,
            $table: $db.despensa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IngredientesBaseTableOrderingComposer
    extends Composer<_$BaseDatos, $IngredientesBaseTable> {
  $$IngredientesBaseTableOrderingComposer({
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

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sinonimos => $composableBuilder(
    column: $table.sinonimos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get basico => $composableBuilder(
    column: $table.basico,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IngredientesBaseTableAnnotationComposer
    extends Composer<_$BaseDatos, $IngredientesBaseTable> {
  $$IngredientesBaseTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get sinonimos =>
      $composableBuilder(column: $table.sinonimos, builder: (column) => column);

  GeneratedColumn<bool> get basico =>
      $composableBuilder(column: $table.basico, builder: (column) => column);

  Expression<T> ingredientesRefs<T extends Object>(
    Expression<T> Function($$IngredientesTableAnnotationComposer a) f,
  ) {
    final $$IngredientesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ingredientes,
      getReferencedColumn: (t) => t.baseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gustosIngredienteRefs<T extends Object>(
    Expression<T> Function($$GustosIngredienteTableAnnotationComposer a) f,
  ) {
    final $$GustosIngredienteTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.gustosIngrediente,
          getReferencedColumn: (t) => t.baseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$GustosIngredienteTableAnnotationComposer(
                $db: $db,
                $table: $db.gustosIngrediente,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> gastosRefs<T extends Object>(
    Expression<T> Function($$GastosTableAnnotationComposer a) f,
  ) {
    final $$GastosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastos,
      getReferencedColumn: (t) => t.baseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosTableAnnotationComposer(
            $db: $db,
            $table: $db.gastos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> listaCompraRefs<T extends Object>(
    Expression<T> Function($$ListaCompraTableAnnotationComposer a) f,
  ) {
    final $$ListaCompraTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listaCompra,
      getReferencedColumn: (t) => t.baseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListaCompraTableAnnotationComposer(
            $db: $db,
            $table: $db.listaCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> despensaRefs<T extends Object>(
    Expression<T> Function($$DespensaTableAnnotationComposer a) f,
  ) {
    final $$DespensaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.despensa,
      getReferencedColumn: (t) => t.baseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DespensaTableAnnotationComposer(
            $db: $db,
            $table: $db.despensa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IngredientesBaseTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $IngredientesBaseTable,
          FilaIngredienteBase,
          $$IngredientesBaseTableFilterComposer,
          $$IngredientesBaseTableOrderingComposer,
          $$IngredientesBaseTableAnnotationComposer,
          $$IngredientesBaseTableCreateCompanionBuilder,
          $$IngredientesBaseTableUpdateCompanionBuilder,
          (FilaIngredienteBase, $$IngredientesBaseTableReferences),
          FilaIngredienteBase,
          PrefetchHooks Function({
            bool ingredientesRefs,
            bool gustosIngredienteRefs,
            bool gastosRefs,
            bool listaCompraRefs,
            bool despensaRefs,
          })
        > {
  $$IngredientesBaseTableTableManager(
    _$BaseDatos db,
    $IngredientesBaseTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IngredientesBaseTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IngredientesBaseTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IngredientesBaseTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> sinonimos = const Value.absent(),
                Value<bool> basico = const Value.absent(),
              }) => IngredientesBaseCompanion(
                id: id,
                nombre: nombre,
                sinonimos: sinonimos,
                basico: basico,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                Value<String> sinonimos = const Value.absent(),
                Value<bool> basico = const Value.absent(),
              }) => IngredientesBaseCompanion.insert(
                id: id,
                nombre: nombre,
                sinonimos: sinonimos,
                basico: basico,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IngredientesBaseTable, FilaIngredienteBase>(
                    table,
                  ),
                  $$IngredientesBaseTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                ingredientesRefs = false,
                gustosIngredienteRefs = false,
                gastosRefs = false,
                listaCompraRefs = false,
                despensaRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (ingredientesRefs) db.ingredientes,
                    if (gustosIngredienteRefs) db.gustosIngrediente,
                    if (gastosRefs) db.gastos,
                    if (listaCompraRefs) db.listaCompra,
                    if (despensaRefs) db.despensa,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ingredientesRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaIngredienteBase,
                          $IngredientesBaseTable,
                          FilaIngrediente,
                          $IngredientesTable
                        >(
                          currentTable: table,
                          referencedTable: $$IngredientesBaseTableReferences
                              ._ingredientesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IngredientesBaseTableReferences(
                                db,
                                table,
                                p0,
                              ).ingredientesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'base_id',
                          typedResults: items,
                        ),
                      if (gustosIngredienteRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaIngredienteBase,
                          $IngredientesBaseTable,
                          GustosIngredienteData,
                          $GustosIngredienteTable
                        >(
                          currentTable: table,
                          referencedTable: $$IngredientesBaseTableReferences
                              ._gustosIngredienteRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IngredientesBaseTableReferences(
                                db,
                                table,
                                p0,
                              ).gustosIngredienteRefs,
                          currentColumn: 'id',
                          referencedColumn: 'base_id',
                          typedResults: items,
                        ),
                      if (gastosRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaIngredienteBase,
                          $IngredientesBaseTable,
                          FilaGasto,
                          $GastosTable
                        >(
                          currentTable: table,
                          referencedTable: $$IngredientesBaseTableReferences
                              ._gastosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IngredientesBaseTableReferences(
                                db,
                                table,
                                p0,
                              ).gastosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'base_id',
                          typedResults: items,
                        ),
                      if (listaCompraRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaIngredienteBase,
                          $IngredientesBaseTable,
                          FilaListaCompra,
                          $ListaCompraTable
                        >(
                          currentTable: table,
                          referencedTable: $$IngredientesBaseTableReferences
                              ._listaCompraRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IngredientesBaseTableReferences(
                                db,
                                table,
                                p0,
                              ).listaCompraRefs,
                          currentColumn: 'id',
                          referencedColumn: 'base_id',
                          typedResults: items,
                        ),
                      if (despensaRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaIngredienteBase,
                          $IngredientesBaseTable,
                          FilaDespensa,
                          $DespensaTable
                        >(
                          currentTable: table,
                          referencedTable: $$IngredientesBaseTableReferences
                              ._despensaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IngredientesBaseTableReferences(
                                db,
                                table,
                                p0,
                              ).despensaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'base_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$IngredientesBaseTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $IngredientesBaseTable,
      FilaIngredienteBase,
      $$IngredientesBaseTableFilterComposer,
      $$IngredientesBaseTableOrderingComposer,
      $$IngredientesBaseTableAnnotationComposer,
      $$IngredientesBaseTableCreateCompanionBuilder,
      $$IngredientesBaseTableUpdateCompanionBuilder,
      (FilaIngredienteBase, $$IngredientesBaseTableReferences),
      FilaIngredienteBase,
      PrefetchHooks Function({
        bool ingredientesRefs,
        bool gustosIngredienteRefs,
        bool gastosRefs,
        bool listaCompraRefs,
        bool despensaRefs,
      })
    >;
typedef $$IngredientesTableCreateCompanionBuilder =
    IngredientesCompanion Function({
      Value<int> id,
      required int recetaId,
      required int orden,
      required String texto,
      Value<int?> baseId,
    });
typedef $$IngredientesTableUpdateCompanionBuilder =
    IngredientesCompanion Function({
      Value<int> id,
      Value<int> recetaId,
      Value<int> orden,
      Value<String> texto,
      Value<int?> baseId,
    });

final class $$IngredientesTableReferences
    extends BaseReferences<_$BaseDatos, $IngredientesTable, FilaIngrediente> {
  $$IngredientesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('ingredientes__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $IngredientesBaseTable _baseIdTable(_$BaseDatos db) => db
      .ingredientesBase
      .createAlias('ingredientes__base_id__ingredientes_base__id');

  $$IngredientesBaseTableProcessedTableManager? get baseId {
    final $_column = $_itemColumn<int>('base_id');
    if ($_column == null) return null;
    final manager = $$IngredientesBaseTableTableManager(
      $_db,
      $_db.ingredientesBase,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_baseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IngredientesTableFilterComposer
    extends Composer<_$BaseDatos, $IngredientesTable> {
  $$IngredientesTableFilterComposer({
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

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnFilters(column),
  );

  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientesBaseTableFilterComposer get baseId {
    final $$IngredientesBaseTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableFilterComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IngredientesTableOrderingComposer
    extends Composer<_$BaseDatos, $IngredientesTable> {
  $$IngredientesTableOrderingComposer({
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

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientesBaseTableOrderingComposer get baseId {
    final $$IngredientesBaseTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableOrderingComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IngredientesTableAnnotationComposer
    extends Composer<_$BaseDatos, $IngredientesTable> {
  $$IngredientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  GeneratedColumn<String> get texto =>
      $composableBuilder(column: $table.texto, builder: (column) => column);

  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientesBaseTableAnnotationComposer get baseId {
    final $$IngredientesBaseTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IngredientesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $IngredientesTable,
          FilaIngrediente,
          $$IngredientesTableFilterComposer,
          $$IngredientesTableOrderingComposer,
          $$IngredientesTableAnnotationComposer,
          $$IngredientesTableCreateCompanionBuilder,
          $$IngredientesTableUpdateCompanionBuilder,
          (FilaIngrediente, $$IngredientesTableReferences),
          FilaIngrediente,
          PrefetchHooks Function({bool recetaId, bool baseId})
        > {
  $$IngredientesTableTableManager(_$BaseDatos db, $IngredientesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IngredientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IngredientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IngredientesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> recetaId = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<String> texto = const Value.absent(),
                Value<int?> baseId = const Value.absent(),
              }) => IngredientesCompanion(
                id: id,
                recetaId: recetaId,
                orden: orden,
                texto: texto,
                baseId: baseId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int recetaId,
                required int orden,
                required String texto,
                Value<int?> baseId = const Value.absent(),
              }) => IngredientesCompanion.insert(
                id: id,
                recetaId: recetaId,
                orden: orden,
                texto: texto,
                baseId: baseId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IngredientesTable, FilaIngrediente>(table),
                  $$IngredientesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recetaId = false, baseId = false}) {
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
                    if (recetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recetaId,
                        referencedTable: $$IngredientesTableReferences
                            ._recetaIdTable(db),
                        referencedColumn: $$IngredientesTableReferences
                            ._recetaIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (baseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.baseId,
                        referencedTable: $$IngredientesTableReferences
                            ._baseIdTable(db),
                        referencedColumn: $$IngredientesTableReferences
                            ._baseIdTable(db)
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

typedef $$IngredientesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $IngredientesTable,
      FilaIngrediente,
      $$IngredientesTableFilterComposer,
      $$IngredientesTableOrderingComposer,
      $$IngredientesTableAnnotationComposer,
      $$IngredientesTableCreateCompanionBuilder,
      $$IngredientesTableUpdateCompanionBuilder,
      (FilaIngrediente, $$IngredientesTableReferences),
      FilaIngrediente,
      PrefetchHooks Function({bool recetaId, bool baseId})
    >;
typedef $$PasosTableCreateCompanionBuilder = PasosCompanion Function({
  required int recetaId,
  required int orden,
  required String texto,
  Value<int> rowid,
});
typedef $$PasosTableUpdateCompanionBuilder = PasosCompanion Function({
  Value<int> recetaId,
  Value<int> orden,
  Value<String> texto,
  Value<int> rowid,
});

final class $$PasosTableReferences
    extends BaseReferences<_$BaseDatos, $PasosTable, FilaPaso> {
  $$PasosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('pasos__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PasosTableFilterComposer extends Composer<_$BaseDatos, $PasosTable> {
  $$PasosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnFilters(column),
  );

  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PasosTableOrderingComposer extends Composer<_$BaseDatos, $PasosTable> {
  $$PasosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PasosTableAnnotationComposer
    extends Composer<_$BaseDatos, $PasosTable> {
  $$PasosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  GeneratedColumn<String> get texto =>
      $composableBuilder(column: $table.texto, builder: (column) => column);

  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PasosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $PasosTable,
          FilaPaso,
          $$PasosTableFilterComposer,
          $$PasosTableOrderingComposer,
          $$PasosTableAnnotationComposer,
          $$PasosTableCreateCompanionBuilder,
          $$PasosTableUpdateCompanionBuilder,
          (FilaPaso, $$PasosTableReferences),
          FilaPaso,
          PrefetchHooks Function({bool recetaId})
        > {
  $$PasosTableTableManager(_$BaseDatos db, $PasosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PasosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PasosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PasosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> recetaId = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<String> texto = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PasosCompanion(
                recetaId: recetaId,
                orden: orden,
                texto: texto,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int recetaId,
                required int orden,
                required String texto,
                Value<int> rowid = const Value.absent(),
              }) => PasosCompanion.insert(
                recetaId: recetaId,
                orden: orden,
                texto: texto,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PasosTable, FilaPaso>(table),
                  $$PasosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recetaId = false}) {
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
                    if (recetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recetaId,
                        referencedTable: $$PasosTableReferences._recetaIdTable(
                          db,
                        ),
                        referencedColumn: $$PasosTableReferences
                            ._recetaIdTable(db)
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

typedef $$PasosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $PasosTable,
      FilaPaso,
      $$PasosTableFilterComposer,
      $$PasosTableOrderingComposer,
      $$PasosTableAnnotationComposer,
      $$PasosTableCreateCompanionBuilder,
      $$PasosTableUpdateCompanionBuilder,
      (FilaPaso, $$PasosTableReferences),
      FilaPaso,
      PrefetchHooks Function({bool recetaId})
    >;
typedef $$GustosRecetaTableCreateCompanionBuilder =
    GustosRecetaCompanion Function({
      required int comensalId,
      required int recetaId,
      required GustoReceta valor,
      Value<int> rowid,
    });
typedef $$GustosRecetaTableUpdateCompanionBuilder =
    GustosRecetaCompanion Function({
      Value<int> comensalId,
      Value<int> recetaId,
      Value<GustoReceta> valor,
      Value<int> rowid,
    });

final class $$GustosRecetaTableReferences
    extends BaseReferences<_$BaseDatos, $GustosRecetaTable, GustosRecetaData> {
  $$GustosRecetaTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComensalesTable _comensalIdTable(_$BaseDatos db) =>
      db.comensales.createAlias('gustos_receta__comensal_id__comensales__id');

  $$ComensalesTableProcessedTableManager get comensalId {
    final $_column = $_itemColumn<int>('comensal_id')!;

    final manager = $$ComensalesTableTableManager(
      $_db,
      $_db.comensales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comensalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('gustos_receta__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GustosRecetaTableFilterComposer
    extends Composer<_$BaseDatos, $GustosRecetaTable> {
  $$GustosRecetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<GustoReceta, GustoReceta, String> get valor =>
      $composableBuilder(
        column: $table.valor,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ComensalesTableFilterComposer get comensalId {
    final $$ComensalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableFilterComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GustosRecetaTableOrderingComposer
    extends Composer<_$BaseDatos, $GustosRecetaTable> {
  $$GustosRecetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComensalesTableOrderingComposer get comensalId {
    final $$ComensalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableOrderingComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GustosRecetaTableAnnotationComposer
    extends Composer<_$BaseDatos, $GustosRecetaTable> {
  $$GustosRecetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<GustoReceta, String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  $$ComensalesTableAnnotationComposer get comensalId {
    final $$ComensalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableAnnotationComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GustosRecetaTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $GustosRecetaTable,
          GustosRecetaData,
          $$GustosRecetaTableFilterComposer,
          $$GustosRecetaTableOrderingComposer,
          $$GustosRecetaTableAnnotationComposer,
          $$GustosRecetaTableCreateCompanionBuilder,
          $$GustosRecetaTableUpdateCompanionBuilder,
          (GustosRecetaData, $$GustosRecetaTableReferences),
          GustosRecetaData,
          PrefetchHooks Function({bool comensalId, bool recetaId})
        > {
  $$GustosRecetaTableTableManager(_$BaseDatos db, $GustosRecetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GustosRecetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GustosRecetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GustosRecetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> comensalId = const Value.absent(),
                Value<int> recetaId = const Value.absent(),
                Value<GustoReceta> valor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GustosRecetaCompanion(
                comensalId: comensalId,
                recetaId: recetaId,
                valor: valor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int comensalId,
                required int recetaId,
                required GustoReceta valor,
                Value<int> rowid = const Value.absent(),
              }) => GustosRecetaCompanion.insert(
                comensalId: comensalId,
                recetaId: recetaId,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GustosRecetaTable, GustosRecetaData>(table),
                  $$GustosRecetaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comensalId = false, recetaId = false}) {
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
                    if (comensalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comensalId,
                        referencedTable: $$GustosRecetaTableReferences
                            ._comensalIdTable(db),
                        referencedColumn: $$GustosRecetaTableReferences
                            ._comensalIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (recetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recetaId,
                        referencedTable: $$GustosRecetaTableReferences
                            ._recetaIdTable(db),
                        referencedColumn: $$GustosRecetaTableReferences
                            ._recetaIdTable(db)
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

typedef $$GustosRecetaTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $GustosRecetaTable,
      GustosRecetaData,
      $$GustosRecetaTableFilterComposer,
      $$GustosRecetaTableOrderingComposer,
      $$GustosRecetaTableAnnotationComposer,
      $$GustosRecetaTableCreateCompanionBuilder,
      $$GustosRecetaTableUpdateCompanionBuilder,
      (GustosRecetaData, $$GustosRecetaTableReferences),
      GustosRecetaData,
      PrefetchHooks Function({bool comensalId, bool recetaId})
    >;
typedef $$GustosIngredienteTableCreateCompanionBuilder =
    GustosIngredienteCompanion Function({
      required int comensalId,
      required int baseId,
      required GustoIngrediente valor,
      Value<int> rowid,
    });
typedef $$GustosIngredienteTableUpdateCompanionBuilder =
    GustosIngredienteCompanion Function({
      Value<int> comensalId,
      Value<int> baseId,
      Value<GustoIngrediente> valor,
      Value<int> rowid,
    });

final class $$GustosIngredienteTableReferences
    extends
        BaseReferences<
          _$BaseDatos,
          $GustosIngredienteTable,
          GustosIngredienteData
        > {
  $$GustosIngredienteTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ComensalesTable _comensalIdTable(_$BaseDatos db) => db.comensales
      .createAlias('gustos_ingrediente__comensal_id__comensales__id');

  $$ComensalesTableProcessedTableManager get comensalId {
    final $_column = $_itemColumn<int>('comensal_id')!;

    final manager = $$ComensalesTableTableManager(
      $_db,
      $_db.comensales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comensalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $IngredientesBaseTable _baseIdTable(_$BaseDatos db) => db
      .ingredientesBase
      .createAlias('gustos_ingrediente__base_id__ingredientes_base__id');

  $$IngredientesBaseTableProcessedTableManager get baseId {
    final $_column = $_itemColumn<int>('base_id')!;

    final manager = $$IngredientesBaseTableTableManager(
      $_db,
      $_db.ingredientesBase,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_baseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GustosIngredienteTableFilterComposer
    extends Composer<_$BaseDatos, $GustosIngredienteTable> {
  $$GustosIngredienteTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<GustoIngrediente, GustoIngrediente, String>
  get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ComensalesTableFilterComposer get comensalId {
    final $$ComensalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableFilterComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientesBaseTableFilterComposer get baseId {
    final $$IngredientesBaseTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableFilterComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GustosIngredienteTableOrderingComposer
    extends Composer<_$BaseDatos, $GustosIngredienteTable> {
  $$GustosIngredienteTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComensalesTableOrderingComposer get comensalId {
    final $$ComensalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableOrderingComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientesBaseTableOrderingComposer get baseId {
    final $$IngredientesBaseTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableOrderingComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GustosIngredienteTableAnnotationComposer
    extends Composer<_$BaseDatos, $GustosIngredienteTable> {
  $$GustosIngredienteTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<GustoIngrediente, String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  $$ComensalesTableAnnotationComposer get comensalId {
    final $$ComensalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableAnnotationComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientesBaseTableAnnotationComposer get baseId {
    final $$IngredientesBaseTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GustosIngredienteTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $GustosIngredienteTable,
          GustosIngredienteData,
          $$GustosIngredienteTableFilterComposer,
          $$GustosIngredienteTableOrderingComposer,
          $$GustosIngredienteTableAnnotationComposer,
          $$GustosIngredienteTableCreateCompanionBuilder,
          $$GustosIngredienteTableUpdateCompanionBuilder,
          (GustosIngredienteData, $$GustosIngredienteTableReferences),
          GustosIngredienteData,
          PrefetchHooks Function({bool comensalId, bool baseId})
        > {
  $$GustosIngredienteTableTableManager(
    _$BaseDatos db,
    $GustosIngredienteTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GustosIngredienteTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GustosIngredienteTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GustosIngredienteTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> comensalId = const Value.absent(),
                Value<int> baseId = const Value.absent(),
                Value<GustoIngrediente> valor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GustosIngredienteCompanion(
                comensalId: comensalId,
                baseId: baseId,
                valor: valor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int comensalId,
                required int baseId,
                required GustoIngrediente valor,
                Value<int> rowid = const Value.absent(),
              }) => GustosIngredienteCompanion.insert(
                comensalId: comensalId,
                baseId: baseId,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GustosIngredienteTable, GustosIngredienteData>(
                    table,
                  ),
                  $$GustosIngredienteTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comensalId = false, baseId = false}) {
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
                    if (comensalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comensalId,
                        referencedTable: $$GustosIngredienteTableReferences
                            ._comensalIdTable(db),
                        referencedColumn: $$GustosIngredienteTableReferences
                            ._comensalIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (baseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.baseId,
                        referencedTable: $$GustosIngredienteTableReferences
                            ._baseIdTable(db),
                        referencedColumn: $$GustosIngredienteTableReferences
                            ._baseIdTable(db)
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

typedef $$GustosIngredienteTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $GustosIngredienteTable,
      GustosIngredienteData,
      $$GustosIngredienteTableFilterComposer,
      $$GustosIngredienteTableOrderingComposer,
      $$GustosIngredienteTableAnnotationComposer,
      $$GustosIngredienteTableCreateCompanionBuilder,
      $$GustosIngredienteTableUpdateCompanionBuilder,
      (GustosIngredienteData, $$GustosIngredienteTableReferences),
      GustosIngredienteData,
      PrefetchHooks Function({bool comensalId, bool baseId})
    >;
typedef $$RestosTableCreateCompanionBuilder = RestosCompanion Function({
  Value<int> id,
  required int recetaId,
  required double raciones,
  required LugarResto lugar,
  required String guardadoEl,
  required String caducaEl,
  Value<bool> buscado,
  required EstadoResto estado,
  Value<String?> cerradoEl,
  Value<Momento?> comidoEn,
});
typedef $$RestosTableUpdateCompanionBuilder = RestosCompanion Function({
  Value<int> id,
  Value<int> recetaId,
  Value<double> raciones,
  Value<LugarResto> lugar,
  Value<String> guardadoEl,
  Value<String> caducaEl,
  Value<bool> buscado,
  Value<EstadoResto> estado,
  Value<String?> cerradoEl,
  Value<Momento?> comidoEn,
});

final class $$RestosTableReferences
    extends BaseReferences<_$BaseDatos, $RestosTable, FilaResto> {
  $$RestosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('restos__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RestosTableFilterComposer extends Composer<_$BaseDatos, $RestosTable> {
  $$RestosTableFilterComposer({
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

  ColumnFilters<double> get raciones => $composableBuilder(
    column: $table.raciones,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LugarResto, LugarResto, String> get lugar =>
      $composableBuilder(
        column: $table.lugar,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get guardadoEl => $composableBuilder(
    column: $table.guardadoEl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caducaEl => $composableBuilder(
    column: $table.caducaEl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get buscado => $composableBuilder(
    column: $table.buscado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EstadoResto, EstadoResto, String> get estado =>
      $composableBuilder(
        column: $table.estado,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get cerradoEl => $composableBuilder(
    column: $table.cerradoEl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Momento?, Momento, String> get comidoEn =>
      $composableBuilder(
        column: $table.comidoEn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RestosTableOrderingComposer
    extends Composer<_$BaseDatos, $RestosTable> {
  $$RestosTableOrderingComposer({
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

  ColumnOrderings<double> get raciones => $composableBuilder(
    column: $table.raciones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lugar => $composableBuilder(
    column: $table.lugar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get guardadoEl => $composableBuilder(
    column: $table.guardadoEl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caducaEl => $composableBuilder(
    column: $table.caducaEl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get buscado => $composableBuilder(
    column: $table.buscado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cerradoEl => $composableBuilder(
    column: $table.cerradoEl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comidoEn => $composableBuilder(
    column: $table.comidoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RestosTableAnnotationComposer
    extends Composer<_$BaseDatos, $RestosTable> {
  $$RestosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get raciones =>
      $composableBuilder(column: $table.raciones, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LugarResto, String> get lugar =>
      $composableBuilder(column: $table.lugar, builder: (column) => column);

  GeneratedColumn<String> get guardadoEl => $composableBuilder(
    column: $table.guardadoEl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get caducaEl =>
      $composableBuilder(column: $table.caducaEl, builder: (column) => column);

  GeneratedColumn<bool> get buscado =>
      $composableBuilder(column: $table.buscado, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EstadoResto, String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<String> get cerradoEl =>
      $composableBuilder(column: $table.cerradoEl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Momento?, String> get comidoEn =>
      $composableBuilder(column: $table.comidoEn, builder: (column) => column);

  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RestosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $RestosTable,
          FilaResto,
          $$RestosTableFilterComposer,
          $$RestosTableOrderingComposer,
          $$RestosTableAnnotationComposer,
          $$RestosTableCreateCompanionBuilder,
          $$RestosTableUpdateCompanionBuilder,
          (FilaResto, $$RestosTableReferences),
          FilaResto,
          PrefetchHooks Function({bool recetaId})
        > {
  $$RestosTableTableManager(_$BaseDatos db, $RestosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RestosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RestosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RestosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> recetaId = const Value.absent(),
                Value<double> raciones = const Value.absent(),
                Value<LugarResto> lugar = const Value.absent(),
                Value<String> guardadoEl = const Value.absent(),
                Value<String> caducaEl = const Value.absent(),
                Value<bool> buscado = const Value.absent(),
                Value<EstadoResto> estado = const Value.absent(),
                Value<String?> cerradoEl = const Value.absent(),
                Value<Momento?> comidoEn = const Value.absent(),
              }) => RestosCompanion(
                id: id,
                recetaId: recetaId,
                raciones: raciones,
                lugar: lugar,
                guardadoEl: guardadoEl,
                caducaEl: caducaEl,
                buscado: buscado,
                estado: estado,
                cerradoEl: cerradoEl,
                comidoEn: comidoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int recetaId,
                required double raciones,
                required LugarResto lugar,
                required String guardadoEl,
                required String caducaEl,
                Value<bool> buscado = const Value.absent(),
                required EstadoResto estado,
                Value<String?> cerradoEl = const Value.absent(),
                Value<Momento?> comidoEn = const Value.absent(),
              }) => RestosCompanion.insert(
                id: id,
                recetaId: recetaId,
                raciones: raciones,
                lugar: lugar,
                guardadoEl: guardadoEl,
                caducaEl: caducaEl,
                buscado: buscado,
                estado: estado,
                cerradoEl: cerradoEl,
                comidoEn: comidoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RestosTable, FilaResto>(table),
                  $$RestosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recetaId = false}) {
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
                    if (recetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recetaId,
                        referencedTable: $$RestosTableReferences._recetaIdTable(
                          db,
                        ),
                        referencedColumn: $$RestosTableReferences
                            ._recetaIdTable(db)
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

typedef $$RestosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $RestosTable,
      FilaResto,
      $$RestosTableFilterComposer,
      $$RestosTableOrderingComposer,
      $$RestosTableAnnotationComposer,
      $$RestosTableCreateCompanionBuilder,
      $$RestosTableUpdateCompanionBuilder,
      (FilaResto, $$RestosTableReferences),
      FilaResto,
      PrefetchHooks Function({bool recetaId})
    >;
typedef $$SobrasTableCreateCompanionBuilder = SobrasCompanion Function({
  Value<int> id,
  required int recetaId,
  required String dia,
  required CantidadResto cantidad,
  Value<bool> buscado,
});
typedef $$SobrasTableUpdateCompanionBuilder = SobrasCompanion Function({
  Value<int> id,
  Value<int> recetaId,
  Value<String> dia,
  Value<CantidadResto> cantidad,
  Value<bool> buscado,
});

final class $$SobrasTableReferences
    extends BaseReferences<_$BaseDatos, $SobrasTable, FilaSobra> {
  $$SobrasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('sobras__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SobrasTableFilterComposer extends Composer<_$BaseDatos, $SobrasTable> {
  $$SobrasTableFilterComposer({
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

  ColumnFilters<String> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CantidadResto, CantidadResto, String>
  get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get buscado => $composableBuilder(
    column: $table.buscado,
    builder: (column) => ColumnFilters(column),
  );

  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SobrasTableOrderingComposer
    extends Composer<_$BaseDatos, $SobrasTable> {
  $$SobrasTableOrderingComposer({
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

  ColumnOrderings<String> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get buscado => $composableBuilder(
    column: $table.buscado,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SobrasTableAnnotationComposer
    extends Composer<_$BaseDatos, $SobrasTable> {
  $$SobrasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dia =>
      $composableBuilder(column: $table.dia, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CantidadResto, String> get cantidad =>
      $composableBuilder(column: $table.cantidad, builder: (column) => column);

  GeneratedColumn<bool> get buscado =>
      $composableBuilder(column: $table.buscado, builder: (column) => column);

  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SobrasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $SobrasTable,
          FilaSobra,
          $$SobrasTableFilterComposer,
          $$SobrasTableOrderingComposer,
          $$SobrasTableAnnotationComposer,
          $$SobrasTableCreateCompanionBuilder,
          $$SobrasTableUpdateCompanionBuilder,
          (FilaSobra, $$SobrasTableReferences),
          FilaSobra,
          PrefetchHooks Function({bool recetaId})
        > {
  $$SobrasTableTableManager(_$BaseDatos db, $SobrasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SobrasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SobrasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SobrasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> recetaId = const Value.absent(),
                Value<String> dia = const Value.absent(),
                Value<CantidadResto> cantidad = const Value.absent(),
                Value<bool> buscado = const Value.absent(),
              }) => SobrasCompanion(
                id: id,
                recetaId: recetaId,
                dia: dia,
                cantidad: cantidad,
                buscado: buscado,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int recetaId,
                required String dia,
                required CantidadResto cantidad,
                Value<bool> buscado = const Value.absent(),
              }) => SobrasCompanion.insert(
                id: id,
                recetaId: recetaId,
                dia: dia,
                cantidad: cantidad,
                buscado: buscado,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SobrasTable, FilaSobra>(table),
                  $$SobrasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recetaId = false}) {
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
                    if (recetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recetaId,
                        referencedTable: $$SobrasTableReferences._recetaIdTable(
                          db,
                        ),
                        referencedColumn: $$SobrasTableReferences
                            ._recetaIdTable(db)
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

typedef $$SobrasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $SobrasTable,
      FilaSobra,
      $$SobrasTableFilterComposer,
      $$SobrasTableOrderingComposer,
      $$SobrasTableAnnotationComposer,
      $$SobrasTableCreateCompanionBuilder,
      $$SobrasTableUpdateCompanionBuilder,
      (FilaSobra, $$SobrasTableReferences),
      FilaSobra,
      PrefetchHooks Function({bool recetaId})
    >;
typedef $$GastosTableCreateCompanionBuilder = GastosCompanion Function({
  Value<int> id,
  required String dia,
  required String texto,
  required CategoriaGasto categoria,
  required double importe,
  required TipoGasto tipo,
  Value<int?> baseId,
});
typedef $$GastosTableUpdateCompanionBuilder = GastosCompanion Function({
  Value<int> id,
  Value<String> dia,
  Value<String> texto,
  Value<CategoriaGasto> categoria,
  Value<double> importe,
  Value<TipoGasto> tipo,
  Value<int?> baseId,
});

final class $$GastosTableReferences
    extends BaseReferences<_$BaseDatos, $GastosTable, FilaGasto> {
  $$GastosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IngredientesBaseTable _baseIdTable(_$BaseDatos db) =>
      db.ingredientesBase.createAlias('gastos__base_id__ingredientes_base__id');

  $$IngredientesBaseTableProcessedTableManager? get baseId {
    final $_column = $_itemColumn<int>('base_id');
    if ($_column == null) return null;
    final manager = $$IngredientesBaseTableTableManager(
      $_db,
      $_db.ingredientesBase,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_baseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GastosTableFilterComposer extends Composer<_$BaseDatos, $GastosTable> {
  $$GastosTableFilterComposer({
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

  ColumnFilters<String> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CategoriaGasto, CategoriaGasto, String>
  get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get importe => $composableBuilder(
    column: $table.importe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoGasto, TipoGasto, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$IngredientesBaseTableFilterComposer get baseId {
    final $$IngredientesBaseTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableFilterComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GastosTableOrderingComposer
    extends Composer<_$BaseDatos, $GastosTable> {
  $$GastosTableOrderingComposer({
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

  ColumnOrderings<String> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get importe => $composableBuilder(
    column: $table.importe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  $$IngredientesBaseTableOrderingComposer get baseId {
    final $$IngredientesBaseTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableOrderingComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GastosTableAnnotationComposer
    extends Composer<_$BaseDatos, $GastosTable> {
  $$GastosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dia =>
      $composableBuilder(column: $table.dia, builder: (column) => column);

  GeneratedColumn<String> get texto =>
      $composableBuilder(column: $table.texto, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CategoriaGasto, String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumn<double> get importe =>
      $composableBuilder(column: $table.importe, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoGasto, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  $$IngredientesBaseTableAnnotationComposer get baseId {
    final $$IngredientesBaseTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GastosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $GastosTable,
          FilaGasto,
          $$GastosTableFilterComposer,
          $$GastosTableOrderingComposer,
          $$GastosTableAnnotationComposer,
          $$GastosTableCreateCompanionBuilder,
          $$GastosTableUpdateCompanionBuilder,
          (FilaGasto, $$GastosTableReferences),
          FilaGasto,
          PrefetchHooks Function({bool baseId})
        > {
  $$GastosTableTableManager(_$BaseDatos db, $GastosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GastosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GastosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GastosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> dia = const Value.absent(),
                Value<String> texto = const Value.absent(),
                Value<CategoriaGasto> categoria = const Value.absent(),
                Value<double> importe = const Value.absent(),
                Value<TipoGasto> tipo = const Value.absent(),
                Value<int?> baseId = const Value.absent(),
              }) => GastosCompanion(
                id: id,
                dia: dia,
                texto: texto,
                categoria: categoria,
                importe: importe,
                tipo: tipo,
                baseId: baseId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String dia,
                required String texto,
                required CategoriaGasto categoria,
                required double importe,
                required TipoGasto tipo,
                Value<int?> baseId = const Value.absent(),
              }) => GastosCompanion.insert(
                id: id,
                dia: dia,
                texto: texto,
                categoria: categoria,
                importe: importe,
                tipo: tipo,
                baseId: baseId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GastosTable, FilaGasto>(table),
                  $$GastosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({baseId = false}) {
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
                    if (baseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.baseId,
                        referencedTable: $$GastosTableReferences._baseIdTable(
                          db,
                        ),
                        referencedColumn: $$GastosTableReferences
                            ._baseIdTable(db)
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

typedef $$GastosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $GastosTable,
      FilaGasto,
      $$GastosTableFilterComposer,
      $$GastosTableOrderingComposer,
      $$GastosTableAnnotationComposer,
      $$GastosTableCreateCompanionBuilder,
      $$GastosTableUpdateCompanionBuilder,
      (FilaGasto, $$GastosTableReferences),
      FilaGasto,
      PrefetchHooks Function({bool baseId})
    >;
typedef $$TicketAprendidoTableCreateCompanionBuilder =
    TicketAprendidoCompanion Function({
      required String clave,
      required DestinoLinea destino,
      required CategoriaGasto categoria,
      Value<int> rowid,
    });
typedef $$TicketAprendidoTableUpdateCompanionBuilder =
    TicketAprendidoCompanion Function({
      Value<String> clave,
      Value<DestinoLinea> destino,
      Value<CategoriaGasto> categoria,
      Value<int> rowid,
    });

class $$TicketAprendidoTableFilterComposer
    extends Composer<_$BaseDatos, $TicketAprendidoTable> {
  $$TicketAprendidoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DestinoLinea, DestinoLinea, String>
  get destino => $composableBuilder(
    column: $table.destino,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<CategoriaGasto, CategoriaGasto, String>
  get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$TicketAprendidoTableOrderingComposer
    extends Composer<_$BaseDatos, $TicketAprendidoTable> {
  $$TicketAprendidoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destino => $composableBuilder(
    column: $table.destino,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TicketAprendidoTableAnnotationComposer
    extends Composer<_$BaseDatos, $TicketAprendidoTable> {
  $$TicketAprendidoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DestinoLinea, String> get destino =>
      $composableBuilder(column: $table.destino, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CategoriaGasto, String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);
}

class $$TicketAprendidoTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $TicketAprendidoTable,
          FilaTicketAprendido,
          $$TicketAprendidoTableFilterComposer,
          $$TicketAprendidoTableOrderingComposer,
          $$TicketAprendidoTableAnnotationComposer,
          $$TicketAprendidoTableCreateCompanionBuilder,
          $$TicketAprendidoTableUpdateCompanionBuilder,
          (
            FilaTicketAprendido,
            BaseReferences<
              _$BaseDatos,
              $TicketAprendidoTable,
              FilaTicketAprendido
            >,
          ),
          FilaTicketAprendido,
          PrefetchHooks Function()
        > {
  $$TicketAprendidoTableTableManager(
    _$BaseDatos db,
    $TicketAprendidoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TicketAprendidoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TicketAprendidoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TicketAprendidoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clave = const Value.absent(),
                Value<DestinoLinea> destino = const Value.absent(),
                Value<CategoriaGasto> categoria = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TicketAprendidoCompanion(
                clave: clave,
                destino: destino,
                categoria: categoria,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clave,
                required DestinoLinea destino,
                required CategoriaGasto categoria,
                Value<int> rowid = const Value.absent(),
              }) => TicketAprendidoCompanion.insert(
                clave: clave,
                destino: destino,
                categoria: categoria,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TicketAprendidoTable, FilaTicketAprendido>(
                    table,
                  ),
                  BaseReferences<
                    _$BaseDatos,
                    $TicketAprendidoTable,
                    FilaTicketAprendido
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TicketAprendidoTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $TicketAprendidoTable,
      FilaTicketAprendido,
      $$TicketAprendidoTableFilterComposer,
      $$TicketAprendidoTableOrderingComposer,
      $$TicketAprendidoTableAnnotationComposer,
      $$TicketAprendidoTableCreateCompanionBuilder,
      $$TicketAprendidoTableUpdateCompanionBuilder,
      (
        FilaTicketAprendido,
        BaseReferences<_$BaseDatos, $TicketAprendidoTable, FilaTicketAprendido>,
      ),
      FilaTicketAprendido,
      PrefetchHooks Function()
    >;
typedef $$ListaCompraTableCreateCompanionBuilder =
    ListaCompraCompanion Function({
      Value<int> id,
      required String texto,
      required CategoriaGasto seccion,
      required OrigenLista origen,
      Value<bool> comprado,
      Value<int?> baseId,
    });
typedef $$ListaCompraTableUpdateCompanionBuilder =
    ListaCompraCompanion Function({
      Value<int> id,
      Value<String> texto,
      Value<CategoriaGasto> seccion,
      Value<OrigenLista> origen,
      Value<bool> comprado,
      Value<int?> baseId,
    });

final class $$ListaCompraTableReferences
    extends BaseReferences<_$BaseDatos, $ListaCompraTable, FilaListaCompra> {
  $$ListaCompraTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IngredientesBaseTable _baseIdTable(_$BaseDatos db) => db
      .ingredientesBase
      .createAlias('lista_compra__base_id__ingredientes_base__id');

  $$IngredientesBaseTableProcessedTableManager? get baseId {
    final $_column = $_itemColumn<int>('base_id');
    if ($_column == null) return null;
    final manager = $$IngredientesBaseTableTableManager(
      $_db,
      $_db.ingredientesBase,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_baseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ListaCompraTableFilterComposer
    extends Composer<_$BaseDatos, $ListaCompraTable> {
  $$ListaCompraTableFilterComposer({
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

  ColumnFilters<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CategoriaGasto, CategoriaGasto, String>
  get seccion => $composableBuilder(
    column: $table.seccion,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<OrigenLista, OrigenLista, String> get origen =>
      $composableBuilder(
        column: $table.origen,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get comprado => $composableBuilder(
    column: $table.comprado,
    builder: (column) => ColumnFilters(column),
  );

  $$IngredientesBaseTableFilterComposer get baseId {
    final $$IngredientesBaseTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableFilterComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListaCompraTableOrderingComposer
    extends Composer<_$BaseDatos, $ListaCompraTable> {
  $$ListaCompraTableOrderingComposer({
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

  ColumnOrderings<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seccion => $composableBuilder(
    column: $table.seccion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get comprado => $composableBuilder(
    column: $table.comprado,
    builder: (column) => ColumnOrderings(column),
  );

  $$IngredientesBaseTableOrderingComposer get baseId {
    final $$IngredientesBaseTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableOrderingComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListaCompraTableAnnotationComposer
    extends Composer<_$BaseDatos, $ListaCompraTable> {
  $$ListaCompraTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get texto =>
      $composableBuilder(column: $table.texto, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CategoriaGasto, String> get seccion =>
      $composableBuilder(column: $table.seccion, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OrigenLista, String> get origen =>
      $composableBuilder(column: $table.origen, builder: (column) => column);

  GeneratedColumn<bool> get comprado =>
      $composableBuilder(column: $table.comprado, builder: (column) => column);

  $$IngredientesBaseTableAnnotationComposer get baseId {
    final $$IngredientesBaseTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListaCompraTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ListaCompraTable,
          FilaListaCompra,
          $$ListaCompraTableFilterComposer,
          $$ListaCompraTableOrderingComposer,
          $$ListaCompraTableAnnotationComposer,
          $$ListaCompraTableCreateCompanionBuilder,
          $$ListaCompraTableUpdateCompanionBuilder,
          (FilaListaCompra, $$ListaCompraTableReferences),
          FilaListaCompra,
          PrefetchHooks Function({bool baseId})
        > {
  $$ListaCompraTableTableManager(_$BaseDatos db, $ListaCompraTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListaCompraTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListaCompraTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListaCompraTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> texto = const Value.absent(),
                Value<CategoriaGasto> seccion = const Value.absent(),
                Value<OrigenLista> origen = const Value.absent(),
                Value<bool> comprado = const Value.absent(),
                Value<int?> baseId = const Value.absent(),
              }) => ListaCompraCompanion(
                id: id,
                texto: texto,
                seccion: seccion,
                origen: origen,
                comprado: comprado,
                baseId: baseId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String texto,
                required CategoriaGasto seccion,
                required OrigenLista origen,
                Value<bool> comprado = const Value.absent(),
                Value<int?> baseId = const Value.absent(),
              }) => ListaCompraCompanion.insert(
                id: id,
                texto: texto,
                seccion: seccion,
                origen: origen,
                comprado: comprado,
                baseId: baseId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListaCompraTable, FilaListaCompra>(table),
                  $$ListaCompraTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({baseId = false}) {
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
                    if (baseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.baseId,
                        referencedTable: $$ListaCompraTableReferences
                            ._baseIdTable(db),
                        referencedColumn: $$ListaCompraTableReferences
                            ._baseIdTable(db)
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

typedef $$ListaCompraTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ListaCompraTable,
      FilaListaCompra,
      $$ListaCompraTableFilterComposer,
      $$ListaCompraTableOrderingComposer,
      $$ListaCompraTableAnnotationComposer,
      $$ListaCompraTableCreateCompanionBuilder,
      $$ListaCompraTableUpdateCompanionBuilder,
      (FilaListaCompra, $$ListaCompraTableReferences),
      FilaListaCompra,
      PrefetchHooks Function({bool baseId})
    >;
typedef $$ComidasTableCreateCompanionBuilder = ComidasCompanion Function({
  Value<int> id,
  required String fecha,
  required Momento momento,
  required int recetaId,
  required String registradaEn,
});
typedef $$ComidasTableUpdateCompanionBuilder = ComidasCompanion Function({
  Value<int> id,
  Value<String> fecha,
  Value<Momento> momento,
  Value<int> recetaId,
  Value<String> registradaEn,
});

final class $$ComidasTableReferences
    extends BaseReferences<_$BaseDatos, $ComidasTable, FilaComida> {
  $$ComidasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('comidas__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ComidaComensalesTable, List<ComidaComensale>>
  _comidaComensalesRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.comidaComensales,
    aliasName: 'comidas__id__comida_comensales__comida_id',
  );

  $$ComidaComensalesTableProcessedTableManager get comidaComensalesRefs {
    final manager = $$ComidaComensalesTableTableManager(
      $_db,
      $_db.comidaComensales,
    ).filter((f) => f.comidaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _comidaComensalesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ComidasTableFilterComposer
    extends Composer<_$BaseDatos, $ComidasTable> {
  $$ComidasTableFilterComposer({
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

  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Momento, Momento, String> get momento =>
      $composableBuilder(
        column: $table.momento,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get registradaEn => $composableBuilder(
    column: $table.registradaEn,
    builder: (column) => ColumnFilters(column),
  );

  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> comidaComensalesRefs(
    Expression<bool> Function($$ComidaComensalesTableFilterComposer f) f,
  ) {
    final $$ComidaComensalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comidaComensales,
      getReferencedColumn: (t) => t.comidaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComidaComensalesTableFilterComposer(
            $db: $db,
            $table: $db.comidaComensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComidasTableOrderingComposer
    extends Composer<_$BaseDatos, $ComidasTable> {
  $$ComidasTableOrderingComposer({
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

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get momento => $composableBuilder(
    column: $table.momento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registradaEn => $composableBuilder(
    column: $table.registradaEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComidasTableAnnotationComposer
    extends Composer<_$BaseDatos, $ComidasTable> {
  $$ComidasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Momento, String> get momento =>
      $composableBuilder(column: $table.momento, builder: (column) => column);

  GeneratedColumn<String> get registradaEn => $composableBuilder(
    column: $table.registradaEn,
    builder: (column) => column,
  );

  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> comidaComensalesRefs<T extends Object>(
    Expression<T> Function($$ComidaComensalesTableAnnotationComposer a) f,
  ) {
    final $$ComidaComensalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comidaComensales,
      getReferencedColumn: (t) => t.comidaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComidaComensalesTableAnnotationComposer(
            $db: $db,
            $table: $db.comidaComensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComidasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ComidasTable,
          FilaComida,
          $$ComidasTableFilterComposer,
          $$ComidasTableOrderingComposer,
          $$ComidasTableAnnotationComposer,
          $$ComidasTableCreateCompanionBuilder,
          $$ComidasTableUpdateCompanionBuilder,
          (FilaComida, $$ComidasTableReferences),
          FilaComida,
          PrefetchHooks Function({bool recetaId, bool comidaComensalesRefs})
        > {
  $$ComidasTableTableManager(_$BaseDatos db, $ComidasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComidasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComidasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComidasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fecha = const Value.absent(),
                Value<Momento> momento = const Value.absent(),
                Value<int> recetaId = const Value.absent(),
                Value<String> registradaEn = const Value.absent(),
              }) => ComidasCompanion(
                id: id,
                fecha: fecha,
                momento: momento,
                recetaId: recetaId,
                registradaEn: registradaEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fecha,
                required Momento momento,
                required int recetaId,
                required String registradaEn,
              }) => ComidasCompanion.insert(
                id: id,
                fecha: fecha,
                momento: momento,
                recetaId: recetaId,
                registradaEn: registradaEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComidasTable, FilaComida>(table),
                  $$ComidasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({recetaId = false, comidaComensalesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (comidaComensalesRefs) db.comidaComensales,
                  ],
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
                        if (recetaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.recetaId,
                            referencedTable: $$ComidasTableReferences
                                ._recetaIdTable(db),
                            referencedColumn: $$ComidasTableReferences
                                ._recetaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (comidaComensalesRefs)
                        await $_getPrefetchedDataByColumns<
                          FilaComida,
                          $ComidasTable,
                          ComidaComensale,
                          $ComidaComensalesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComidasTableReferences
                              ._comidaComensalesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComidasTableReferences(
                                db,
                                table,
                                p0,
                              ).comidaComensalesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'comida_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ComidasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ComidasTable,
      FilaComida,
      $$ComidasTableFilterComposer,
      $$ComidasTableOrderingComposer,
      $$ComidasTableAnnotationComposer,
      $$ComidasTableCreateCompanionBuilder,
      $$ComidasTableUpdateCompanionBuilder,
      (FilaComida, $$ComidasTableReferences),
      FilaComida,
      PrefetchHooks Function({bool recetaId, bool comidaComensalesRefs})
    >;
typedef $$ComidaComensalesTableCreateCompanionBuilder =
    ComidaComensalesCompanion Function({
      required int comidaId,
      required int comensalId,
      Value<int> rowid,
    });
typedef $$ComidaComensalesTableUpdateCompanionBuilder =
    ComidaComensalesCompanion Function({
      Value<int> comidaId,
      Value<int> comensalId,
      Value<int> rowid,
    });

final class $$ComidaComensalesTableReferences
    extends
        BaseReferences<_$BaseDatos, $ComidaComensalesTable, ComidaComensale> {
  $$ComidaComensalesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ComidasTable _comidaIdTable(_$BaseDatos db) =>
      db.comidas.createAlias('comida_comensales__comida_id__comidas__id');

  $$ComidasTableProcessedTableManager get comidaId {
    final $_column = $_itemColumn<int>('comida_id')!;

    final manager = $$ComidasTableTableManager(
      $_db,
      $_db.comidas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comidaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ComensalesTable _comensalIdTable(_$BaseDatos db) => db.comensales
      .createAlias('comida_comensales__comensal_id__comensales__id');

  $$ComensalesTableProcessedTableManager get comensalId {
    final $_column = $_itemColumn<int>('comensal_id')!;

    final manager = $$ComensalesTableTableManager(
      $_db,
      $_db.comensales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comensalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ComidaComensalesTableFilterComposer
    extends Composer<_$BaseDatos, $ComidaComensalesTable> {
  $$ComidaComensalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ComidasTableFilterComposer get comidaId {
    final $$ComidasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comidaId,
      referencedTable: $db.comidas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComidasTableFilterComposer(
            $db: $db,
            $table: $db.comidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComensalesTableFilterComposer get comensalId {
    final $$ComensalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableFilterComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComidaComensalesTableOrderingComposer
    extends Composer<_$BaseDatos, $ComidaComensalesTable> {
  $$ComidaComensalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ComidasTableOrderingComposer get comidaId {
    final $$ComidasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comidaId,
      referencedTable: $db.comidas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComidasTableOrderingComposer(
            $db: $db,
            $table: $db.comidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComensalesTableOrderingComposer get comensalId {
    final $$ComensalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableOrderingComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComidaComensalesTableAnnotationComposer
    extends Composer<_$BaseDatos, $ComidaComensalesTable> {
  $$ComidaComensalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ComidasTableAnnotationComposer get comidaId {
    final $$ComidasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comidaId,
      referencedTable: $db.comidas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComidasTableAnnotationComposer(
            $db: $db,
            $table: $db.comidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComensalesTableAnnotationComposer get comensalId {
    final $$ComensalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableAnnotationComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComidaComensalesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ComidaComensalesTable,
          ComidaComensale,
          $$ComidaComensalesTableFilterComposer,
          $$ComidaComensalesTableOrderingComposer,
          $$ComidaComensalesTableAnnotationComposer,
          $$ComidaComensalesTableCreateCompanionBuilder,
          $$ComidaComensalesTableUpdateCompanionBuilder,
          (ComidaComensale, $$ComidaComensalesTableReferences),
          ComidaComensale,
          PrefetchHooks Function({bool comidaId, bool comensalId})
        > {
  $$ComidaComensalesTableTableManager(
    _$BaseDatos db,
    $ComidaComensalesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComidaComensalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComidaComensalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComidaComensalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> comidaId = const Value.absent(),
                Value<int> comensalId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ComidaComensalesCompanion(
                comidaId: comidaId,
                comensalId: comensalId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int comidaId,
                required int comensalId,
                Value<int> rowid = const Value.absent(),
              }) => ComidaComensalesCompanion.insert(
                comidaId: comidaId,
                comensalId: comensalId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComidaComensalesTable, ComidaComensale>(table),
                  $$ComidaComensalesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comidaId = false, comensalId = false}) {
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
                    if (comidaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comidaId,
                        referencedTable: $$ComidaComensalesTableReferences
                            ._comidaIdTable(db),
                        referencedColumn: $$ComidaComensalesTableReferences
                            ._comidaIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (comensalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comensalId,
                        referencedTable: $$ComidaComensalesTableReferences
                            ._comensalIdTable(db),
                        referencedColumn: $$ComidaComensalesTableReferences
                            ._comensalIdTable(db)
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

typedef $$ComidaComensalesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ComidaComensalesTable,
      ComidaComensale,
      $$ComidaComensalesTableFilterComposer,
      $$ComidaComensalesTableOrderingComposer,
      $$ComidaComensalesTableAnnotationComposer,
      $$ComidaComensalesTableCreateCompanionBuilder,
      $$ComidaComensalesTableUpdateCompanionBuilder,
      (ComidaComensale, $$ComidaComensalesTableReferences),
      ComidaComensale,
      PrefetchHooks Function({bool comidaId, bool comensalId})
    >;
typedef $$AjustesTableCreateCompanionBuilder = AjustesCompanion Function({
  required String clave,
  required String valor,
  Value<int> rowid,
});
typedef $$AjustesTableUpdateCompanionBuilder = AjustesCompanion Function({
  Value<String> clave,
  Value<String> valor,
  Value<int> rowid,
});

class $$AjustesTableFilterComposer
    extends Composer<_$BaseDatos, $AjustesTable> {
  $$AjustesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AjustesTableOrderingComposer
    extends Composer<_$BaseDatos, $AjustesTable> {
  $$AjustesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AjustesTableAnnotationComposer
    extends Composer<_$BaseDatos, $AjustesTable> {
  $$AjustesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$AjustesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $AjustesTable,
          Ajuste,
          $$AjustesTableFilterComposer,
          $$AjustesTableOrderingComposer,
          $$AjustesTableAnnotationComposer,
          $$AjustesTableCreateCompanionBuilder,
          $$AjustesTableUpdateCompanionBuilder,
          (Ajuste, BaseReferences<_$BaseDatos, $AjustesTable, Ajuste>),
          Ajuste,
          PrefetchHooks Function()
        > {
  $$AjustesTableTableManager(_$BaseDatos db, $AjustesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<String> valor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AjustesCompanion(clave: clave, valor: valor, rowid: rowid),
          createCompanionCallback:
              ({
                required String clave,
                required String valor,
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion.insert(
                clave: clave,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesTable, Ajuste>(table),
                  BaseReferences<_$BaseDatos, $AjustesTable, Ajuste>(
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

typedef $$AjustesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $AjustesTable,
      Ajuste,
      $$AjustesTableFilterComposer,
      $$AjustesTableOrderingComposer,
      $$AjustesTableAnnotationComposer,
      $$AjustesTableCreateCompanionBuilder,
      $$AjustesTableUpdateCompanionBuilder,
      (Ajuste, BaseReferences<_$BaseDatos, $AjustesTable, Ajuste>),
      Ajuste,
      PrefetchHooks Function()
    >;
typedef $$EtiquetasTableCreateCompanionBuilder = EtiquetasCompanion Function({
  Value<int> id,
  required String nombre,
});
typedef $$EtiquetasTableUpdateCompanionBuilder = EtiquetasCompanion Function({
  Value<int> id,
  Value<String> nombre,
});

final class $$EtiquetasTableReferences
    extends BaseReferences<_$BaseDatos, $EtiquetasTable, FilaEtiqueta> {
  $$EtiquetasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecetaEtiquetasTable, List<RecetaEtiqueta>>
  _recetaEtiquetasRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.recetaEtiquetas,
    aliasName: 'etiquetas__id__receta_etiquetas__etiqueta_id',
  );

  $$RecetaEtiquetasTableProcessedTableManager get recetaEtiquetasRefs {
    final manager = $$RecetaEtiquetasTableTableManager(
      $_db,
      $_db.recetaEtiquetas,
    ).filter((f) => f.etiquetaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recetaEtiquetasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EtiquetasTableFilterComposer
    extends Composer<_$BaseDatos, $EtiquetasTable> {
  $$EtiquetasTableFilterComposer({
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

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recetaEtiquetasRefs(
    Expression<bool> Function($$RecetaEtiquetasTableFilterComposer f) f,
  ) {
    final $$RecetaEtiquetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recetaEtiquetas,
      getReferencedColumn: (t) => t.etiquetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetaEtiquetasTableFilterComposer(
            $db: $db,
            $table: $db.recetaEtiquetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EtiquetasTableOrderingComposer
    extends Composer<_$BaseDatos, $EtiquetasTable> {
  $$EtiquetasTableOrderingComposer({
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

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EtiquetasTableAnnotationComposer
    extends Composer<_$BaseDatos, $EtiquetasTable> {
  $$EtiquetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  Expression<T> recetaEtiquetasRefs<T extends Object>(
    Expression<T> Function($$RecetaEtiquetasTableAnnotationComposer a) f,
  ) {
    final $$RecetaEtiquetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recetaEtiquetas,
      getReferencedColumn: (t) => t.etiquetaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetaEtiquetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetaEtiquetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EtiquetasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $EtiquetasTable,
          FilaEtiqueta,
          $$EtiquetasTableFilterComposer,
          $$EtiquetasTableOrderingComposer,
          $$EtiquetasTableAnnotationComposer,
          $$EtiquetasTableCreateCompanionBuilder,
          $$EtiquetasTableUpdateCompanionBuilder,
          (FilaEtiqueta, $$EtiquetasTableReferences),
          FilaEtiqueta,
          PrefetchHooks Function({bool recetaEtiquetasRefs})
        > {
  $$EtiquetasTableTableManager(_$BaseDatos db, $EtiquetasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EtiquetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EtiquetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EtiquetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nombre = const Value.absent(),
          }) => EtiquetasCompanion(id: id, nombre: nombre),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nombre,
          }) => EtiquetasCompanion.insert(id: id, nombre: nombre),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EtiquetasTable, FilaEtiqueta>(table),
                  $$EtiquetasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recetaEtiquetasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (recetaEtiquetasRefs) db.recetaEtiquetas,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recetaEtiquetasRefs)
                    await $_getPrefetchedDataByColumns<
                      FilaEtiqueta,
                      $EtiquetasTable,
                      RecetaEtiqueta,
                      $RecetaEtiquetasTable
                    >(
                      currentTable: table,
                      referencedTable: $$EtiquetasTableReferences
                          ._recetaEtiquetasRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EtiquetasTableReferences(
                            db,
                            table,
                            p0,
                          ).recetaEtiquetasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'etiqueta_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EtiquetasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $EtiquetasTable,
      FilaEtiqueta,
      $$EtiquetasTableFilterComposer,
      $$EtiquetasTableOrderingComposer,
      $$EtiquetasTableAnnotationComposer,
      $$EtiquetasTableCreateCompanionBuilder,
      $$EtiquetasTableUpdateCompanionBuilder,
      (FilaEtiqueta, $$EtiquetasTableReferences),
      FilaEtiqueta,
      PrefetchHooks Function({bool recetaEtiquetasRefs})
    >;
typedef $$RecetaEtiquetasTableCreateCompanionBuilder =
    RecetaEtiquetasCompanion Function({
      required int recetaId,
      required int etiquetaId,
      Value<int> rowid,
    });
typedef $$RecetaEtiquetasTableUpdateCompanionBuilder =
    RecetaEtiquetasCompanion Function({
      Value<int> recetaId,
      Value<int> etiquetaId,
      Value<int> rowid,
    });

final class $$RecetaEtiquetasTableReferences
    extends BaseReferences<_$BaseDatos, $RecetaEtiquetasTable, RecetaEtiqueta> {
  $$RecetaEtiquetasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('receta_etiquetas__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EtiquetasTable _etiquetaIdTable(_$BaseDatos db) =>
      db.etiquetas.createAlias('receta_etiquetas__etiqueta_id__etiquetas__id');

  $$EtiquetasTableProcessedTableManager get etiquetaId {
    final $_column = $_itemColumn<int>('etiqueta_id')!;

    final manager = $$EtiquetasTableTableManager(
      $_db,
      $_db.etiquetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_etiquetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecetaEtiquetasTableFilterComposer
    extends Composer<_$BaseDatos, $RecetaEtiquetasTable> {
  $$RecetaEtiquetasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EtiquetasTableFilterComposer get etiquetaId {
    final $$EtiquetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.etiquetaId,
      referencedTable: $db.etiquetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtiquetasTableFilterComposer(
            $db: $db,
            $table: $db.etiquetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecetaEtiquetasTableOrderingComposer
    extends Composer<_$BaseDatos, $RecetaEtiquetasTable> {
  $$RecetaEtiquetasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EtiquetasTableOrderingComposer get etiquetaId {
    final $$EtiquetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.etiquetaId,
      referencedTable: $db.etiquetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtiquetasTableOrderingComposer(
            $db: $db,
            $table: $db.etiquetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecetaEtiquetasTableAnnotationComposer
    extends Composer<_$BaseDatos, $RecetaEtiquetasTable> {
  $$RecetaEtiquetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EtiquetasTableAnnotationComposer get etiquetaId {
    final $$EtiquetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.etiquetaId,
      referencedTable: $db.etiquetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtiquetasTableAnnotationComposer(
            $db: $db,
            $table: $db.etiquetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecetaEtiquetasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $RecetaEtiquetasTable,
          RecetaEtiqueta,
          $$RecetaEtiquetasTableFilterComposer,
          $$RecetaEtiquetasTableOrderingComposer,
          $$RecetaEtiquetasTableAnnotationComposer,
          $$RecetaEtiquetasTableCreateCompanionBuilder,
          $$RecetaEtiquetasTableUpdateCompanionBuilder,
          (RecetaEtiqueta, $$RecetaEtiquetasTableReferences),
          RecetaEtiqueta,
          PrefetchHooks Function({bool recetaId, bool etiquetaId})
        > {
  $$RecetaEtiquetasTableTableManager(
    _$BaseDatos db,
    $RecetaEtiquetasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecetaEtiquetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecetaEtiquetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecetaEtiquetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> recetaId = const Value.absent(),
                Value<int> etiquetaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecetaEtiquetasCompanion(
                recetaId: recetaId,
                etiquetaId: etiquetaId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int recetaId,
                required int etiquetaId,
                Value<int> rowid = const Value.absent(),
              }) => RecetaEtiquetasCompanion.insert(
                recetaId: recetaId,
                etiquetaId: etiquetaId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecetaEtiquetasTable, RecetaEtiqueta>(table),
                  $$RecetaEtiquetasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recetaId = false, etiquetaId = false}) {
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
                    if (recetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recetaId,
                        referencedTable: $$RecetaEtiquetasTableReferences
                            ._recetaIdTable(db),
                        referencedColumn: $$RecetaEtiquetasTableReferences
                            ._recetaIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (etiquetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.etiquetaId,
                        referencedTable: $$RecetaEtiquetasTableReferences
                            ._etiquetaIdTable(db),
                        referencedColumn: $$RecetaEtiquetasTableReferences
                            ._etiquetaIdTable(db)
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

typedef $$RecetaEtiquetasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $RecetaEtiquetasTable,
      RecetaEtiqueta,
      $$RecetaEtiquetasTableFilterComposer,
      $$RecetaEtiquetasTableOrderingComposer,
      $$RecetaEtiquetasTableAnnotationComposer,
      $$RecetaEtiquetasTableCreateCompanionBuilder,
      $$RecetaEtiquetasTableUpdateCompanionBuilder,
      (RecetaEtiqueta, $$RecetaEtiquetasTableReferences),
      RecetaEtiqueta,
      PrefetchHooks Function({bool recetaId, bool etiquetaId})
    >;
typedef $$DespensaTableCreateCompanionBuilder = DespensaCompanion Function({
  Value<int> baseId,
  required EstadoDespensa estado,
  required String fecha,
  required FuenteDespensa fuente,
  required double confianza,
});
typedef $$DespensaTableUpdateCompanionBuilder = DespensaCompanion Function({
  Value<int> baseId,
  Value<EstadoDespensa> estado,
  Value<String> fecha,
  Value<FuenteDespensa> fuente,
  Value<double> confianza,
});

final class $$DespensaTableReferences
    extends BaseReferences<_$BaseDatos, $DespensaTable, FilaDespensa> {
  $$DespensaTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IngredientesBaseTable _baseIdTable(_$BaseDatos db) => db
      .ingredientesBase
      .createAlias('despensa__base_id__ingredientes_base__id');

  $$IngredientesBaseTableProcessedTableManager get baseId {
    final $_column = $_itemColumn<int>('base_id')!;

    final manager = $$IngredientesBaseTableTableManager(
      $_db,
      $_db.ingredientesBase,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_baseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DespensaTableFilterComposer
    extends Composer<_$BaseDatos, $DespensaTable> {
  $$DespensaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<EstadoDespensa, EstadoDespensa, String>
  get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FuenteDespensa, FuenteDespensa, String>
  get fuente => $composableBuilder(
    column: $table.fuente,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get confianza => $composableBuilder(
    column: $table.confianza,
    builder: (column) => ColumnFilters(column),
  );

  $$IngredientesBaseTableFilterComposer get baseId {
    final $$IngredientesBaseTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableFilterComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DespensaTableOrderingComposer
    extends Composer<_$BaseDatos, $DespensaTable> {
  $$DespensaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuente => $composableBuilder(
    column: $table.fuente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confianza => $composableBuilder(
    column: $table.confianza,
    builder: (column) => ColumnOrderings(column),
  );

  $$IngredientesBaseTableOrderingComposer get baseId {
    final $$IngredientesBaseTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableOrderingComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DespensaTableAnnotationComposer
    extends Composer<_$BaseDatos, $DespensaTable> {
  $$DespensaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<EstadoDespensa, String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FuenteDespensa, String> get fuente =>
      $composableBuilder(column: $table.fuente, builder: (column) => column);

  GeneratedColumn<double> get confianza =>
      $composableBuilder(column: $table.confianza, builder: (column) => column);

  $$IngredientesBaseTableAnnotationComposer get baseId {
    final $$IngredientesBaseTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseId,
      referencedTable: $db.ingredientesBase,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientesBaseTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredientesBase,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DespensaTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $DespensaTable,
          FilaDespensa,
          $$DespensaTableFilterComposer,
          $$DespensaTableOrderingComposer,
          $$DespensaTableAnnotationComposer,
          $$DespensaTableCreateCompanionBuilder,
          $$DespensaTableUpdateCompanionBuilder,
          (FilaDespensa, $$DespensaTableReferences),
          FilaDespensa,
          PrefetchHooks Function({bool baseId})
        > {
  $$DespensaTableTableManager(_$BaseDatos db, $DespensaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DespensaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DespensaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DespensaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> baseId = const Value.absent(),
                Value<EstadoDespensa> estado = const Value.absent(),
                Value<String> fecha = const Value.absent(),
                Value<FuenteDespensa> fuente = const Value.absent(),
                Value<double> confianza = const Value.absent(),
              }) => DespensaCompanion(
                baseId: baseId,
                estado: estado,
                fecha: fecha,
                fuente: fuente,
                confianza: confianza,
              ),
          createCompanionCallback:
              ({
                Value<int> baseId = const Value.absent(),
                required EstadoDespensa estado,
                required String fecha,
                required FuenteDespensa fuente,
                required double confianza,
              }) => DespensaCompanion.insert(
                baseId: baseId,
                estado: estado,
                fecha: fecha,
                fuente: fuente,
                confianza: confianza,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DespensaTable, FilaDespensa>(table),
                  $$DespensaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({baseId = false}) {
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
                    if (baseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.baseId,
                        referencedTable: $$DespensaTableReferences._baseIdTable(
                          db,
                        ),
                        referencedColumn: $$DespensaTableReferences
                            ._baseIdTable(db)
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

typedef $$DespensaTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $DespensaTable,
      FilaDespensa,
      $$DespensaTableFilterComposer,
      $$DespensaTableOrderingComposer,
      $$DespensaTableAnnotationComposer,
      $$DespensaTableCreateCompanionBuilder,
      $$DespensaTableUpdateCompanionBuilder,
      (FilaDespensa, $$DespensaTableReferences),
      FilaDespensa,
      PrefetchHooks Function({bool baseId})
    >;
typedef $$SenalesTableCreateCompanionBuilder = SenalesCompanion Function({
  Value<int> id,
  required int comensalId,
  required int recetaId,
  required TipoSenal tipo,
  required String fecha,
});
typedef $$SenalesTableUpdateCompanionBuilder = SenalesCompanion Function({
  Value<int> id,
  Value<int> comensalId,
  Value<int> recetaId,
  Value<TipoSenal> tipo,
  Value<String> fecha,
});

final class $$SenalesTableReferences
    extends BaseReferences<_$BaseDatos, $SenalesTable, FilaSenal> {
  $$SenalesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComensalesTable _comensalIdTable(_$BaseDatos db) =>
      db.comensales.createAlias('senales__comensal_id__comensales__id');

  $$ComensalesTableProcessedTableManager get comensalId {
    final $_column = $_itemColumn<int>('comensal_id')!;

    final manager = $$ComensalesTableTableManager(
      $_db,
      $_db.comensales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_comensalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('senales__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SenalesTableFilterComposer
    extends Composer<_$BaseDatos, $SenalesTable> {
  $$SenalesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<TipoSenal, TipoSenal, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  $$ComensalesTableFilterComposer get comensalId {
    final $$ComensalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableFilterComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SenalesTableOrderingComposer
    extends Composer<_$BaseDatos, $SenalesTable> {
  $$SenalesTableOrderingComposer({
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

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComensalesTableOrderingComposer get comensalId {
    final $$ComensalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableOrderingComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SenalesTableAnnotationComposer
    extends Composer<_$BaseDatos, $SenalesTable> {
  $$SenalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoSenal, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  $$ComensalesTableAnnotationComposer get comensalId {
    final $$ComensalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.comensalId,
      referencedTable: $db.comensales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComensalesTableAnnotationComposer(
            $db: $db,
            $table: $db.comensales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SenalesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $SenalesTable,
          FilaSenal,
          $$SenalesTableFilterComposer,
          $$SenalesTableOrderingComposer,
          $$SenalesTableAnnotationComposer,
          $$SenalesTableCreateCompanionBuilder,
          $$SenalesTableUpdateCompanionBuilder,
          (FilaSenal, $$SenalesTableReferences),
          FilaSenal,
          PrefetchHooks Function({bool comensalId, bool recetaId})
        > {
  $$SenalesTableTableManager(_$BaseDatos db, $SenalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SenalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SenalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SenalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> comensalId = const Value.absent(),
                Value<int> recetaId = const Value.absent(),
                Value<TipoSenal> tipo = const Value.absent(),
                Value<String> fecha = const Value.absent(),
              }) => SenalesCompanion(
                id: id,
                comensalId: comensalId,
                recetaId: recetaId,
                tipo: tipo,
                fecha: fecha,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int comensalId,
                required int recetaId,
                required TipoSenal tipo,
                required String fecha,
              }) => SenalesCompanion.insert(
                id: id,
                comensalId: comensalId,
                recetaId: recetaId,
                tipo: tipo,
                fecha: fecha,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SenalesTable, FilaSenal>(table),
                  $$SenalesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comensalId = false, recetaId = false}) {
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
                    if (comensalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.comensalId,
                        referencedTable: $$SenalesTableReferences
                            ._comensalIdTable(db),
                        referencedColumn: $$SenalesTableReferences
                            ._comensalIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (recetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recetaId,
                        referencedTable: $$SenalesTableReferences
                            ._recetaIdTable(db),
                        referencedColumn: $$SenalesTableReferences
                            ._recetaIdTable(db)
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

typedef $$SenalesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $SenalesTable,
      FilaSenal,
      $$SenalesTableFilterComposer,
      $$SenalesTableOrderingComposer,
      $$SenalesTableAnnotationComposer,
      $$SenalesTableCreateCompanionBuilder,
      $$SenalesTableUpdateCompanionBuilder,
      (FilaSenal, $$SenalesTableReferences),
      FilaSenal,
      PrefetchHooks Function({bool comensalId, bool recetaId})
    >;
typedef $$PropuestasMostradasTableCreateCompanionBuilder =
    PropuestasMostradasCompanion Function({
      Value<int> id,
      required String dia,
      required Momento momento,
      required int recetaId,
      required int posicion,
      Value<int> ronda,
      Value<bool> paraProbar,
      Value<double> cansancio,
      Value<bool> elegida,
    });
typedef $$PropuestasMostradasTableUpdateCompanionBuilder =
    PropuestasMostradasCompanion Function({
      Value<int> id,
      Value<String> dia,
      Value<Momento> momento,
      Value<int> recetaId,
      Value<int> posicion,
      Value<int> ronda,
      Value<bool> paraProbar,
      Value<double> cansancio,
      Value<bool> elegida,
    });

final class $$PropuestasMostradasTableReferences
    extends
        BaseReferences<_$BaseDatos, $PropuestasMostradasTable, FilaMostrada> {
  $$PropuestasMostradasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecetasTable _recetaIdTable(_$BaseDatos db) =>
      db.recetas.createAlias('propuestas_mostradas__receta_id__recetas__id');

  $$RecetasTableProcessedTableManager get recetaId {
    final $_column = $_itemColumn<int>('receta_id')!;

    final manager = $$RecetasTableTableManager(
      $_db,
      $_db.recetas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PropuestasMostradasTableFilterComposer
    extends Composer<_$BaseDatos, $PropuestasMostradasTable> {
  $$PropuestasMostradasTableFilterComposer({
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

  ColumnFilters<String> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Momento, Momento, String> get momento =>
      $composableBuilder(
        column: $table.momento,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get posicion => $composableBuilder(
    column: $table.posicion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ronda => $composableBuilder(
    column: $table.ronda,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get paraProbar => $composableBuilder(
    column: $table.paraProbar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cansancio => $composableBuilder(
    column: $table.cansancio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get elegida => $composableBuilder(
    column: $table.elegida,
    builder: (column) => ColumnFilters(column),
  );

  $$RecetasTableFilterComposer get recetaId {
    final $$RecetasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableFilterComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PropuestasMostradasTableOrderingComposer
    extends Composer<_$BaseDatos, $PropuestasMostradasTable> {
  $$PropuestasMostradasTableOrderingComposer({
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

  ColumnOrderings<String> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get momento => $composableBuilder(
    column: $table.momento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get posicion => $composableBuilder(
    column: $table.posicion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ronda => $composableBuilder(
    column: $table.ronda,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get paraProbar => $composableBuilder(
    column: $table.paraProbar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cansancio => $composableBuilder(
    column: $table.cansancio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get elegida => $composableBuilder(
    column: $table.elegida,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecetasTableOrderingComposer get recetaId {
    final $$RecetasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableOrderingComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PropuestasMostradasTableAnnotationComposer
    extends Composer<_$BaseDatos, $PropuestasMostradasTable> {
  $$PropuestasMostradasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dia =>
      $composableBuilder(column: $table.dia, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Momento, String> get momento =>
      $composableBuilder(column: $table.momento, builder: (column) => column);

  GeneratedColumn<int> get posicion =>
      $composableBuilder(column: $table.posicion, builder: (column) => column);

  GeneratedColumn<int> get ronda =>
      $composableBuilder(column: $table.ronda, builder: (column) => column);

  GeneratedColumn<bool> get paraProbar => $composableBuilder(
    column: $table.paraProbar,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cansancio =>
      $composableBuilder(column: $table.cansancio, builder: (column) => column);

  GeneratedColumn<bool> get elegida =>
      $composableBuilder(column: $table.elegida, builder: (column) => column);

  $$RecetasTableAnnotationComposer get recetaId {
    final $$RecetasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recetaId,
      referencedTable: $db.recetas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecetasTableAnnotationComposer(
            $db: $db,
            $table: $db.recetas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PropuestasMostradasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $PropuestasMostradasTable,
          FilaMostrada,
          $$PropuestasMostradasTableFilterComposer,
          $$PropuestasMostradasTableOrderingComposer,
          $$PropuestasMostradasTableAnnotationComposer,
          $$PropuestasMostradasTableCreateCompanionBuilder,
          $$PropuestasMostradasTableUpdateCompanionBuilder,
          (FilaMostrada, $$PropuestasMostradasTableReferences),
          FilaMostrada,
          PrefetchHooks Function({bool recetaId})
        > {
  $$PropuestasMostradasTableTableManager(
    _$BaseDatos db,
    $PropuestasMostradasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PropuestasMostradasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PropuestasMostradasTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PropuestasMostradasTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> dia = const Value.absent(),
                Value<Momento> momento = const Value.absent(),
                Value<int> recetaId = const Value.absent(),
                Value<int> posicion = const Value.absent(),
                Value<int> ronda = const Value.absent(),
                Value<bool> paraProbar = const Value.absent(),
                Value<double> cansancio = const Value.absent(),
                Value<bool> elegida = const Value.absent(),
              }) => PropuestasMostradasCompanion(
                id: id,
                dia: dia,
                momento: momento,
                recetaId: recetaId,
                posicion: posicion,
                ronda: ronda,
                paraProbar: paraProbar,
                cansancio: cansancio,
                elegida: elegida,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String dia,
                required Momento momento,
                required int recetaId,
                required int posicion,
                Value<int> ronda = const Value.absent(),
                Value<bool> paraProbar = const Value.absent(),
                Value<double> cansancio = const Value.absent(),
                Value<bool> elegida = const Value.absent(),
              }) => PropuestasMostradasCompanion.insert(
                id: id,
                dia: dia,
                momento: momento,
                recetaId: recetaId,
                posicion: posicion,
                ronda: ronda,
                paraProbar: paraProbar,
                cansancio: cansancio,
                elegida: elegida,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PropuestasMostradasTable, FilaMostrada>(table),
                  $$PropuestasMostradasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recetaId = false}) {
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
                    if (recetaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recetaId,
                        referencedTable: $$PropuestasMostradasTableReferences
                            ._recetaIdTable(db),
                        referencedColumn: $$PropuestasMostradasTableReferences
                            ._recetaIdTable(db)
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

typedef $$PropuestasMostradasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $PropuestasMostradasTable,
      FilaMostrada,
      $$PropuestasMostradasTableFilterComposer,
      $$PropuestasMostradasTableOrderingComposer,
      $$PropuestasMostradasTableAnnotationComposer,
      $$PropuestasMostradasTableCreateCompanionBuilder,
      $$PropuestasMostradasTableUpdateCompanionBuilder,
      (FilaMostrada, $$PropuestasMostradasTableReferences),
      FilaMostrada,
      PrefetchHooks Function({bool recetaId})
    >;

class $BaseDatosManager {
  final _$BaseDatos _db;
  $BaseDatosManager(this._db);
  $$ComensalesTableTableManager get comensales =>
      $$ComensalesTableTableManager(_db, _db.comensales);
  $$ComensalAlergenosTableTableManager get comensalAlergenos =>
      $$ComensalAlergenosTableTableManager(_db, _db.comensalAlergenos);
  $$DietasTableTableManager get dietas =>
      $$DietasTableTableManager(_db, _db.dietas);
  $$DiasEspecialesTableTableManager get diasEspeciales =>
      $$DiasEspecialesTableTableManager(_db, _db.diasEspeciales);
  $$RecetasTableTableManager get recetas =>
      $$RecetasTableTableManager(_db, _db.recetas);
  $$RecetaAlergenosTableTableManager get recetaAlergenos =>
      $$RecetaAlergenosTableTableManager(_db, _db.recetaAlergenos);
  $$RecetaDietasTableTableManager get recetaDietas =>
      $$RecetaDietasTableTableManager(_db, _db.recetaDietas);
  $$IngredientesBaseTableTableManager get ingredientesBase =>
      $$IngredientesBaseTableTableManager(_db, _db.ingredientesBase);
  $$IngredientesTableTableManager get ingredientes =>
      $$IngredientesTableTableManager(_db, _db.ingredientes);
  $$PasosTableTableManager get pasos =>
      $$PasosTableTableManager(_db, _db.pasos);
  $$GustosRecetaTableTableManager get gustosReceta =>
      $$GustosRecetaTableTableManager(_db, _db.gustosReceta);
  $$GustosIngredienteTableTableManager get gustosIngrediente =>
      $$GustosIngredienteTableTableManager(_db, _db.gustosIngrediente);
  $$RestosTableTableManager get restos =>
      $$RestosTableTableManager(_db, _db.restos);
  $$SobrasTableTableManager get sobras =>
      $$SobrasTableTableManager(_db, _db.sobras);
  $$GastosTableTableManager get gastos =>
      $$GastosTableTableManager(_db, _db.gastos);
  $$TicketAprendidoTableTableManager get ticketAprendido =>
      $$TicketAprendidoTableTableManager(_db, _db.ticketAprendido);
  $$ListaCompraTableTableManager get listaCompra =>
      $$ListaCompraTableTableManager(_db, _db.listaCompra);
  $$ComidasTableTableManager get comidas =>
      $$ComidasTableTableManager(_db, _db.comidas);
  $$ComidaComensalesTableTableManager get comidaComensales =>
      $$ComidaComensalesTableTableManager(_db, _db.comidaComensales);
  $$AjustesTableTableManager get ajustes =>
      $$AjustesTableTableManager(_db, _db.ajustes);
  $$EtiquetasTableTableManager get etiquetas =>
      $$EtiquetasTableTableManager(_db, _db.etiquetas);
  $$RecetaEtiquetasTableTableManager get recetaEtiquetas =>
      $$RecetaEtiquetasTableTableManager(_db, _db.recetaEtiquetas);
  $$DespensaTableTableManager get despensa =>
      $$DespensaTableTableManager(_db, _db.despensa);
  $$SenalesTableTableManager get senales =>
      $$SenalesTableTableManager(_db, _db.senales);
  $$PropuestasMostradasTableTableManager get propuestasMostradas =>
      $$PropuestasMostradasTableTableManager(_db, _db.propuestasMostradas);
}
