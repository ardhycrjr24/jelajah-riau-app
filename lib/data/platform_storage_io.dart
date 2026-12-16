// lib/data/platform_storage_io.dart
import 'db_helper.dart';

FavoritStorage createPlatformFavoritStorage() => DbHelper.instance;
ProfilStorage createPlatformProfilStorage() => DbHelper.instance;
