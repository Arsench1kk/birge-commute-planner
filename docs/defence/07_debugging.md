# Отладка — типовые planted defects

Ошибочные фрагменты ниже — упражнения. Варианты для `ApiClient` и `CatalogueCache` привязаны к существующим файлам. Фрагменты фич упрощают существующие точки реализации и выделяют проверяемое правило. Эти примеры не являются зафиксированной трассировкой реального падения. [Задания](06_live_coding.md)

## 1. Целая координата падает при парсинге

**Симптом и причина.** В наборе Photon объект с координатой `77` вызывает TypeError. Прямой cast требует double, а JSON-декодер дал int.

```dart
// Ошибка
final longitude = coordinates[0] as double;
// Исправление
final longitude = readField('coordinates[0]', () => (coordinates[0] as num).toDouble());
```

**Как найти.** Открой первый свой frame в `GeoPoint.fromJson`, проверь runtimeType значения. **Тест.** Подай `[77, 43.24]` и сравни обе координаты. Дополнительный тест строки ждёт ошибку с именем поля.

## 2. 503 выглядит как пустой успешный список

**Симптом и причина.** UI не предлагает Retry. Notifier проглотил исключение и оставил пустой список.

```dart
// Ошибка
try {
  items = await repository.getAll();
} catch (_) {}
// Исправление
try {
  items = await repository.getAll();
} on ApiException catch (failure) {
  error = failure;
} finally {
  loading = false;
  notifyListeners();
}
```

**Как найти.** Настрой fake на `ServerException(503)`, сравни состояние notifier с Network результатом. **Тест.** Widget-тест находит текст 503 и Retry, второй запрос отдаёт данные. Notify после dispose дополнительно защищается отдельным lifecycle guard.

## 3. После выхода появляется ошибка контекста

**Симптом и причина.** Пользователь вернулся назад, API завершился, старый widget вызвал Navigator после dispose.

```dart
// Ошибка
final saved = await notifier.save(draft);
Navigator.of(context).pop(saved);
// Исправление
final saved = await notifier.save(draft);
if (!context.mounted || saved == null) return;
Navigator.of(context).pop(saved);
```

**Как найти.** Временно задержи ответ фейка и уйди со страницы до завершения. **Тест.** Widget-тест удаляет форму, завершает Future и проверяет `tester.takeException()`. Для notifier отдельный тест завершает запрос после dispose.

## 4. Новый запрос затёрт старым

**Симптом и причина.** После быстрого поиска Satpayev на экране снова результат Abay. Первый ответ завершился позже второго.

```dart
// Ошибка
items = await repository.search(query);
// Исправление
final generation = ++searchGeneration;
final next = await repository.search(query);
if (disposed || generation != searchGeneration) return;
items = next;
```

**Как найти.** Задай два Completer и заверши их в обратном порядке. **Тест.** Notifier сохраняет данные последнего запроса и не переводит экран в ошибку из устаревшего. Проверяй и failure-ветку.

## 5. Список не перестраивается

**Симптом и причина.** Запись появилась в notifier, но UI обновляется только при возвращении на экран. В build используется read.

```dart
// Ошибка
final items = context.read<CommutesNotifier>().items;
// Исправление
final items = context.watch<CommutesNotifier>().items;
```

**Как найти.** Напечатай в debug момент изменения state и момент build. **Тест.** После изменения notifier и `pump` тест видит новую карточку без повторной навигации. Для маленького счётчика отдельно проверь select.

## 6. Запрос повторяется при каждом build

**Симптом и причина.** Скролл или обновление темы создаёт ещё один GET. Future стартует внутри build.

```dart
// Ошибка
Widget build(BuildContext context) => FutureBuilder(future: repository.getAll(), builder: render);
// Исправление
Widget build(BuildContext context) => renderState(context.watch<CommutesNotifier>());
```

**Как найти.** Открой DevTools Network или счётчик обращений в fake. **Тест.** При нескольких rebuild после первичной загрузки количество GET остаётся 1. Загрузку запускает notifier при создании либо lifecycle/явное действие с подходящим guard.

## 7. Кеш не пережил очищение временных файлов

**Симптом и причина.** После kill или очистки кешей офлайн-выдача исчезает. Данные положили в системную временную папку.

```dart
// Ошибка
final cache = CatalogueCache(directory: getTemporaryDirectory);
// Исправление
final cache = CatalogueCache(directory: getApplicationDocumentsDirectory);
```

**Как найти.** Проверь путь, который передаётся в конструктор. **Тест.** Запиши данные, создай новый Cache с той же Documents-папкой и прочитай их при no connection. Проверь отдельно другой query и повреждённый файл.

## 8. POST с 200 считается успешным

**Симптом и причина.** Сервер ответил неожиданным статусом, а вызов прошёл. Ожидаемые коды перепутаны.

```dart
// Ошибка
_send('POST', path, body: body, expected: const {200});
// Исправление
_send('POST', path, body: body, expected: const {201});
```

**Как найти.** Сравни контракт Postman и `ApiClient.post`. **Тест.** В текущем `api_client_test.dart` MockClient возвращает 200 на POST, а вызов ожидает `BadResponseException`.

## 9. Токен уходит в публичный каталог

**Симптом и причина.** MockClient видит заголовок Authorization при запросе Photon. Публичный клиент случайно создали с приватной настройкой.

```dart
// Ошибка
final publicApi = ApiClient(transport, host: catalogueOrigin, secureStore: store, requiresSession: true);
// Исправление
final publicApi = ApiClient(transport, host: catalogueOrigin, secureStore: store);
```

**Как найти.** Посмотри настройку клиента в composition root и только факт наличия заголовка, без вывода значения. **Тест.** Текущий транспортный тест сравнивает публичный и приватный заголовки. После сборки добавь проверку инъекции.

## 10. Два сохранения при двойном нажатии

**Симптом и причина.** Появились две копии записи. Флаг busy выставляют после начала await.

```dart
// Ошибка
final saved = await repository.create(draft);
saving = true;
// Исправление
if (saving) return null;
saving = true;
notifyListeners();
try {
  return await repository.create(draft);
} finally {
  saving = false;
  notifyListeners();
}
```

**Как найти.** Задержи ответ, дважды нажми Save, посмотри число POST в DevTools. **Тест.** Completer удерживает первый вызов, fake фиксирует один create, кнопка доступна после завершения. При реализации дополни обработкой ошибок и guard после dispose.

## Как оформить реальную трассу

Сохрани точное сообщение, первый кадр из нашего проекта с путём, строкой и колонкой, шаги воспроизведения и вывод красного теста. Полный список экспериментальных ошибок храни здесь, а реальный запуск для R38 запиши отдельно в `docs/trace.md`.
