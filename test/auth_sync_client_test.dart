// test/auth_sync_client_test.dart
// Pengujian unit & widget keamanan serta integrasi AuthService (Better Auth),
// SessionStorage, Android OAuth Deep Link Callback, dan SyncService (Cloudflare D1).

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jelajah_riau/data/storage_contracts.dart';
import 'package:jelajah_riau/providers/favorit_provider.dart';
import 'package:jelajah_riau/screens/home_screen.dart';
import 'package:jelajah_riau/screens/login_screen.dart';
import 'package:jelajah_riau/screens/register_screen.dart';
import 'package:jelajah_riau/services/android_auth_callback.dart';
import 'package:jelajah_riau/services/auth_service.dart';
import 'package:jelajah_riau/services/session_storage.dart';
import 'package:jelajah_riau/services/sync_service.dart';
import 'package:jelajah_riau/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'helpers/fake_favorit_storage.dart';

/// Implementasi in-memory [SessionStorage] untuk pengujian deterministik.
class FakeSessionStorage implements SessionStorage {
  AuthSession? storedSession;
  String? lastUserId;
  int clearCount = 0;

  FakeSessionStorage({this.storedSession, this.lastUserId});

  @override
  Future<void> saveSession(AuthSession session) async {
    storedSession = session;
    if (session.userId.isNotEmpty) {
      lastUserId = session.userId;
    }
  }

  @override
  Future<AuthSession?> readSession() async => storedSession;

  @override
  Future<void> clearSession() async {
    clearCount++;
    storedSession = null;
  }

  @override
  Future<String?> readLastSyncedUserId() async => lastUserId;

  @override
  Future<void> writeLastSyncedUserId(String userId) async {
    lastUserId = userId;
  }
}

class FakeProfilStorage implements ProfilStorage {
  final Map<String, String> _names = <String, String>{};

  @override
  Future<String?> bacaNama(String email) async =>
      _names[email.trim().toLowerCase()];

  @override
  Future<void> simpanNama(String email, String nama) async {
    _names[email.trim().toLowerCase()] = nama.trim();
  }
}

void main() {
  group('Security & Integration Audit — AuthService, OAuth, Session & Sync', () {
    test(
      'Google OAuth POST /api/auth/sign-in/social membedakan callbackURL Android vs Web',
      () async {
        final capturedBodies = <Map<String, dynamic>>[];
        final client = MockClient((req) async {
          expect(req.method, equals('POST'));
          expect(req.url.path, equals('/api/auth/sign-in/social'));
          capturedBodies.add(jsonDecode(req.body) as Map<String, dynamic>);
          return http.Response(
            jsonEncode({
              'url':
                  'https://accounts.google.com/o/oauth2/v2/auth?client_id=test&state=abc',
              'redirect': true,
            }),
            200,
          );
        });

        final auth = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id/',
          client: client,
        );

        final androidUri = await auth.initiateGoogleSignIn(
          isMobileAppOverride: true,
        );
        final webUri = await auth.initiateGoogleSignIn(
          isMobileAppOverride: false,
        );

        // Android langsung membuka GET /api/auth/mobile/start/google di Chrome agar cookie state tersimpan.
        expect(
          androidUri.toString(),
          equals('https://api.jelajahriau.web.id/api/auth/mobile/start/google'),
        );
        expect(
          auth.resolveOAuthCallbackUrl(isMobileAppOverride: true),
          equals('https://api.jelajahriau.web.id/api/auth/mobile/complete'),
        );

        // Web tetap memakai POST /api/auth/sign-in/social dengan BrowserClient cookie.
        expect(webUri.host, equals('accounts.google.com'));
        expect(capturedBodies, hasLength(1));
        expect(capturedBodies[0]['provider'], equals('google'));
        expect(capturedBodies[0]['disableRedirect'], isTrue);
        expect(
          capturedBodies[0]['callbackURL'],
          equals('https://jelajahriau.web.id/'),
        );
      },
    );

    test(
      'Android OAuth callback deep link memvalidasi skema jelajahriau:// dan menukar OTT menjadi signed Bearer token',
      () async {
        // Skema asing wajib ditolak agar tidak memproses URI tidak sah.
        expect(
          AndroidAuthCallbackBridge.parseCallbackUri(
            'https://evil.example.com/auth/callback?ott=stolen',
          ),
          isNull,
        );
        expect(
          AndroidAuthCallbackBridge.parseCallbackUri(
            'jelajahriau://other/path?ott=123',
          ),
          isNull,
        );

        final parsed = AndroidAuthCallbackBridge.parseCallbackUri(
          'jelajahriau://auth/callback?ott=ott_single_use_789',
        );
        expect(parsed, isNotNull);
        expect(parsed!.hasToken, isTrue);
        expect(parsed.oneTimeToken, equals('ott_single_use_789'));

        final client = MockClient((req) async {
          expect(req.method, equals('POST'));
          expect(req.url.path, equals('/api/auth/one-time-token/verify'));
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          expect(body['token'], equals('ott_single_use_789'));
          return http.Response(
            jsonEncode({
              'session': {'token': 'raw_session_token'},
              'user': {
                'id': 'u_google_1',
                'email': 'google@jelajahriau.web.id',
                'name': 'Penjelajah Google',
                'emailVerified': true,
              },
            }),
            200,
            headers: const {'set-auth-token': 'signed_tok.hmac_sig_001'},
          );
        });

        final auth = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: client,
        );
        final session = await auth.exchangeMobileOneTimeToken(
          parsed.oneTimeToken!,
        );

        // Wajib memprioritaskan signed token dari header `set-auth-token`
        // agar kompatibel dengan plugin Better Auth `bearer({ requireSignature: true })`.
        expect(session.token, equals('signed_tok.hmac_sig_001'));
        expect(session.userId, equals('u_google_1'));
        expect(session.email, equals('google@jelajahriau.web.id'));
      },
    );

    test(
      'AuthService.signInEmailPassword mengekstrak header set-auth-token & menangani 401/403/429',
      () async {
        final okClient = MockClient((req) async {
          expect(req.url.path, equals('/api/auth/sign-in/email'));
          return http.Response(
            jsonEncode({
              'token': 'raw_tok_should_be_overridden',
              'user': {
                'id': 'u_1',
                'email': 'uji@jelajahriau.web.id',
                'name': 'Pengguna Uji',
                'emailVerified': true,
              },
            }),
            200,
            headers: const {'set-auth-token': 'signed_tok.sig_abc'},
          );
        });
        final authOk = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: okClient,
        );
        final session = await authOk.signInEmailPassword(
          email: 'uji@jelajahriau.web.id',
          password: 'password123',
        );
        expect(session.token, equals('signed_tok.sig_abc'));
        expect(session.email, equals('uji@jelajahriau.web.id'));
        expect(session.emailVerified, isTrue);

        final unverifiedClient = MockClient(
          (_) async => http.Response(jsonEncode({'message': 'Forbidden'}), 403),
        );
        final auth403 = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: unverifiedClient,
        );
        await expectLater(
          () => auth403.signInEmailPassword(
            email: 'uji@jelajahriau.web.id',
            password: 'password123',
          ),
          throwsA(
            predicate<Object>(
              (e) => e.toString().contains('Email belum diverifikasi'),
            ),
          ),
        );

        final rateLimitedClient = MockClient(
          (_) async => http.Response(jsonEncode({'error': 'Too many'}), 429),
        );
        final auth429 = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: rateLimitedClient,
        );
        await expectLater(
          () => auth429.signInEmailPassword(
            email: 'uji@jelajahriau.web.id',
            password: 'password123',
          ),
          throwsA(
            predicate<Object>(
              (e) => e.toString().contains('Terlalu banyak percobaan'),
            ),
          ),
        );
      },
    );

    test('AuthService.signUpEmailPassword mengembalikan status verifikasi email', () async {
      final client = MockClient((req) async {
        expect(req.url.path, equals('/api/auth/sign-up/email'));
        return http.Response(
          jsonEncode({
            'user': {
              'id': 'u_2',
              'email': 'baru@jelajahriau.web.id',
              'name': 'Baru Riau',
              'emailVerified': false,
            },
          }),
          200,
        );
      });
      final auth = AuthService(
        baseUrl: 'https://api.jelajahriau.web.id',
        client: client,
      );
      final res = await auth.signUpEmailPassword(
        name: 'Baru Riau',
        email: 'baru@jelajahriau.web.id',
        password: 'password123',
      );
      expect(res.requiresEmailVerification, isTrue);
      expect(res.message, contains('verifikasi'));
    });

    test(
      'SyncService mengirim Authorization Bearer (Android) dan tanpa Authorization header saat cookie Web',
      () async {
        final capturedAuthHeaders = <String?>[];
        Map<String, dynamic>? capturedBody;

        final client = MockClient((req) async {
          capturedAuthHeaders.add(req.headers['Authorization']);
          if (req.body.isNotEmpty) {
            capturedBody = jsonDecode(req.body) as Map<String, dynamic>;
          }
          if (req.url.path == '/api/favorites') {
            return http.Response(
              jsonEncode({'favoriteIds': [1, 4, 12], 'mode': 'merge'}),
              200,
            );
          }
          return http.Response(
            jsonEncode({'displayName': capturedBody!['displayName']}),
            200,
          );
        });

        final androidSync = SyncService(
          baseUrl: 'https://api.jelajahriau.web.id',
          sessionToken: 'signed_tok.sync_abc',
          client: client,
        );
        final merged = await androidSync.syncFavorites({4, 1}, merge: true);
        expect(capturedAuthHeaders.last, equals('Bearer signed_tok.sync_abc'));
        expect(capturedBody!['mode'], equals('merge'));
        expect(merged, equals({1, 4, 12}));

        await androidSync.updateDisplayName('Ardhy Pratama');
        expect(capturedBody!['displayName'], equals('Ardhy Pratama'));

        // Mode Web (cookie HttpOnly, sessionToken == null): tidak mengirim Bearer mentah.
        final webSync = SyncService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: client,
        );
        await webSync.fetchFavorites();
        expect(capturedAuthHeaders.last, isNull);
      },
    );

    test(
      'Offline-first & isolasi dua akun pada FavoritProvider: ganti akun membersihkan cache lama, akun sama menggabungkan',
      () async {
        final storage = FakeFavoritStorage(initialIds: const {1, 4});
        final provider = FavoritProvider(storage: storage);
        addTearDown(provider.dispose);

        await provider.muat();

        // Akun sama (offline -> online merge): favorit offline 1,4 tetap aman + server 12 masuk.
        await provider.siapkanUntukAkun(
          serverIds: const {4, 12},
          gantiAkun: false,
        );
        expect(provider.ids, equals({1, 4, 12}));

        // Ganti akun ke User B (server hanya punya {9}): favorit User A {1, 4, 12} wajib dibersihkan.
        await provider.siapkanUntukAkun(
          serverIds: const {9},
          gantiAkun: true,
        );
        expect(provider.ids, equals({9}));
        expect(await storage.semuaId(), equals({9}));
      },
    );

    testWidgets(
      'Session persistence setelah restart: LoginScreen memulihkan sesi tersimpan otomatis ke HomeScreen',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final sessionStorage = FakeSessionStorage(
          storedSession: const AuthSession(
            token: 'signed_persisted.sig_99',
            userId: 'u_persist',
            email: 'persist@jelajahriau.web.id',
            displayName: 'Penjelajah Persist',
            emailVerified: true,
          ),
        );

        String? capturedAuthHeader;
        final client = MockClient((req) async {
          if (req.url.path == '/api/auth/get-session') {
            capturedAuthHeader = req.headers['Authorization'];
            return http.Response(
              jsonEncode({
                'user': {
                  'id': 'u_persist',
                  'email': 'persist@jelajahriau.web.id',
                  'name': 'Penjelajah Persist',
                  'emailVerified': true,
                },
              }),
              200,
              headers: const {'set-auth-token': 'signed_persisted.sig_refreshed'},
            );
          }
          return http.Response('{}', 200);
        });

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: AuthService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  client: client,
                ),
                sessionStorage: sessionStorage,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pumpAndSettle();

        expect(capturedAuthHeader, equals('Bearer signed_persisted.sig_99'));
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(LoginScreen), findsNothing);
        expect(
          sessionStorage.storedSession?.token,
          equals('signed_persisted.sig_refreshed'),
        );
      },
    );

    testWidgets(
      'Sesi yang sudah dicabut (401) saat restart dibersihkan dan tetap berada di LoginScreen',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final sessionStorage = FakeSessionStorage(
          storedSession: const AuthSession(
            token: 'revoked_tok.sig_old',
            userId: 'u_revoked',
            email: 'revoked@jelajahriau.web.id',
            displayName: 'Revoked',
            emailVerified: true,
          ),
        );

        final client = MockClient((req) async {
          return http.Response(jsonEncode({'error': 'Unauthorized'}), 401);
        });

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: AuthService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  client: client,
                ),
                sessionStorage: sessionStorage,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
        expect(sessionStorage.storedSession, isNull);
        expect(sessionStorage.clearCount, equals(1));
      },
    );

    testWidgets(
      'Logout dari ProfilScreen mencabut sesi via POST /api/auth/sign-out dan membersihkan SessionStorage',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final sessionStorage = FakeSessionStorage(
          storedSession: const AuthSession(
            token: 'signed_active.sig_logout',
            userId: 'u_logout',
            email: 'logout@jelajahriau.web.id',
            displayName: 'User Logout',
            emailVerified: true,
          ),
          lastUserId: 'u_logout',
        );

        bool signOutCalled = false;
        String? signOutAuthHeader;
        final authClient = MockClient((req) async {
          if (req.url.path == '/api/auth/sign-out') {
            signOutCalled = true;
            signOutAuthHeader = req.headers['Authorization'];
            return http.Response(jsonEncode({'success': true}), 200);
          }
          return http.Response('{}', 200);
        });

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: HomeScreen(
                email: 'logout@jelajahriau.web.id',
                userId: 'u_logout',
                sessionToken: 'signed_active.sig_logout',
                authService: AuthService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  client: authClient,
                ),
                sessionStorage: sessionStorage,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Buka tab Profil -> klik Keluar -> konfirmasi
        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('profil_keluar_btn')));
        await tester.tap(find.byKey(const Key('profil_keluar_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('logout_konfirmasi_btn')));
        await tester.pumpAndSettle();

        expect(signOutCalled, isTrue);
        expect(signOutAuthHeader, equals('Bearer signed_active.sig_logout'));
        expect(sessionStorage.storedSession, isNull);
        expect(sessionStorage.clearCount, equals(1));
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Isolasi lintas-akun pada HomeScreen: saat User B login setelah User A, favorit lokal User A tidak pernah digabung ke User B',
      (tester) async {
        // Simulasi cache SQLite perangkat masih menyimpan favorit User A {1, 4}
        final favStorage = FakeFavoritStorage(initialIds: const {1, 4});
        final provider = FavoritProvider(storage: favStorage);
        await provider.muat();
        addTearDown(provider.dispose);

        final sessionStorage = FakeSessionStorage(lastUserId: 'usr_a');

        final syncRequests = <String>[];
        final syncClient = MockClient((req) async {
          syncRequests.add('${req.method} ${req.url.path}');
          if (req.method == 'GET' && req.url.path == '/api/favorites') {
            return http.Response(jsonEncode({'favoriteIds': [9, 12]}), 200);
          }
          if (req.method == 'GET' && req.url.path == '/api/profile') {
            return http.Response(
              jsonEncode({
                'userId': 'usr_b',
                'email': 'userb@jelajahriau.web.id',
                'displayName': 'User B',
              }),
              200,
            );
          }
          // Tidak boleh memanggil PUT merge yang membawa favorit User A!
          return http.Response(jsonEncode({'error': 'Unexpected PUT'}), 500);
        });

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: HomeScreen(
                email: 'userb@jelajahriau.web.id',
                userId: 'usr_b',
                sessionToken: 'signed_b.sig',
                syncService: SyncService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  sessionToken: 'signed_b.sig',
                  client: syncClient,
                ),
                sessionStorage: sessionStorage,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          syncRequests,
          equals(['GET /api/favorites', 'GET /api/profile']),
        );
        expect(syncRequests.any((r) => r.startsWith('PUT ')), isFalse);
        expect(provider.ids, equals({9, 12}));
        expect(await favStorage.semuaId(), equals({9, 12}));
        expect(sessionStorage.lastUserId, equals('usr_b'));
      },
    );

    testWidgets(
      'Offline-first safety: kegagalan jaringan saat sync tidak pernah menghapus favorit lokal',
      (tester) async {
        final favStorage = FakeFavoritStorage(initialIds: const {1, 4, 7});
        final provider = FavoritProvider(storage: favStorage);
        await provider.muat();
        addTearDown(provider.dispose);

        final sessionStorage = FakeSessionStorage(lastUserId: 'usr_a');
        final failingClient = MockClient((_) async {
          throw http.ClientException('Offline');
        });

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: HomeScreen(
                email: 'usera@jelajahriau.web.id',
                userId: 'usr_a',
                sessionToken: 'signed_a.sig',
                syncService: SyncService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  sessionToken: 'signed_a.sig',
                  client: failingClient,
                ),
                sessionStorage: sessionStorage,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(provider.ids, equals({1, 4, 7}));
        expect(await favStorage.semuaId(), equals({1, 4, 7}));
      },
    );

    testWidgets(
      'LoginScreen dengan AuthService produksi menyimpan sesi, membuka Google OAuth via POST, dan masuk HomeScreen',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final sessionStorage = FakeSessionStorage();
        Uri? launchedGoogleUri;

        final client = MockClient((req) async {
          if (req.url.path == '/api/auth/sign-in/social') {
            return http.Response(
              jsonEncode({
                'url': 'https://accounts.google.com/o/oauth2/v2/auth?state=ok',
                'redirect': true,
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'user': {
                'id': 'u_prod',
                'email': 'penjelajah@jelajahriau.web.id',
                'name': 'Penjelajah',
                'emailVerified': true,
              },
            }),
            200,
            headers: const {'set-auth-token': 'signed_live.sig_007'},
          );
        });

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: AuthService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  client: client,
                ),
                sessionStorage: sessionStorage,
                oauthUrlLauncher: (uri, LaunchMode mode) async {
                  launchedGoogleUri = uri;
                  return true;
                },
              ),
            ),
          ),
        );

        // Uji tombol Google Sign-In pada Android meluncurkan bridge mobile start langsung di browser
        await tester.ensureVisible(find.byKey(const Key('login_google_btn')));
        await tester.tap(find.byKey(const Key('login_google_btn')));
        await tester.pumpAndSettle();
        expect(
          launchedGoogleUri?.toString(),
          equals('https://api.jelajahriau.web.id/api/auth/mobile/start/google'),
        );

        // Uji login email/password produksi
        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'penjelajah@jelajahriau.web.id',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'sandiAman123',
        );
        await tester.ensureVisible(find.byKey(const Key('login_submit_btn')));
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(LoginScreen), findsNothing);
        expect(
          sessionStorage.storedSession?.token,
          equals('signed_live.sig_007'),
        );
      },
    );

    testWidgets(
      'Android OAuth callback end-to-end: LoginScreen menerima jelajahriau://auth/callback?ott=..., menukar OTT, menyimpan sesi, dan masuk HomeScreen',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final sessionStorage = FakeSessionStorage();
        String? verifiedOtt;

        final client = MockClient((req) async {
          if (req.url.path == '/api/auth/one-time-token/verify') {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            verifiedOtt = body['token'] as String?;
            return http.Response(
              jsonEncode({
                'user': {
                  'id': 'u_google_android',
                  'email': 'android.google@jelajahriau.web.id',
                  'name': 'Google Android',
                  'emailVerified': true,
                },
              }),
              200,
              headers: const {'set-auth-token': 'signed_google.sig_android'},
            );
          }
          return http.Response('{}', 200);
        });

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: AuthService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  client: client,
                ),
                sessionStorage: sessionStorage,
                initialOAuthCallbackProvider: () async =>
                    AndroidAuthCallbackBridge.parseCallbackUri(
                  'jelajahriau://auth/callback?ott=ott_android_e2e_555',
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pumpAndSettle();

        expect(verifiedOtt, equals('ott_android_e2e_555'));
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(LoginScreen), findsNothing);
        expect(
          sessionStorage.storedSession?.token,
          equals('signed_google.sig_android'),
        );
        expect(sessionStorage.lastUserId, equals('u_google_android'));
      },
    );

    testWidgets(
      'UX Polish: placeholder email & password LoginScreen konsisten dengan RegisterScreen (nama@email.com)',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const LoginScreen(),
          ),
        );

        final loginEmailField = tester.widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('login_email_field')),
            matching: find.byType(TextField),
          ),
        );
        final loginPasswordField = tester.widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('login_password_field')),
            matching: find.byType(TextField),
          ),
        );

        expect(loginEmailField.decoration?.hintText, equals('nama@email.com'));
        expect(
          loginEmailField.decoration?.hintText,
          isNot(equals('admin@jelajahriau.id')),
        );
        expect(
          loginPasswordField.decoration?.hintText,
          equals('Masukkan password'),
        );

        // Buka RegisterScreen dan pastikan konsistensi placeholder.
        await tester.tap(find.byKey(const Key('login_to_register_btn')));
        await tester.pumpAndSettle();

        final registerEmailField = tester.widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('register_email_field')),
            matching: find.byType(TextField),
          ),
        );
        final registerPasswordField = tester.widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('register_password_field')),
            matching: find.byType(TextField),
          ),
        );

        expect(
          registerEmailField.decoration?.hintText,
          equals('nama@email.com'),
        );
        expect(
          registerPasswordField.decoration?.hintText,
          equals('Masukkan password'),
        );
        expect(
          registerPasswordField.decoration?.helperText,
          equals('Minimal 6 karakter'),
        );
      },
    );

    testWidgets(
      'UX Polish: RegisterScreen menampilkan loading state (Memproses...) dan menonaktifkan kontrol saat submit produksi',
      (tester) async {
        final completer = Completer<http.Response>();
        final client = MockClient((req) => completer.future);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: RegisterScreen(
              authService: AuthService(
                baseUrl: 'https://api.jelajahriau.web.id',
                client: client,
              ),
            ),
          ),
        );

        await tester.enterText(
          find.byKey(const Key('register_nama_field')),
          'Budi Penjelajah',
        );
        await tester.enterText(
          find.byKey(const Key('register_email_field')),
          'budi@example.com',
        );
        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          'rahasia123',
        );
        await tester.enterText(
          find.byKey(const Key('register_konfirmasi_field')),
          'rahasia123',
        );

        await tester.ensureVisible(find.byKey(const Key('register_submit_btn')));
        await tester.tap(find.byKey(const Key('register_submit_btn')));
        await tester.pump();

        // Saat request masih berjalan: tombol menampilkan Memproses... & kontrol nonaktif.
        expect(find.text('Memproses...'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        final submitBtn = tester.widget<FilledButton>(
          find.byKey(const Key('register_submit_btn')),
        );
        expect(submitBtn.onPressed, isNull);
        final emailInput = tester.widget<TextFormField>(
          find.byKey(const Key('register_email_field')),
        );
        expect(emailInput.enabled, isFalse);

        // Selesaikan request (gagal contoh) agar state pulih.
        completer.complete(
          http.Response(
            jsonEncode({'message': 'Email sudah terdaftar.'}),
            422,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Memproses...'), findsNothing);
        expect(find.text('Daftar'), findsOneWidget);
        final restoredBtn = tester.widget<FilledButton>(
          find.byKey(const Key('register_submit_btn')),
        );
        expect(restoredBtn.onPressed, isNotNull);
      },
    );

    test(
      'Mobile Auth Audit: signUpEmailPassword mengirim callbackURL, membedakan token aktif, & melokalisasi pesan duplikat',
      () async {
        Map<String, dynamic>? capturedSignUp;
        final client = MockClient((req) async {
          if (req.url.path == '/api/auth/sign-up/email') {
            capturedSignUp = jsonDecode(req.body) as Map<String, dynamic>;
            if (capturedSignUp!['email'] == 'dup@example.com') {
              return http.Response(
                jsonEncode({
                  'message': 'User already exists. Use another email.',
                  'code': 'USER_ALREADY_EXISTS_USE_ANOTHER_EMAIL',
                }),
                422,
              );
            }
            return http.Response(
              jsonEncode({
                'token': 'session_issued_immediately',
                'user': {
                  'id': 'u_auto',
                  'email': 'auto@example.com',
                  'name': 'Auto User',
                  'emailVerified': false,
                },
              }),
              200,
            );
          }
          if (req.url.path == '/api/auth/send-verification-email') {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            expect(body['email'], equals('verify@example.com'));
            expect(body['callbackURL'], equals('https://jelajahriau.web.id/'));
            return http.Response(jsonEncode({'status': true}), 200);
          }
          return http.Response('{}', 404);
        });

        final auth = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: client,
        );

        final resAuto = await auth.signUpEmailPassword(
          name: 'Auto User',
          email: 'auto@example.com',
          password: 'password123',
        );
        expect(
          capturedSignUp?['callbackURL'],
          equals('https://jelajahriau.web.id/'),
        );
        expect(resAuto.requiresEmailVerification, isFalse);
        expect(resAuto.message, equals('Pendaftaran berhasil. Silakan masuk.'));

        await expectLater(
          () => auth.signUpEmailPassword(
            name: 'Dup User',
            email: 'dup@example.com',
            password: 'password123',
          ),
          throwsA(
            predicate<Object>(
              (e) => e.toString().contains('Email sudah terdaftar'),
            ),
          ),
        );

        await auth.sendVerificationEmail(email: 'verify@example.com');
      },
    );

    testWidgets(
      'Mobile Auth Audit: LoginScreen menampilkan aksi Kirim Ulang saat HTTP 403 belum diverifikasi',
      (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.reset);

        var resendCalled = false;
        final client = MockClient((req) async {
          if (req.url.path == '/api/auth/sign-in/email') {
            return http.Response(
              jsonEncode({'message': 'Email not verified'}),
              403,
            );
          }
          if (req.url.path == '/api/auth/send-verification-email') {
            resendCalled = true;
            return http.Response(jsonEncode({'status': true}), 200);
          }
          return http.Response('{}', 404);
        });

        final auth = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: client,
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: LoginScreen(
              authService: auth,
              sessionStorage: FakeSessionStorage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'belum@example.com',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'rahasia123',
        );
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.textContaining('Email belum diverifikasi'), findsOneWidget);
        expect(find.text('Kirim Ulang'), findsOneWidget);

        await tester.tap(find.text('Kirim Ulang'));
        await tester.pumpAndSettle();

        expect(resendCalled, isTrue);
        expect(
          find.textContaining('Email verifikasi telah dikirim ulang'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Android RegisterScreen "Daftar dengan Google" membuka /api/auth/mobile/start/google & callback OTT menutup RegisterScreen menuju HomeScreen',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final sessionStorage = FakeSessionStorage();
        Uri? launchedUri;
        final client = MockClient((req) async {
          if (req.url.path == '/api/auth/one-time-token/verify') {
            return http.Response(
              jsonEncode({
                'user': {
                  'id': 'u_reg_google',
                  'email': 'reg.google@jelajahriau.web.id',
                  'name': 'Daftar Google',
                  'emailVerified': true,
                },
              }),
              200,
              headers: const {'set-auth-token': 'signed_reg.sig_999'},
            );
          }
          return http.Response('{}', 200);
        });

        final authService = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: client,
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: authService,
                sessionStorage: sessionStorage,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Buka RegisterScreen di atas LoginScreen
        await tester.ensureVisible(
          find.byKey(const Key('login_to_register_btn')),
        );
        await tester.tap(find.byKey(const Key('login_to_register_btn')));
        await tester.pumpAndSettle();
        expect(find.byType(RegisterScreen), findsOneWidget);

        // Pastikan tombol Daftar dengan Google tersedia & AuthService mengarah ke mobile start bridge
        expect(find.byKey(const Key('register_google_btn')), findsOneWidget);
        launchedUri = await authService.initiateGoogleSignIn(
          isMobileAppOverride: true,
        );
        expect(
          launchedUri.toString(),
          equals('https://api.jelajahriau.web.id/api/auth/mobile/start/google'),
        );

        // Simulasikan callback deep link OTT diterima saat RegisterScreen berada di atas LoginScreen
        final messenger = tester.binding.defaultBinaryMessenger;
        final encodedCall = const StandardMethodCodec().encodeMethodCall(
          const MethodCall(
            'onCallbackUri',
            'jelajahriau://auth/callback?ott=ott_from_register_888',
          ),
        );
        await messenger.handlePlatformMessage(
          'id.ac.jelajahriau.jelajah_riau/auth_callback',
          encodedCall,
          (_) {},
        );
        await tester.pumpAndSettle();

        // HomeScreen wajib tampil di depan; RegisterScreen & LoginScreen sudah tertutup penuh
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(RegisterScreen), findsNothing);
        expect(find.byType(LoginScreen), findsNothing);
      },
    );

    testWidgets(
      'Cross-device Profile Sync: HomeScreen menarik displayName via GET /api/profile ke DesktopNavigation & ProfilScreen serta sinkron saat edit nama',
      (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1440, 900);
        addTearDown(tester.view.reset);

        String? putDisplayName;
        final client = MockClient((req) async {
          if (req.url.path == '/api/favorites' && req.method == 'PUT') {
            return http.Response(jsonEncode({'favoriteIds': [2]}), 200);
          }
          if (req.url.path == '/api/profile' && req.method == 'GET') {
            return http.Response(
              jsonEncode({
                'userId': 'u_sync_1',
                'email': 'penjelajah@riau.id',
                'displayName': 'Datuk Lancang Kuning',
                'emailVerified': true,
              }),
              200,
            );
          }
          if (req.url.path == '/api/profile' && req.method == 'PUT') {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            putDisplayName = body['displayName'] as String?;
            return http.Response(
              jsonEncode({
                'userId': 'u_sync_1',
                'email': 'penjelajah@riau.id',
                'displayName': putDisplayName,
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        });

        final profilStorage = FakeProfilStorage();
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: HomeScreen(
                email: 'penjelajah@riau.id',
                userId: 'u_sync_1',
                sessionToken: 'signed.token',
                syncService: SyncService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  sessionToken: 'signed.token',
                  client: client,
                ),
                sessionStorage: FakeSessionStorage(lastUserId: 'u_sync_1'),
                profilStorage: profilStorage,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Nama tampilan dari GET /api/profile tampil di DesktopNavigation dan tersimpan ke storage lokal
        expect(find.text('Datuk Lancang Kuning'), findsWidgets);
        expect(
          await profilStorage.bacaNama('penjelajah@riau.id'),
          equals('Datuk Lancang Kuning'),
        );

        // Buka tab Profil dan ubah nama tampilan
        await tester.tap(find.byKey(const Key('desktop_nav_profil')));
        await tester.pumpAndSettle();
        expect(find.text('Datuk Lancang Kuning'), findsWidgets);

        await tester.tap(find.text('Edit Nama').first);
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).first, 'Tengku Muda Riau');
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();

        // Perubahan nama tersinkron ke PUT /api/profile, storage lokal, ProfilScreen, dan DesktopNavigation
        expect(putDisplayName, equals('Tengku Muda Riau'));
        expect(
          await profilStorage.bacaNama('penjelajah@riau.id'),
          equals('Tengku Muda Riau'),
        );
        expect(find.text('Tengku Muda Riau'), findsWidgets);
      },
    );
  });

  group('Regression — Android Session Restoration (Better Auth 1.7.30 Contract)', () {
    test(
      'AuthSession.isSignedBearerToken membedakan signed token (<raw>.<sig>) dari raw token unsigned',
      () {
        expect(
          AuthSession.isSignedBearerToken('rawToken123.hmacSigABC_99'),
          isTrue,
        );
        expect(
          AuthSession.isSignedBearerToken('rawToken123.sig%2Babc%2Fdef%3D'),
          isTrue,
        );
        expect(AuthSession.isSignedBearerToken('rawTokenUnsignedOnly'), isFalse);
        expect(AuthSession.isSignedBearerToken(''), isFalse);
        expect(AuthSession.isSignedBearerToken('.onlySig'), isFalse);
        expect(AuthSession.isSignedBearerToken('onlyRaw.'), isFalse);
        expect(AuthSession.isSignedBearerToken('a.b.c'), isFalse);
        expect(AuthSession.isSignedBearerToken('raw token.sig'), isFalse);
        expect(AuthSession.isSignedBearerToken('raw.sig\r\nX-Inject: 1'), isFalse);
        expect(AuthSession.isSignedBearerToken('raw.sig\x00null'), isFalse);
      },
    );

    test(
      'checkSession mempertahankan signed bearer token lama saat GET /api/auth/get-session hanya mengirim unsigned body.session.token tanpa header set-auth-token',
      () async {
        const originalSigned = 'rawSessionTok001.hmacSigValid001';
        const unsignedBodyToken = 'rawSessionTok001';

        final client = MockClient((req) async {
          expect(req.url.path, equals('/api/auth/get-session'));
          expect(
            req.headers['Authorization'],
            equals('Bearer $originalSigned'),
          );
          // Respons AKTUAL Better Auth 1.7.30 dalam jendela < 24 jam (updateAge):
          // TIDAK ada header `set-auth-token`, dan `session.token` pada body adalah raw unsigned token.
          return http.Response(
            jsonEncode({
              'session': {
                'id': 'sess_1',
                'token': unsignedBodyToken,
                'userId': 'u_1',
                'expiresAt': '2026-12-31T00:00:00.000Z',
              },
              'user': {
                'id': 'u_1',
                'email': 'penjelajah@jelajahriau.web.id',
                'name': 'Penjelajah Riau',
                'emailVerified': true,
              },
            }),
            200,
          );
        });

        final auth = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: client,
        );
        final res = await auth.checkSession(bearerToken: originalSigned);

        expect(res.status, equals(SessionCheckStatus.valid));
        expect(res.session, isNotNull);
        expect(res.session!.token, equals(originalSigned));
        expect(res.session!.token, isNot(equals(unsignedBodyToken)));
        expect(res.session!.email, equals('penjelajah@jelajahriau.web.id'));
      },
    );

    test(
      'checkSession menerima signed token baru dari header set-auth-token yang sah, namun menolak downgrade dari header unsigned',
      () async {
        const oldSigned = 'rawOld001.sigOld001';
        const newSigned = 'rawNew002.sigNew002';

        // 1. Server menerbitkan signed token baru melalui header `set-auth-token` (mis. sliding refresh > 24 jam)
        final refreshClient = MockClient((req) async {
          return http.Response(
            jsonEncode({
              'session': {'id': 'sess_2', 'token': 'rawNew002', 'userId': 'u_1'},
              'user': {
                'id': 'u_1',
                'email': 'penjelajah@jelajahriau.web.id',
                'name': 'Penjelajah Riau',
                'emailVerified': true,
              },
            }),
            200,
            headers: const {'set-auth-token': newSigned},
          );
        });
        final refreshed = await AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: refreshClient,
        ).checkSession(bearerToken: oldSigned);
        expect(refreshed.status, equals(SessionCheckStatus.valid));
        expect(refreshed.session!.token, equals(newSigned));

        // 2. Defensif: jika header `set-auth-token` tidak bertanda tangan (tanpa '.'), pertahankan signed token lama
        final malformedHeaderClient = MockClient((req) async {
          return http.Response(
            jsonEncode({
              'session': {'id': 'sess_2', 'token': 'rawOld001', 'userId': 'u_1'},
              'user': {
                'id': 'u_1',
                'email': 'penjelajah@jelajahriau.web.id',
                'name': 'Penjelajah Riau',
                'emailVerified': true,
              },
            }),
            200,
            headers: const {'set-auth-token': 'unsignedHeaderShouldBeIgnored'},
          );
        });
        final guarded = await AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: malformedHeaderClient,
        ).checkSession(bearerToken: oldSigned);
        expect(guarded.status, equals(SessionCheckStatus.valid));
        expect(guarded.session!.token, equals(oldSigned));
      },
    );

    test(
      'checkSession mengembalikan invalidOrRevoked untuk sesi null / 401 / 403 dan unreachable untuk error jaringan / 503',
      () async {
        const oldSigned = 'rawOld999.sigOld999';

        // 1. Respons HTTP 200 body `null` (kontrak aktual Better Auth saat sesi invalid/expired/unsigned)
        final nullRes = await AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: MockClient((_) async => http.Response('null', 200)),
        ).checkSession(bearerToken: oldSigned);
        expect(nullRes.status, equals(SessionCheckStatus.invalidOrRevoked));
        expect(nullRes.session, isNull);

        // 2. HTTP 401 & 403 -> invalidOrRevoked (token lama tidak dipertahankan)
        for (final code in const [401, 403]) {
          final errRes = await AuthService(
            baseUrl: 'https://api.jelajahriau.web.id',
            client: MockClient(
              (_) async => http.Response('{"error":"Unauthorized"}', code),
            ),
          ).checkSession(bearerToken: oldSigned);
          expect(errRes.status, equals(SessionCheckStatus.invalidOrRevoked));
          expect(errRes.session, isNull);
        }

        // 3. Error jaringan & HTTP 503 -> unreachable (token tidak boleh terhapus)
        final netErr = await AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: MockClient((_) async => throw http.ClientException('Offline')),
        ).checkSession(bearerToken: oldSigned);
        expect(netErr.status, equals(SessionCheckStatus.unreachable));
        expect(netErr.session, isNull);

        final server503 = await AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: MockClient((_) async => http.Response('Unavailable', 503)),
        ).checkSession(bearerToken: oldSigned);
        expect(server503.status, equals(SessionCheckStatus.unreachable));
        expect(server503.session, isNull);

        // 4. Respons HTTP 200 non-JSON (captive portal Wi-Fi) / kosong / user non-Map
        // -> unreachable agar sesi lokal valid tidak terhapus secara keliru.
        for (final badBody in const [
          '',
          '<!DOCTYPE html><html><body>Captive Portal WiFi</body></html>',
          '{"user":"invalid_shape"}',
        ]) {
          final portalRes = await AuthService(
            baseUrl: 'https://api.jelajahriau.web.id',
            client: MockClient((_) async => http.Response(badBody, 200)),
          ).checkSession(bearerToken: oldSigned);
          expect(portalRes.status, equals(SessionCheckStatus.unreachable));
          expect(portalRes.session, isNull);
        }

        // 5. Header Set-Auth-Token mixed-case dengan signature percent-encoded tetap diterima
        const encodedSigned = 'rawNew003.sig%2Babc%2Fdef%3D';
        final mixedCaseRes = await AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'session': {'id': 'sess_3', 'token': 'rawNew003', 'userId': 'u_1'},
                'user': {
                  'id': 'u_1',
                  'email': 'penjelajah@jelajahriau.web.id',
                  'name': 'Penjelajah Riau',
                  'emailVerified': true,
                },
              }),
              200,
              headers: const {'Set-Auth-Token': encodedSigned},
            ),
          ),
        ).checkSession(bearerToken: oldSigned);
        expect(mixedCaseRes.status, equals(SessionCheckStatus.valid));
        expect(mixedCaseRes.session!.token, equals(encodedSigned));
      },
    );

    testWidgets(
      'Respons HTTP 200 HTML captive portal saat startup TIDAK menghapus signed token valid dari SessionStorage',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        const validSigned = 'portal_valid.sig_keep_me';
        final sessionStorage = FakeSessionStorage(
          storedSession: const AuthSession(
            token: validSigned,
            userId: 'u_portal',
            email: 'portal@jelajahriau.web.id',
            displayName: 'Portal User',
            emailVerified: true,
          ),
        );

        final captivePortalClient = MockClient(
          (_) async => http.Response(
            '<!DOCTYPE html><html><body>Login WiFi Kampus</body></html>',
            200,
          ),
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: AuthService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  client: captivePortalClient,
                ),
                sessionStorage: sessionStorage,
                initialOAuthCallbackProvider: () async => null,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
        expect(sessionStorage.storedSession?.token, equals(validSigned));
        expect(sessionStorage.clearCount, equals(0));
      },
    );

    testWidgets(
      'Respons sesi null (HTTP 200 body null) pada LoginScreen membersihkan sesi lokal dan tetap di LoginScreen',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final sessionStorage = FakeSessionStorage(
          storedSession: const AuthSession(
            token: 'expired_tok.sig_expired',
            userId: 'u_exp',
            email: 'expired@jelajahriau.web.id',
            displayName: 'Expired User',
            emailVerified: true,
          ),
        );

        final client = MockClient((req) async {
          expect(req.url.path, equals('/api/auth/get-session'));
          return http.Response('null', 200);
        });

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: AuthService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  client: client,
                ),
                sessionStorage: sessionStorage,
                initialOAuthCallbackProvider: () async => null,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
        expect(sessionStorage.storedSession, isNull);
        expect(sessionStorage.clearCount, equals(1));
      },
    );

    testWidgets(
      'Error jaringan saat startup TIDAK menghapus signed token valid dari SessionStorage',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        const validSigned = 'offline_valid.sig_keep_me';
        final sessionStorage = FakeSessionStorage(
          storedSession: const AuthSession(
            token: validSigned,
            userId: 'u_offline',
            email: 'offline@jelajahriau.web.id',
            displayName: 'Offline User',
            emailVerified: true,
          ),
        );

        final offlineClient = MockClient((_) async {
          throw http.ClientException('Network unreachable');
        });

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: AuthService(
                  baseUrl: 'https://api.jelajahriau.web.id',
                  client: offlineClient,
                ),
                sessionStorage: sessionStorage,
                initialOAuthCallbackProvider: () async => null,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
        expect(sessionStorage.storedSession?.token, equals(validSigned));
        expect(sessionStorage.clearCount, equals(0));
      },
    );

    testWidgets(
      'Login manual + Cold Restart #1 + Cold Restart #2 berurutan + Logout tetap lulus pada kontrak ketat Better Auth 1.7.30',
      (tester) async {
        const signedToken = 'rawEmailSession01.hmacSigEmail01';
        const unsignedRaw = 'rawEmailSession01';
        var serverSessionRevoked = false;
        var getSessionCalls = 0;
        var signOutCalls = 0;

        final sessionStorage = FakeSessionStorage();
        final favStorage = FakeFavoritStorage(initialIds: const {2});

        // Mock ketat yang meniru perilaku AKTUAL Better Auth 1.7.30 + bearer({ requireSignature: true }):
        // - Hanya menerima `Bearer <signedToken>`; menolak raw unsigned token (return null / 401).
        // - `GET /api/auth/get-session` TIDAK mengirim header `set-auth-token` dan hanya mengirim unsigned `session.token` di body.
        final strictClient = MockClient((req) async {
          final auth = req.headers['Authorization'] ?? '';
          final bearer =
              auth.startsWith('Bearer ') ? auth.substring(7).trim() : '';
          final validSigned = !serverSessionRevoked && bearer == signedToken;

          if (req.url.path == '/api/auth/sign-in/email') {
            return http.Response(
              jsonEncode({
                'token': unsignedRaw,
                'user': {
                  'id': 'u_email_1',
                  'email': 'demo.manual@jelajahriau.web.id',
                  'name': 'Penjelajah Manual',
                  'emailVerified': true,
                },
              }),
              200,
              headers: const {'set-auth-token': signedToken},
            );
          }

          if (req.url.path == '/api/auth/get-session') {
            getSessionCalls++;
            if (!validSigned) {
              return http.Response('null', 200);
            }
            return http.Response(
              jsonEncode({
                'session': {
                  'id': 's_email_1',
                  'token': unsignedRaw,
                  'userId': 'u_email_1',
                },
                'user': {
                  'id': 'u_email_1',
                  'email': 'demo.manual@jelajahriau.web.id',
                  'name': 'Penjelajah Manual',
                  'emailVerified': true,
                },
              }),
              200,
            );
          }

          if (req.url.path == '/api/auth/sign-out') {
            expect(validSigned, isTrue);
            signOutCalls++;
            serverSessionRevoked = true;
            return http.Response(jsonEncode({'success': true}), 200);
          }

          return http.Response('{}', 404);
        });

        final authService = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: strictClient,
        );

        final provider = FavoritProvider(storage: favStorage);
        await provider.muat();
        addTearDown(provider.dispose);

        // 1. Login manual via LoginScreen
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              key: const ValueKey('boot_login'),
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: authService,
                sessionStorage: sessionStorage,
                initialOAuthCallbackProvider: () async => null,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'demo.manual@jelajahriau.web.id',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'sandiAman123',
        );
        await tester.ensureVisible(find.byKey(const Key('login_submit_btn')));
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(sessionStorage.storedSession?.token, equals(signedToken));

        // 2. Cold Restart #1 (mount ulang LoginScreen -> _pulihkanSesiTersimpan)
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              key: const ValueKey('cold_restart_1'),
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: authService,
                sessionStorage: sessionStorage,
                initialOAuthCallbackProvider: () async => null,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();

        expect(getSessionCalls, equals(1));
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(
          tester.widget<HomeScreen>(find.byType(HomeScreen)).sessionToken,
          equals(signedToken),
        );
        expect(sessionStorage.storedSession?.token, equals(signedToken));

        // 3. Cold Restart #2 berurutan (wajib tetap lulus dan mempertahankan signed token!)
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              key: const ValueKey('cold_restart_2'),
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: authService,
                sessionStorage: sessionStorage,
                initialOAuthCallbackProvider: () async => null,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();

        expect(getSessionCalls, equals(2));
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(
          tester.widget<HomeScreen>(find.byType(HomeScreen)).sessionToken,
          equals(signedToken),
        );
        expect(sessionStorage.storedSession?.token, equals(signedToken));
        expect(provider.ids, contains(2));

        // 4. Logout pasca Cold Restart #2 tetap mengirim signed Bearer token & membersihkan storage
        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('profil_keluar_btn')));
        await tester.tap(find.byKey(const Key('profil_keluar_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('logout_konfirmasi_btn')));
        await tester.pumpAndSettle();

        expect(signOutCalls, equals(1));
        expect(sessionStorage.storedSession, isNull);
        expect(sessionStorage.clearCount, equals(1));
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Google OAuth Android (OTT) + Cold Restart #1 + Cold Restart #2 berurutan tetap berhasil pada kontrak Better Auth 1.7.30',
      (tester) async {
        const signedOAuthToken = 'rawOAuthSession02.hmacSigOAuth02';
        const unsignedOAuthRaw = 'rawOAuthSession02';
        var getSessionCalls = 0;

        final sessionStorage = FakeSessionStorage();
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final strictOAuthClient = MockClient((req) async {
          final auth = req.headers['Authorization'] ?? '';
          final bearer =
              auth.startsWith('Bearer ') ? auth.substring(7).trim() : '';

          if (req.url.path == '/api/auth/one-time-token/verify') {
            return http.Response(
              jsonEncode({
                'session': {
                  'id': 's_oauth_1',
                  'token': unsignedOAuthRaw,
                  'userId': 'u_oauth_1',
                },
                'user': {
                  'id': 'u_oauth_1',
                  'email': 'demo.oauth@jelajahriau.web.id',
                  'name': 'Penjelajah Google',
                  'emailVerified': true,
                },
              }),
              200,
              headers: const {'set-auth-token': signedOAuthToken},
            );
          }

          if (req.url.path == '/api/auth/get-session') {
            getSessionCalls++;
            if (bearer != signedOAuthToken) {
              return http.Response('null', 200);
            }
            // Tanpa header `set-auth-token`, hanya unsigned `session.token` di body
            return http.Response(
              jsonEncode({
                'session': {
                  'id': 's_oauth_1',
                  'token': unsignedOAuthRaw,
                  'userId': 'u_oauth_1',
                },
                'user': {
                  'id': 'u_oauth_1',
                  'email': 'demo.oauth@jelajahriau.web.id',
                  'name': 'Penjelajah Google',
                  'emailVerified': true,
                },
              }),
              200,
            );
          }

          return http.Response('{}', 200);
        });

        final authService = AuthService(
          baseUrl: 'https://api.jelajahriau.web.id',
          client: strictOAuthClient,
        );

        // 1. Callback OTT Google OAuth Android -> masuk HomeScreen dengan signed token
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              key: const ValueKey('oauth_initial'),
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: authService,
                sessionStorage: sessionStorage,
                initialOAuthCallbackProvider: () async =>
                    AndroidAuthCallbackBridge.parseCallbackUri(
                  'jelajahriau://auth/callback?ott=ott_oauth_reval_123',
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(sessionStorage.storedSession?.token, equals(signedOAuthToken));

        // 2. Cold Restart #1
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              key: const ValueKey('oauth_restart_1'),
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: authService,
                sessionStorage: sessionStorage,
                initialOAuthCallbackProvider: () async => null,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();

        expect(getSessionCalls, equals(1));
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(sessionStorage.storedSession?.token, equals(signedOAuthToken));

        // 3. Cold Restart #2
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              key: const ValueKey('oauth_restart_2'),
              theme: AppTheme.lightTheme,
              home: LoginScreen(
                authService: authService,
                sessionStorage: sessionStorage,
                initialOAuthCallbackProvider: () async => null,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();

        expect(getSessionCalls, equals(2));
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(
          tester.widget<HomeScreen>(find.byType(HomeScreen)).sessionToken,
          equals(signedOAuthToken),
        );
        expect(sessionStorage.storedSession?.token, equals(signedOAuthToken));
      },
    );
  });
}
