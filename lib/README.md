Практична робота 11.1 Варіант 1 Менеджер користувачів

Flutter-додаток для роботи з REST API `https://jsonplaceholder.typicode.com/users`.

Реалізовано
- GET `/users` — список користувачів
- GET `/users/{id}` — деталі користувача
- POST `/users` — створення користувача
- PUT `/users/{id}` — редагування користувача
- DELETE `/users/{id}` — видалення користувача
- Пошук по імені
- Pull-to-refresh
- Skeleton loading
- Retry при помилках
- Карта з координатами `lat/lng` через `flutter_map`

Залежності
```yaml
http: ^1.6.0
flutter_map: ^8.2.2
latlong2: ^0.9.1
```

Запуск
```bash
flutter pub get
flutter run
```
