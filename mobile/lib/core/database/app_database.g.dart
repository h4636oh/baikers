// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedRoutesTable extends CachedRoutes
    with TableInfo<$CachedRoutesTable, CachedRoute> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedRoutesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _sessionIdMeta =
      const VerificationMeta('sessionId');
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
      'session_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _polylineMeta =
      const VerificationMeta('polyline');
  @override
  late final GeneratedColumn<String> polyline = GeneratedColumn<String>(
      'polyline', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _maneuversJsonMeta =
      const VerificationMeta('maneuversJson');
  @override
  late final GeneratedColumn<String> maneuversJson = GeneratedColumn<String>(
      'maneuvers_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _boundingBoxJsonMeta =
      const VerificationMeta('boundingBoxJson');
  @override
  late final GeneratedColumn<String> boundingBoxJson = GeneratedColumn<String>(
      'bounding_box_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cachedAtMeta =
      const VerificationMeta('cachedAt');
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
      'cached_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, sessionId, polyline, maneuversJson, boundingBoxJson, cachedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_routes';
  @override
  VerificationContext validateIntegrity(Insertable<CachedRoute> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(_sessionIdMeta,
          sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta));
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('polyline')) {
      context.handle(_polylineMeta,
          polyline.isAcceptableOrUnknown(data['polyline']!, _polylineMeta));
    } else if (isInserting) {
      context.missing(_polylineMeta);
    }
    if (data.containsKey('maneuvers_json')) {
      context.handle(
          _maneuversJsonMeta,
          maneuversJson.isAcceptableOrUnknown(
              data['maneuvers_json']!, _maneuversJsonMeta));
    } else if (isInserting) {
      context.missing(_maneuversJsonMeta);
    }
    if (data.containsKey('bounding_box_json')) {
      context.handle(
          _boundingBoxJsonMeta,
          boundingBoxJson.isAcceptableOrUnknown(
              data['bounding_box_json']!, _boundingBoxJsonMeta));
    } else if (isInserting) {
      context.missing(_boundingBoxJsonMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(_cachedAtMeta,
          cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedRoute map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedRoute(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      sessionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}session_id'])!,
      polyline: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}polyline'])!,
      maneuversJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}maneuvers_json'])!,
      boundingBoxJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}bounding_box_json'])!,
      cachedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cached_at'])!,
    );
  }

  @override
  $CachedRoutesTable createAlias(String alias) {
    return $CachedRoutesTable(attachedDatabase, alias);
  }
}

class CachedRoute extends DataClass implements Insertable<CachedRoute> {
  final int id;
  final String sessionId;
  final String polyline;
  final String maneuversJson;
  final String boundingBoxJson;
  final DateTime cachedAt;
  const CachedRoute(
      {required this.id,
      required this.sessionId,
      required this.polyline,
      required this.maneuversJson,
      required this.boundingBoxJson,
      required this.cachedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['polyline'] = Variable<String>(polyline);
    map['maneuvers_json'] = Variable<String>(maneuversJson);
    map['bounding_box_json'] = Variable<String>(boundingBoxJson);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedRoutesCompanion toCompanion(bool nullToAbsent) {
    return CachedRoutesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      polyline: Value(polyline),
      maneuversJson: Value(maneuversJson),
      boundingBoxJson: Value(boundingBoxJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedRoute.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedRoute(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      polyline: serializer.fromJson<String>(json['polyline']),
      maneuversJson: serializer.fromJson<String>(json['maneuversJson']),
      boundingBoxJson: serializer.fromJson<String>(json['boundingBoxJson']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'polyline': serializer.toJson<String>(polyline),
      'maneuversJson': serializer.toJson<String>(maneuversJson),
      'boundingBoxJson': serializer.toJson<String>(boundingBoxJson),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedRoute copyWith(
          {int? id,
          String? sessionId,
          String? polyline,
          String? maneuversJson,
          String? boundingBoxJson,
          DateTime? cachedAt}) =>
      CachedRoute(
        id: id ?? this.id,
        sessionId: sessionId ?? this.sessionId,
        polyline: polyline ?? this.polyline,
        maneuversJson: maneuversJson ?? this.maneuversJson,
        boundingBoxJson: boundingBoxJson ?? this.boundingBoxJson,
        cachedAt: cachedAt ?? this.cachedAt,
      );
  CachedRoute copyWithCompanion(CachedRoutesCompanion data) {
    return CachedRoute(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      polyline: data.polyline.present ? data.polyline.value : this.polyline,
      maneuversJson: data.maneuversJson.present
          ? data.maneuversJson.value
          : this.maneuversJson,
      boundingBoxJson: data.boundingBoxJson.present
          ? data.boundingBoxJson.value
          : this.boundingBoxJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedRoute(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('polyline: $polyline, ')
          ..write('maneuversJson: $maneuversJson, ')
          ..write('boundingBoxJson: $boundingBoxJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, sessionId, polyline, maneuversJson, boundingBoxJson, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedRoute &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.polyline == this.polyline &&
          other.maneuversJson == this.maneuversJson &&
          other.boundingBoxJson == this.boundingBoxJson &&
          other.cachedAt == this.cachedAt);
}

class CachedRoutesCompanion extends UpdateCompanion<CachedRoute> {
  final Value<int> id;
  final Value<String> sessionId;
  final Value<String> polyline;
  final Value<String> maneuversJson;
  final Value<String> boundingBoxJson;
  final Value<DateTime> cachedAt;
  const CachedRoutesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.polyline = const Value.absent(),
    this.maneuversJson = const Value.absent(),
    this.boundingBoxJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
  });
  CachedRoutesCompanion.insert({
    this.id = const Value.absent(),
    required String sessionId,
    required String polyline,
    required String maneuversJson,
    required String boundingBoxJson,
    this.cachedAt = const Value.absent(),
  })  : sessionId = Value(sessionId),
        polyline = Value(polyline),
        maneuversJson = Value(maneuversJson),
        boundingBoxJson = Value(boundingBoxJson);
  static Insertable<CachedRoute> custom({
    Expression<int>? id,
    Expression<String>? sessionId,
    Expression<String>? polyline,
    Expression<String>? maneuversJson,
    Expression<String>? boundingBoxJson,
    Expression<DateTime>? cachedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (polyline != null) 'polyline': polyline,
      if (maneuversJson != null) 'maneuvers_json': maneuversJson,
      if (boundingBoxJson != null) 'bounding_box_json': boundingBoxJson,
      if (cachedAt != null) 'cached_at': cachedAt,
    });
  }

  CachedRoutesCompanion copyWith(
      {Value<int>? id,
      Value<String>? sessionId,
      Value<String>? polyline,
      Value<String>? maneuversJson,
      Value<String>? boundingBoxJson,
      Value<DateTime>? cachedAt}) {
    return CachedRoutesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      polyline: polyline ?? this.polyline,
      maneuversJson: maneuversJson ?? this.maneuversJson,
      boundingBoxJson: boundingBoxJson ?? this.boundingBoxJson,
      cachedAt: cachedAt ?? this.cachedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (polyline.present) {
      map['polyline'] = Variable<String>(polyline.value);
    }
    if (maneuversJson.present) {
      map['maneuvers_json'] = Variable<String>(maneuversJson.value);
    }
    if (boundingBoxJson.present) {
      map['bounding_box_json'] = Variable<String>(boundingBoxJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedRoutesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('polyline: $polyline, ')
          ..write('maneuversJson: $maneuversJson, ')
          ..write('boundingBoxJson: $boundingBoxJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }
}

class $LocationQueueTable extends LocationQueue
    with TableInfo<$LocationQueueTable, LocationQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocationQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _sessionIdMeta =
      const VerificationMeta('sessionId');
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
      'session_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
      'lat', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
      'lng', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _headingMeta =
      const VerificationMeta('heading');
  @override
  late final GeneratedColumn<double> heading = GeneratedColumn<double>(
      'heading', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _tsMeta = const VerificationMeta('ts');
  @override
  late final GeneratedColumn<int> ts = GeneratedColumn<int>(
      'ts', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _queuedAtMeta =
      const VerificationMeta('queuedAt');
  @override
  late final GeneratedColumn<DateTime> queuedAt = GeneratedColumn<DateTime>(
      'queued_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, sessionId, lat, lng, heading, ts, queuedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'location_queue';
  @override
  VerificationContext validateIntegrity(Insertable<LocationQueueData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(_sessionIdMeta,
          sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta));
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
          _latMeta, lat.isAcceptableOrUnknown(data['lat']!, _latMeta));
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
          _lngMeta, lng.isAcceptableOrUnknown(data['lng']!, _lngMeta));
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('heading')) {
      context.handle(_headingMeta,
          heading.isAcceptableOrUnknown(data['heading']!, _headingMeta));
    }
    if (data.containsKey('ts')) {
      context.handle(_tsMeta, ts.isAcceptableOrUnknown(data['ts']!, _tsMeta));
    } else if (isInserting) {
      context.missing(_tsMeta);
    }
    if (data.containsKey('queued_at')) {
      context.handle(_queuedAtMeta,
          queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocationQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocationQueueData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      sessionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}session_id'])!,
      lat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lat'])!,
      lng: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lng'])!,
      heading: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}heading'])!,
      ts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ts'])!,
      queuedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}queued_at'])!,
    );
  }

  @override
  $LocationQueueTable createAlias(String alias) {
    return $LocationQueueTable(attachedDatabase, alias);
  }
}

class LocationQueueData extends DataClass
    implements Insertable<LocationQueueData> {
  final int id;
  final String sessionId;
  final double lat;
  final double lng;
  final double heading;
  final int ts;
  final DateTime queuedAt;
  const LocationQueueData(
      {required this.id,
      required this.sessionId,
      required this.lat,
      required this.lng,
      required this.heading,
      required this.ts,
      required this.queuedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    map['heading'] = Variable<double>(heading);
    map['ts'] = Variable<int>(ts);
    map['queued_at'] = Variable<DateTime>(queuedAt);
    return map;
  }

  LocationQueueCompanion toCompanion(bool nullToAbsent) {
    return LocationQueueCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      lat: Value(lat),
      lng: Value(lng),
      heading: Value(heading),
      ts: Value(ts),
      queuedAt: Value(queuedAt),
    );
  }

  factory LocationQueueData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocationQueueData(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      heading: serializer.fromJson<double>(json['heading']),
      ts: serializer.fromJson<int>(json['ts']),
      queuedAt: serializer.fromJson<DateTime>(json['queuedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'heading': serializer.toJson<double>(heading),
      'ts': serializer.toJson<int>(ts),
      'queuedAt': serializer.toJson<DateTime>(queuedAt),
    };
  }

  LocationQueueData copyWith(
          {int? id,
          String? sessionId,
          double? lat,
          double? lng,
          double? heading,
          int? ts,
          DateTime? queuedAt}) =>
      LocationQueueData(
        id: id ?? this.id,
        sessionId: sessionId ?? this.sessionId,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        heading: heading ?? this.heading,
        ts: ts ?? this.ts,
        queuedAt: queuedAt ?? this.queuedAt,
      );
  LocationQueueData copyWithCompanion(LocationQueueCompanion data) {
    return LocationQueueData(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      heading: data.heading.present ? data.heading.value : this.heading,
      ts: data.ts.present ? data.ts.value : this.ts,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocationQueueData(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('heading: $heading, ')
          ..write('ts: $ts, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, lat, lng, heading, ts, queuedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocationQueueData &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.heading == this.heading &&
          other.ts == this.ts &&
          other.queuedAt == this.queuedAt);
}

class LocationQueueCompanion extends UpdateCompanion<LocationQueueData> {
  final Value<int> id;
  final Value<String> sessionId;
  final Value<double> lat;
  final Value<double> lng;
  final Value<double> heading;
  final Value<int> ts;
  final Value<DateTime> queuedAt;
  const LocationQueueCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.heading = const Value.absent(),
    this.ts = const Value.absent(),
    this.queuedAt = const Value.absent(),
  });
  LocationQueueCompanion.insert({
    this.id = const Value.absent(),
    required String sessionId,
    required double lat,
    required double lng,
    this.heading = const Value.absent(),
    required int ts,
    this.queuedAt = const Value.absent(),
  })  : sessionId = Value(sessionId),
        lat = Value(lat),
        lng = Value(lng),
        ts = Value(ts);
  static Insertable<LocationQueueData> custom({
    Expression<int>? id,
    Expression<String>? sessionId,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<double>? heading,
    Expression<int>? ts,
    Expression<DateTime>? queuedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (heading != null) 'heading': heading,
      if (ts != null) 'ts': ts,
      if (queuedAt != null) 'queued_at': queuedAt,
    });
  }

  LocationQueueCompanion copyWith(
      {Value<int>? id,
      Value<String>? sessionId,
      Value<double>? lat,
      Value<double>? lng,
      Value<double>? heading,
      Value<int>? ts,
      Value<DateTime>? queuedAt}) {
    return LocationQueueCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      heading: heading ?? this.heading,
      ts: ts ?? this.ts,
      queuedAt: queuedAt ?? this.queuedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (heading.present) {
      map['heading'] = Variable<double>(heading.value);
    }
    if (ts.present) {
      map['ts'] = Variable<int>(ts.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<DateTime>(queuedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocationQueueCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('heading: $heading, ')
          ..write('ts: $ts, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedRoutesTable cachedRoutes = $CachedRoutesTable(this);
  late final $LocationQueueTable locationQueue = $LocationQueueTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [cachedRoutes, locationQueue];
}

typedef $$CachedRoutesTableCreateCompanionBuilder = CachedRoutesCompanion
    Function({
  Value<int> id,
  required String sessionId,
  required String polyline,
  required String maneuversJson,
  required String boundingBoxJson,
  Value<DateTime> cachedAt,
});
typedef $$CachedRoutesTableUpdateCompanionBuilder = CachedRoutesCompanion
    Function({
  Value<int> id,
  Value<String> sessionId,
  Value<String> polyline,
  Value<String> maneuversJson,
  Value<String> boundingBoxJson,
  Value<DateTime> cachedAt,
});

class $$CachedRoutesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedRoutesTable> {
  $$CachedRoutesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sessionId => $composableBuilder(
      column: $table.sessionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get polyline => $composableBuilder(
      column: $table.polyline, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get maneuversJson => $composableBuilder(
      column: $table.maneuversJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get boundingBoxJson => $composableBuilder(
      column: $table.boundingBoxJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedRoutesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedRoutesTable> {
  $$CachedRoutesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sessionId => $composableBuilder(
      column: $table.sessionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get polyline => $composableBuilder(
      column: $table.polyline, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get maneuversJson => $composableBuilder(
      column: $table.maneuversJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get boundingBoxJson => $composableBuilder(
      column: $table.boundingBoxJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedRoutesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedRoutesTable> {
  $$CachedRoutesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get polyline =>
      $composableBuilder(column: $table.polyline, builder: (column) => column);

  GeneratedColumn<String> get maneuversJson => $composableBuilder(
      column: $table.maneuversJson, builder: (column) => column);

  GeneratedColumn<String> get boundingBoxJson => $composableBuilder(
      column: $table.boundingBoxJson, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedRoutesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedRoutesTable,
    CachedRoute,
    $$CachedRoutesTableFilterComposer,
    $$CachedRoutesTableOrderingComposer,
    $$CachedRoutesTableAnnotationComposer,
    $$CachedRoutesTableCreateCompanionBuilder,
    $$CachedRoutesTableUpdateCompanionBuilder,
    (
      CachedRoute,
      BaseReferences<_$AppDatabase, $CachedRoutesTable, CachedRoute>
    ),
    CachedRoute,
    PrefetchHooks Function()> {
  $$CachedRoutesTableTableManager(_$AppDatabase db, $CachedRoutesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedRoutesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedRoutesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedRoutesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> sessionId = const Value.absent(),
            Value<String> polyline = const Value.absent(),
            Value<String> maneuversJson = const Value.absent(),
            Value<String> boundingBoxJson = const Value.absent(),
            Value<DateTime> cachedAt = const Value.absent(),
          }) =>
              CachedRoutesCompanion(
            id: id,
            sessionId: sessionId,
            polyline: polyline,
            maneuversJson: maneuversJson,
            boundingBoxJson: boundingBoxJson,
            cachedAt: cachedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String sessionId,
            required String polyline,
            required String maneuversJson,
            required String boundingBoxJson,
            Value<DateTime> cachedAt = const Value.absent(),
          }) =>
              CachedRoutesCompanion.insert(
            id: id,
            sessionId: sessionId,
            polyline: polyline,
            maneuversJson: maneuversJson,
            boundingBoxJson: boundingBoxJson,
            cachedAt: cachedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedRoutesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedRoutesTable,
    CachedRoute,
    $$CachedRoutesTableFilterComposer,
    $$CachedRoutesTableOrderingComposer,
    $$CachedRoutesTableAnnotationComposer,
    $$CachedRoutesTableCreateCompanionBuilder,
    $$CachedRoutesTableUpdateCompanionBuilder,
    (
      CachedRoute,
      BaseReferences<_$AppDatabase, $CachedRoutesTable, CachedRoute>
    ),
    CachedRoute,
    PrefetchHooks Function()>;
typedef $$LocationQueueTableCreateCompanionBuilder = LocationQueueCompanion
    Function({
  Value<int> id,
  required String sessionId,
  required double lat,
  required double lng,
  Value<double> heading,
  required int ts,
  Value<DateTime> queuedAt,
});
typedef $$LocationQueueTableUpdateCompanionBuilder = LocationQueueCompanion
    Function({
  Value<int> id,
  Value<String> sessionId,
  Value<double> lat,
  Value<double> lng,
  Value<double> heading,
  Value<int> ts,
  Value<DateTime> queuedAt,
});

class $$LocationQueueTableFilterComposer
    extends Composer<_$AppDatabase, $LocationQueueTable> {
  $$LocationQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sessionId => $composableBuilder(
      column: $table.sessionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get heading => $composableBuilder(
      column: $table.heading, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ts => $composableBuilder(
      column: $table.ts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get queuedAt => $composableBuilder(
      column: $table.queuedAt, builder: (column) => ColumnFilters(column));
}

class $$LocationQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $LocationQueueTable> {
  $$LocationQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sessionId => $composableBuilder(
      column: $table.sessionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get heading => $composableBuilder(
      column: $table.heading, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ts => $composableBuilder(
      column: $table.ts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get queuedAt => $composableBuilder(
      column: $table.queuedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocationQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocationQueueTable> {
  $$LocationQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<double> get heading =>
      $composableBuilder(column: $table.heading, builder: (column) => column);

  GeneratedColumn<int> get ts =>
      $composableBuilder(column: $table.ts, builder: (column) => column);

  GeneratedColumn<DateTime> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);
}

class $$LocationQueueTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocationQueueTable,
    LocationQueueData,
    $$LocationQueueTableFilterComposer,
    $$LocationQueueTableOrderingComposer,
    $$LocationQueueTableAnnotationComposer,
    $$LocationQueueTableCreateCompanionBuilder,
    $$LocationQueueTableUpdateCompanionBuilder,
    (
      LocationQueueData,
      BaseReferences<_$AppDatabase, $LocationQueueTable, LocationQueueData>
    ),
    LocationQueueData,
    PrefetchHooks Function()> {
  $$LocationQueueTableTableManager(_$AppDatabase db, $LocationQueueTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocationQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocationQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocationQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> sessionId = const Value.absent(),
            Value<double> lat = const Value.absent(),
            Value<double> lng = const Value.absent(),
            Value<double> heading = const Value.absent(),
            Value<int> ts = const Value.absent(),
            Value<DateTime> queuedAt = const Value.absent(),
          }) =>
              LocationQueueCompanion(
            id: id,
            sessionId: sessionId,
            lat: lat,
            lng: lng,
            heading: heading,
            ts: ts,
            queuedAt: queuedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String sessionId,
            required double lat,
            required double lng,
            Value<double> heading = const Value.absent(),
            required int ts,
            Value<DateTime> queuedAt = const Value.absent(),
          }) =>
              LocationQueueCompanion.insert(
            id: id,
            sessionId: sessionId,
            lat: lat,
            lng: lng,
            heading: heading,
            ts: ts,
            queuedAt: queuedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocationQueueTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocationQueueTable,
    LocationQueueData,
    $$LocationQueueTableFilterComposer,
    $$LocationQueueTableOrderingComposer,
    $$LocationQueueTableAnnotationComposer,
    $$LocationQueueTableCreateCompanionBuilder,
    $$LocationQueueTableUpdateCompanionBuilder,
    (
      LocationQueueData,
      BaseReferences<_$AppDatabase, $LocationQueueTable, LocationQueueData>
    ),
    LocationQueueData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedRoutesTableTableManager get cachedRoutes =>
      $$CachedRoutesTableTableManager(_db, _db.cachedRoutes);
  $$LocationQueueTableTableManager get locationQueue =>
      $$LocationQueueTableTableManager(_db, _db.locationQueue);
}
