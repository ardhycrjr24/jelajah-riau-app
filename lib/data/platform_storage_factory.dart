// lib/data/platform_storage_factory.dart
// Factory lintas platform: memakai SQLite (`DbHelper`) di Android/IO dan `WebStorage` di Web.

import 'platform_storage_web.dart'
    if (dart.library.io) 'platform_storage_io.dart' as impl;
import 'storage_contracts.dart';

FavoritStorage createPlatformFavoritStorage() =>
    impl.createPlatformFavoritStorage();

ProfilStorage createPlatformProfilStorage() =>
    impl.createPlatformProfilStorage();
