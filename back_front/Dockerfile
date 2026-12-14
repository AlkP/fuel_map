# syntax=docker/dockerfile:1
ARG RUBY_VERSION=3.4.13
FROM docker.io/library/ruby:$RUBY_VERSION-slim

WORKDIR /rails

# Системные пакеты + Chromium для Ferrum + инструменты сборки
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential \
      curl \
      git \
      libpq-dev \
      libvips \
      libyaml-dev \
      node-gyp \
      pkg-config \
      postgresql-client \
      python-is-python3 \
      chromium \
      chromium-driver \
      fonts-liberation && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Установка Node.js 25.8.0 и Yarn 1.22.22 (как в вашем основном Dockerfile)
ARG NODE_VERSION=25.8.0
ARG YARN_VERSION=1.22.22
ENV PATH=/usr/local/node/bin:$PATH
RUN curl -sL https://github.com/nodenv/node-build/archive/master.tar.gz | tar xz -C /tmp/ && \
    /tmp/node-build-master/bin/node-build "${NODE_VERSION}" /usr/local/node && \
    npm install -g yarn@$YARN_VERSION && \
    rm -rf /tmp/node-build-master

ENV RAILS_ENV="development" \
    BUNDLE_PATH="/usr/local/bundle" \
    BROWSER_PATH="/usr/bin/chromium"

# Копируем зависимости и ставим их при первой сборке
COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY package.json yarn.lock* ./
RUN yarn install

EXPOSE 3000

# При старте готовим БД и запускаем bin/dev (Rails + esbuild + Tailwind watch)
CMD ["bash", "-c", "rm -f tmp/pids/server.pid && bundle exec rails db:prepare && ./bin/dev"]
