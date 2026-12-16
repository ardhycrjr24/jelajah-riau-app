// lib/data/platform_storage_web.dart
import 'storage_contracts.dart';
import 'web_storage.dart';

FavoritStorage createPlatformFavoritStorage() => WebFavoritStorage.instance;
ProfilStorage createPlatformProfilStorage() => WebProfilStorage.instance;
