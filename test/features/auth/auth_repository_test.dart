import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jamz/core/core.dart';
import 'package:jamz/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:jamz/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:jamz/features/auth/data/models/user_model.dart';
import 'package:jamz/features/auth/data/repositories/auth_repository_impl.dart';

/// Returns a canned response (or throws) for every request.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body, {this.connectionError = false});

  final int status;
  final Map<String, dynamic>? body;
  final bool connectionError;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (connectionError) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'refused',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// In-memory stand-in for secure storage + SQLite.
class _FakeLocal implements AuthLocalDataSource {
  String? token;
  UserModel? user;

  @override
  Future<void> saveSession({
    required String token,
    required UserModel user,
  }) async {
    this.token = token;
    this.user = user;
  }

  @override
  Future<String?> readToken() async => token;

  @override
  Future<UserModel?> readUser() async => user;

  @override
  Future<void> clear() async {
    token = null;
    user = null;
  }
}

const Map<String, dynamic> _userJson = {
  'id': '734af2b8',
  'fullName': 'Kislay Kumar',
  'email': 'kislay@example.com',
  'phone': '+919876543210',
  'emailVerified': false,
  'phoneVerified': false,
  'kycStatus': 'NOT_STARTED',
  'createdAt': '2026-11-22 15:48:06',
};

void main() {
  late _FakeLocal local;

  AuthRepositoryImpl repoWith(_FakeAdapter adapter) {
    final Dio dio = Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = adapter;
    return AuthRepositoryImpl(
      remote: AuthRemoteDataSource(dio),
      local: local,
    );
  }

  setUp(() => local = _FakeLocal());

  test('login success saves the session and returns the user', () async {
    final adapter =
        _FakeAdapter(200, {'user': _userJson, 'token': 'jwt-token'});
    final result = await repoWith(adapter)
        .login(identifier: 'kislay@example.com', password: 'supersecret123');

    expect(result, isA<Ok>());
    expect(result.valueOrNull?.fullName, 'Kislay Kumar');
    expect(result.valueOrNull?.firstName, 'Kislay');
    expect(local.token, 'jwt-token');
    expect(adapter.requests.single.path, ApiEndpoints.login);
    expect(adapter.requests.single.data,
        {'identifier': 'kislay@example.com', 'password': 'supersecret123'});
  });

  test('401 maps to UnauthorizedFailure with the server message', () async {
    final result = await repoWith(
      _FakeAdapter(401, {'error': 'Invalid credentials'}),
    ).login(identifier: 'a@b.co', password: 'wrong');

    final failure = (result as Err).failure;
    expect(failure, isA<UnauthorizedFailure>());
    expect(failure.message, 'Invalid credentials');
    expect(local.token, isNull);
  });

  test('400 maps details to field errors', () async {
    final result = await repoWith(_FakeAdapter(400, {
      'error': 'Validation failed',
      'details': {'email': 'Valid email is required'},
    })).register(fullName: 'K', email: 'bad', phone: '1', password: 'x');

    final failure = (result as Err).failure as ValidationFailure;
    expect(failure.fieldErrors, {'email': 'Valid email is required'});
  });

  test('409 maps to ConflictFailure', () async {
    final result = await repoWith(_FakeAdapter(409, {
      'error': 'An account with this email or phone already exists',
    })).register(
        fullName: 'K', email: 'k@e.com', phone: '+919876543210', password: 'x');

    expect((result as Err).failure, isA<ConflictFailure>());
  });

  test('connection error maps to NetworkFailure', () async {
    final result = await repoWith(
      _FakeAdapter(0, null, connectionError: true),
    ).login(identifier: 'a', password: 'b');

    expect((result as Err).failure, isA<NetworkFailure>());
  });

  test('getCurrentUser clears an expired session', () async {
    local
      ..token = 'expired.token.here'
      ..user = UserModel.fromJson(_userJson);
    final result = await repoWith(_FakeAdapter(200, {})).getCurrentUser();

    expect(result.valueOrNull, isNull);
    expect(local.token, isNull);
  });
}
