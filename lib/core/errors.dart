import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

/// Turns any exception into a translation key the UI can show.
String errorKey(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-credential' || 'wrong-password' || 'user-not-found' => 'errCredentials',
      'email-already-in-use' => 'errEmailUsed',
      'weak-password' => 'errWeak',
      'invalid-email' => 'vEmail',
      'too-many-requests' => 'errTooMany',
      'network-request-failed' => 'errNetwork',
      _ => 'errGeneric',
    };
  }
  if (error is TimeoutException || error is http.ClientException) return 'errNetwork';
  if (error is ServerException) return 'errServer';
  return 'errGeneric';
}

class ServerException implements Exception {
  ServerException(this.status);
  final int status;

  @override
  String toString() => 'ServerException($status)';
}
