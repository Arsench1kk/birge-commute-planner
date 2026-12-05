# Карта кода

Пути отсчитываются от `final_project/`. Первый раздел показывает общий код. Второй ведёт к реализации фич и точкам вызова. В State-частях виджетов содержатся контроллеры, формы и async-обработчики.

## Уже есть

| Путь | Класс и методы | Зависимости и вызовы | Что меняется при правке |
| --- | --- | --- | --- |
| [lib/core/api/api_client.dart](../../lib/core/api/api_client.dart) | `ApiClient`, `get`, `post`, `put`, `delete`, `_send`, `_check`, `_decode` | `http.Client`, `SecureStore`, типы ошибок. Тесты передают MockClient. Методы вызывают HTTP-репозитории. | Меняются сетевые правила обоих ресурсов. Проверь исходы по статусам, Bearer и тайм-аут. |
| [lib/core/api/api_exception.dart](../../lib/core/api/api_exception.dart) | `ApiException` и типы ошибок. `ClientException.status`, `ServerException.status`, `BadResponseException.message` | Исключения выбрасывают ApiClient и хранилища. Репозитории и UI различают их. | Новый подкласс требует проверить exhaustive switch сообщений и тесты ветки. |
| [lib/core/api/json_fields.dart](../../lib/core/api/json_fields.dart) | `Json`, `readField`, `parseResource` | `ApiException`. Фабрики моделей размечают поля, репозиторий добавляет имя ресурса. | Меняется диагностика неправильного типа и формат поля в ошибке. |
| [lib/core/api/transport.dart](../../lib/core/api/transport.dart) | `createTransport()` | `package:http`. Вызывается из composition root. | Меняется создаваемый HTTP-транспорт. Сетевые тесты сохраняют собственный MockClient. |
| [lib/core/storage/secure_store.dart](../../lib/core/storage/secure_store.dart) | `SecureStore`, `readToken`, `hasSession`, `saveToken`, `clear` | `FlutterSecureStorage`. Токен читает ApiClient. Сессию сохраняет Account. | Смена имени ключа меняет совместимость с сохранённой сессией. Ошибка платформы даёт `StorageException`. |
| [lib/core/storage/catalogue_cache.dart](../../lib/core/storage/catalogue_cache.dart) | `CatalogueCache`, `read(query)`, `write(query, response)`, `_file` | Documents, `dart:io`, JSON. Функцию папки можно подменить в тесте. Точка вызова — HttpLocationsRepository. | Смена ключа, имени или формата влияет на кеш после перезапуска и offline fallback. |
| [lib/core/storage/settings_store.dart](../../lib/core/storage/settings_store.dart) | `SettingsStore`, `open`, `dark`, `defaultQuery`, `photo`, `saveDark`, `saveQuery`, `savePhoto` | SharedPreferences и Documents. Account загружает настройки до построения темы и сохранять их при изменении. | Смена ключа сбрасывает видимое значение. Изменение порядка записи файла и имени влияет на сохранность фото. |
| [test/core/api/api_client_test.dart](../../test/core/api/api_client_test.dart) | Четыре теста транспорта с MockClient | Создают ApiClient, подменяют secure storage, моделируют статусы и исключения. | Быстро выявляет регресс в HTTP, декодировании и изоляции токена. |
| [tool/check_layers.sh](../../tool/check_layers.sh) | Проверка мест импорта `package:http` | Запускается из консоли. Проверяет `lib/`. | Меняет структурный барьер курса. |
| [mock/db.seed.json](../../mock/db.seed.json), [tool/mock.sh](../../tool/mock.sh) | Пустой ресурс `commute-plans` и запуск JSON Server | Скрипт создаёт локальную копию базы. К ней обращается импортированная Postman коллекция. | Меняет локальные тестовые данные и адрес. Изменения в базе пользователя хранит отдельный игнорируемый файл. |

## Точки входа фич

| Путь | Класс и рабочие методы | Кто вызывает и что изменится |
| --- | --- | --- |
| `lib/main.dart`, `lib/core/env.dart` | `main`, `Env.useFakes`, host и имя окружения | Старт приложения. Выбор зависимостей, авторизованных маршрутов и режима защиты. |
| `lib/features/locations/place.dart`, `geo_point.dart` | `Place.fromJson`, `toJson`, `copyWith`, `key`, `GeoPoint.fromJson` | Парсер каталога и экран деталей. Изменение геометрии или идентификатора влияет на модель объединения. |
| `lib/features/locations/locations_repository.dart`, `http_locations_repository.dart`, `fake_locations_repository.dart` | `search(query)` и результат с признаком stale | Notifier вызывает по запросу пользователя. Здесь живут URI Photon, кеш и воспроизводимые фейки. |
| `lib/features/locations/locations_notifier.dart`, `locations_screen.dart`, `location_details_screen.dart` | `search`, `retry`, выбор точки | Ввод управляет запросом, переходы показывают состояние и возвращают выбранный объект. |
| `lib/features/commutes/commute_plan.dart`, `commute_details.dart` | `fromJson`, `toJson`, `copyWith`, `runsOn`, объединение по OSM key | CRUD-репозиторий, недельный экран, экран деталей. Здесь меняют правила расписания и объединения. |
| `lib/features/commutes/commutes_repository.dart`, `http_commutes_repository.dart`, `fake_commutes_repository.dart` | `getAll`, `getById`, `create`, `update`, `delete` | Notifier передаёт операции. Правка затрагивает JSON-контракт и статусы, тесты должны покрыть обе реализации. |
| `lib/features/commutes/commutes_notifier.dart`, `commutes_screen.dart`, `commute_form_screen.dart`, `commute_details_screen.dart`, `weekly_schedule_screen.dart` | `load`, `save`, `delete`, фильтр, счётчик и состояние формы | Пользователь и Provider. Изменения в notifier влияют на все подписанные экраны, правка формы касается ввода и PopScope. |
| `lib/features/account/account_repository.dart`, `account_notifier.dart`, `login_screen.dart`, `settings_screen.dart`, `about_screen.dart` | Восстановление сессии, вход, выход, смена настроек | Auth gate и настройки. Затрагивает доступ к приватным маршрутам, тему, фото и метаданные. |
| `lib/core/ui/api_message.dart`, `lib/core/ui/resource_view.dart` | Exhaustive `apiMessage` и четыре состояния списка | Экраны вызывают при ошибке или загрузке. Новая категория ошибки должна получить собственное сообщение. |

Для первого просмотра открой ApiClient, тест и карту. Для упражнения по экрану добавь один notifier, его виджет и ближайший тест рядом с соответствующей фичей.
