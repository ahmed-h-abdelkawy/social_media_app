import 'dart:async';
import 'dart:developer' as dev;

import 'package:supabase_flutter/supabase_flutter.dart';

typedef RowMapper<T> = T Function(Map<String, dynamic> row);

typedef WriteFilter = PostgrestFilterBuilder<dynamic> Function(
  PostgrestFilterBuilder<dynamic> query,
);

typedef ReadQuery = PostgrestTransformBuilder<PostgrestList> Function(
  PostgrestFilterBuilder<PostgrestList> query,
);

typedef StreamQuery = SupabaseStreamBuilder Function(
  SupabaseStreamFilterBuilder query,
);

/// Exception خاص بالتطبيق، بدل ربط الطبقات الأعلى
/// مباشرةً بأخطاء PostgREST.
class DatabaseException implements Exception {
  final String message;
  final String? code;
  final Object? cause;

  const DatabaseException(this.message, {this.code, this.cause});

  @override
  String toString() => 'DatabaseException($code): $message';
}

abstract interface class DatabaseServices {
  Future<void> insertRow({
    required String table,
    required Map<String, dynamic> values,
  });

  Future<void> updateRow({
    required String table,
    required Map<String, dynamic> values,
    required WriteFilter filter,
  });

  Future<void> upsertRow({
    required String table,
    required Map<String, dynamic> values,
    String? onConflict,
    bool ignoreDuplicates = false,
  });

  Future<void> deleteRow({required String table, required WriteFilter filter});

  Future<T?> fetchRow<T>({
    required String table,
    required String column,
    required Object value,
    required RowMapper<T> fromMap,
  });

  Future<List<T>> fetchRows<T>({
    required String table,
    required RowMapper<T> fromMap,
    String columns = '*',
    ReadQuery? query,
  });

  Stream<List<T>> watchRows<T>({
    required String table,
    required List<String> primaryKey,
    required RowMapper<T> fromMap,
    StreamQuery? query,
  });

  Stream<T?> watchRow<T>({
    required String table,
    required String primaryKey,
    required Object id,
    required RowMapper<T> fromMap,
  });
}

class SupabaseDatabaseServices implements DatabaseServices {
  final SupabaseClient _db;

  SupabaseDatabaseServices({SupabaseClient? client})
    : _db = client ?? Supabase.instance.client;

  // ---------------- Error Handling ----------------

  Future<R> _guard<R>(String operation, Future<R> Function() action) async {
    try {
      return await action();
    } on PostgrestException catch (e, st) {
      dev.log(
        '$operation failed',
        name: 'DatabaseServices',
        error: e,
        stackTrace: st,
      );

      throw DatabaseException(e.message, code: e.code, cause: e);
    } catch (e, st) {
      // نسجل الأخطاء الأخرى، لكن نحافظ على نوعها الأصلي.
      dev.log(
        '$operation failed with an unexpected error',
        name: 'DatabaseServices',
        error: e,
        stackTrace: st,
      );

      rethrow;
    }
  }

  /// يحوّل أخطاء PostgREST داخل الـStream إلى DatabaseException.
  /// الأخطاء الأخرى يتم تسجيلها وإعادة تمريرها دون تغيير نوعها.
  Stream<T> _guardStream<T>(String operation, Stream<T> stream) {
    return stream.transform(
      StreamTransformer<T, T>.fromHandlers(
        handleError: (Object error, StackTrace stackTrace, EventSink<T> sink) {
          if (error is DatabaseException) {
            sink.addError(error, stackTrace);
            return;
          }

          dev.log(
            '$operation failed',
            name: 'DatabaseServices',
            error: error,
            stackTrace: stackTrace,
          );

          if (error is PostgrestException) {
            sink.addError(
              DatabaseException(error.message, code: error.code, cause: error),
              stackTrace,
            );
          } else {
            sink.addError(error, stackTrace);
          }
        },
      ),
    );
  }

  // ---------------- Write ----------------

  @override
  Future<void> insertRow({
    required String table,
    required Map<String, dynamic> values,
  }) {
    return _guard<void>('insert into $table', () => _db.from(table).insert(values));
  }

  @override
  Future<void> updateRow({
    required String table,
    required Map<String, dynamic> values,
    required WriteFilter filter,
  }) {
    return _guard<void>('update $table', () async {
      await filter(_db.from(table).update(values));
    });
  }

  @override
  Future<void> upsertRow({
    required String table,
    required Map<String, dynamic> values,
    String? onConflict,
    bool ignoreDuplicates = false,
  }) {
    return _guard<void>(
      'upsert into $table',
      () => _db
          .from(table)
          .upsert(
            values,
            onConflict: onConflict,
            ignoreDuplicates: ignoreDuplicates,
          ),
    );
  }

  @override
  Future<void> deleteRow({required String table, required WriteFilter filter}) {
    return _guard<void>('delete from $table', () async {
      await filter(_db.from(table).delete());
    });
  }

  // ---------------- Read ----------------

  @override
  Future<T?> fetchRow<T>({
    required String table,
    required String column,
    required Object value,
    required RowMapper<T> fromMap,
  }) {
    return _guard<T?>('fetch row from $table', () async {
      final data = await _db.from(table).select().eq(column, value).maybeSingle();

      if (data == null) {
        return null;
      }

      return fromMap(data);
    });
  }

  @override
  Future<List<T>> fetchRows<T>({
    required String table,
    required RowMapper<T> fromMap,
    String columns = '*',
    ReadQuery? query,
  }) {
    return _guard<List<T>>('fetch rows from $table', () async {
      final base = _db.from(table).select(columns);

      final PostgrestTransformBuilder<PostgrestList> request = query == null
          ? base
          : query(base);

      final rows = await request;

      return rows.map(fromMap).toList(growable: false);
    });
  }

  // ---------------- Realtime ----------------

  @override
  Stream<List<T>> watchRows<T>({
    required String table,
    required List<String> primaryKey,
    required RowMapper<T> fromMap,
    StreamQuery? query,
  }) {
    if (primaryKey.isEmpty || primaryKey.any((column) => column.trim().isEmpty)) {
      throw ArgumentError.value(
        primaryKey,
        'primaryKey',
        'At least one non-empty primary-key column is required.',
      );
    }

    final base = _db.from(table).stream(primaryKey: primaryKey);

    final SupabaseStreamBuilder stream = query == null ? base : query(base);

    final mappedStream = stream.map(
      (rows) => rows.map(fromMap).toList(growable: false),
    );

    return _guardStream<List<T>>('watch rows from $table', mappedStream);
  }

  @override
  Stream<T?> watchRow<T>({
    required String table,
    required String primaryKey,
    required Object id,
    required RowMapper<T> fromMap,
  }) {
    if (primaryKey.trim().isEmpty) {
      throw ArgumentError.value(
        primaryKey,
        'primaryKey',
        'Primary-key column cannot be empty.',
      );
    }

    final stream = _db
        .from(table)
        .stream(primaryKey: [primaryKey])
        .eq(primaryKey, id)
        .map((rows) => rows.isEmpty ? null : fromMap(rows.first));

    return _guardStream<T?>('watch row from $table', stream);
  }
}
