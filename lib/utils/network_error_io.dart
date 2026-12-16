// lib/utils/network_error_io.dart
import 'dart:io';

bool isNetworkSocketException(Object error) => error is SocketException;
