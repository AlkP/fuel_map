# Контекст проекта: Fuel Map (Карта АЗС)

## Обзор проекта
Монолитное веб-приложение на **Ruby on Rails 8** для сбора, хранения и отображения на интерактивной карте данных о наличии и стоимости топлива на АЗС (источник данных: `toplivo.rk.gov.ru`).

## Технологический стек
* **Язык и фреймворк:** Ruby 3.4.5, Ruby on Rails 8
* **База данных:** PostgreSQL 18 (используется единая БД для `primary`, `cache`, `queue` и `cable`)
* **Фронтенд:** Hotwire (Turbo + Stimulus), Tailwind CSS, сборка JS/TS через `esbuild`
* **Скрапинг:** гем `ferrum` (управление headless Chromium для обхода 5-секундной DDoS-защиты / WAF)
* **Фоновые задачи и кэш:** Solid Queue, Solid Cache

## Архитектура и окружение (Важно!)
1. **Изоляция секретов:** В IDE открыта директория `back_front/`. Файлы `.env` и `docker-compose.yml` намеренно вынесены на уровень выше (`../`).
    * **Запрещено** создавать `.env` внутри `back_front/` или хардкодить пароли/ключи в коде и `config/database.yml`.
    * Все настройки подключения берутся из переменных окружения (`DATABASE_URL`, `POSTGRES_*`, `BROWSER_PATH`).
2. **Docker (режим разработки):**
    * Приложение запускается в контейнере `web` с примонтированной папкой `./back_front:/rails` (изменения в коде подхватываются без пересборки образа).
    * Веб-сервер внутри контейнера слушает `0.0.0.0:3000` (через `bin/dev` в `Procfile.dev`).
    * Chromium установлен в контейнере по пути `ENV['BROWSER_PATH']` (`/usr/bin/chromium`). При запуске `Ferrum::Browser` обязательно передавать опции `'no-sandbox': nil`, `'disable-dev-shm-usage': nil` и `'user-data-dir': '/tmp/chromium-profile'` (контейнер работает от непривилегированного пользователя `rails`).

## Выполнение команд
Если терминал открыт на хост-машине, все команды Rails/Bundle/Yarn выполняются из родительской директории (`../`) через Docker Compose:
* Консоль Rails: `docker compose exec web bin/rails console`
* Миграции БД: `docker compose exec web bin/rails db:migrate`
* Генераторы Rails: `docker compose exec web bin/rails generate ...`
* Запуск тестов: `docker compose exec web bin/rails test`
* Установка новых гемов/пакетов требует пересборки: `docker compose up -d --build --no-deps web`

## Доменная логика и скрапинг
* **Сервис парсинга:** `app/services/toplivo_scraper_service.rb`
* **Алгоритм получения данных:**
    1. Открытие главной страницы `https://rk.gov.ru` через `Ferrum` и ожидание исчезновения заглушки WAF (`Система защиты веб-приложений`).
    2. Запрос списка координат и ID станций: `GET /api/public/map?fuelTypes=[...]`.
    3. Пакетная загрузка деталей по каждой станции внутри той же браузерной сессии (`Promise.all`): `GET /api/public/azs/{id}`.
* **Признак доступности топлива:** В ответе `/api/public/azs/{id}` конкретный вид топлива считается доступным (`available: true`), если хотя бы один из флагов `payByCash`, `payByCard` или `payByTalon` равен `true`.

## Соглашения по разработке
* Бизнес-логику и интеграции выносить в сервисные объекты (`app/services/`).
* Тяжёлые операции (парсинг через браузер) выполнять только в фоновых задачах (`app/jobs/`), никогда в цикле HTTP-запроса контроллера.
* Для интерактивности на фронтенде использовать Stimulus-контроллеры (`app/javascript/controllers/`) и стандартные утилиты Tailwind CSS.
* При написании кода придерживаться идиоматичного Rails 8 (Strong Parameters, RESTful-роутинг, отсутствие N+1 запросов).
