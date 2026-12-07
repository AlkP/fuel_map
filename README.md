# Обработка карты наличия топлива в Крыму

## Адреса сервисов

*ВАЖНО* когда страница загрузилась или перегрузилась - нужно кликнуть в любое место карты чтобы браузер разрешил проигрывать звук

**Веб-приложение (Rails):** http://localhost

## Запуск

```shell
# учётные данные задаются в файле `.env`, скопировать пример
cp .env.example .env

# Собрать и запустить весь стек целиком (БД + Rails с Chromium)
docker compose up --build -d

# Обратите внимание на переменную `TOPLIVO_BASE_URL` если министерство топлива потушит свой сервис
# можно воспользоваться внутренним сервисом с тестовыми данными
# / полная визуализация всех процессов /
```

## Тесты
```shell
# Запуск тестов RSpec
docker compose exec web bundle exec rspec
# Запустить тесты (RSpec) для сервиса-заглушки на Sinatra
docker compose exec fuel_stub bundle exec rspec
```

## Обновление

```shell
# Применить изменения в .env или docker-compose.yml (быстро пересоздаст контейнер без пересборки образа)
docker compose up -d

# Пересобрать образ web и перезапустить контейнер
# (если поменяли Dockerfile, добавили новый гем в Gemfile или пакет в package.json; БД не перезагружается)
docker compose up -d --build --no-deps web
```

## Консоль и логи

```shell
# Войти в интерактивную консоль Rails
docker compose exec web bin/rails console
# выполните в консоле, если в браузере заиграла музыка то сигнализация об изменении карты топлива отработала успешно
ActionCable.server.broadcast("fuel_map_channel", { action: "test_message" })

# Войти в оболочку bash внутри контейнера web (для запуска генераторов, тестов и т.д.)
docker compose exec web bash

# Войти в консоль базы данных PostgreSQL
docker compose exec db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"'

# Посмотреть логи приложения в реальном времени
docker compose logs -f web
```

## Миграции базы данных

При запуске контейнера `web` автоматически выполняется команда `bundle exec rails db:prepare` — она проверяет наличие БД и накатывает все неприменённые миграции.

Если вы создали новую миграцию уже во время работы контейнера (без его перезапуска), примените её вручную:

```shell
# Накатить новые миграции внутри запущенного контейнера web
docker compose exec web bin/rails db:migrate
```

## Остановка и удаление

```shell
# Остановить сервисы, но сохранить контейнеры и все данные (быстрый запуск обратно через docker compose start)
docker compose stop

# Остановить и удалить контейнеры и сеть (данные БД в ~/postgres_data останутся нетронутыми)
docker compose down

# Полный сброс: остановить, удалить контейнеры, встроенные volumes и физическую папку с данными PostgreSQL
docker compose down -v
```
