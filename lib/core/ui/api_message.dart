import '../api/api_exception.dart';

String apiMessage(ApiException error) => switch (error) {
  NoConnectionException() =>
    'Нет соединения. Проверьте сеть и повторите запрос.',
  UnauthorizedException() => 'Сессия закончилась. Войдите снова.',
  NotFoundException() => 'Запись больше недоступна. Вернитесь к списку.',
  ClientException(:final status) => 'Запрос отклонён (HTTP $status).',
  ServerException(:final status) => 'Сервер недоступен (HTTP $status).',
  BadResponseException() => 'Не удалось прочитать ответ сервера.',
  InvalidCredentialsException() => 'Проверьте адрес и пароль.',
  ConfigurationException() =>
    'Укажите адрес сервера поездок или откройте деморежим.',
  StorageException() =>
    'Не удалось прочитать или сохранить данные на устройстве.',
};
