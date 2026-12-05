part 'exceptions/no_connection_exception.dart';
part 'exceptions/unauthorized_exception.dart';
part 'exceptions/not_found_exception.dart';
part 'exceptions/client_exception.dart';
part 'exceptions/server_exception.dart';
part 'exceptions/bad_response_exception.dart';
part 'exceptions/invalid_credentials_exception.dart';
part 'exceptions/configuration_exception.dart';
part 'exceptions/storage_exception.dart';

sealed class ApiException implements Exception {
  const ApiException();
}
