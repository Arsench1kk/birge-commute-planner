# Учебная трасса R38

В отдельном временном Dart-файле воспроизведён дефект прямого приведения первой координаты GeoJSON к `double`. Рабочий `GeoPoint` принимает `num` и явно преобразует его в `double`.

Первый кадр собственного кода указывает на строку `return coordinates.first as double;`. Dart JSON позволяет получить целое значение `77`, которому прямой cast к double не подходит. Тест модели подаёт целое и дробное значения, а также проверяет диагностическое имя поля при неправильном типе. [GeoPoint](../lib/features/locations/geo_point.dart) · [Тест модели](../test/features/locations/place_test.dart)

```text
Unhandled exception:
type 'int' is not a subtype of type 'double' in type cast
#0      readLongitude (file:///tmp/birge-planted-cast.dart:3:28)
#1      main (file:///tmp/birge-planted-cast.dart:7:3)
```
