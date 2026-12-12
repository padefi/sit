
# ==========================================
# ETAPA 1: PHP 8.2 + APACHE + COMPOSER
# ==========================================
FROM php:8.2-apache AS php-base

WORKDIR /var/www/html

# Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Dependencias del sistema y extensiones PHP
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    unzip \
    libzip-dev \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libicu-dev \
    libxml2-dev \
    libonig-dev \
    $PHPIZE_DEPS \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
        pdo_mysql \
        bcmath \
        exif \
        zip \
        gd \
        intl \
        mbstring \
        pcntl \
        opcache \
        sockets \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Configuración Apache
COPY docker/apache/000-default.conf /etc/apache2/sites-available/000-default.conf
COPY docker/entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod +x /usr/local/bin/docker-entrypoint.sh
RUN a2enmod rewrite headers

# Copiar dependencias Composer
COPY composer.json composer.lock ./

RUN composer install \
    --no-dev \
    --no-interaction \
    --prefer-dist \
    --optimize-autoloader \
    --no-scripts

# Copiar aplicación
COPY . .

RUN rm -f bootstrap/cache/packages.php bootstrap/cache/services.php

# Registrar paquetes de Laravel
RUN composer dump-autoload --no-dev --optimize --no-scripts

# Permisos
RUN mkdir -p \
    storage/framework/cache/data \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    storage/app/public \
    bootstrap/cache \
    vendor/mpdf/mpdf/tmp/mpdf \
    && chown -R www-data:www-data storage bootstrap/cache \
    && chown -R www-data:www-data vendor/mpdf/mpdf/tmp \
    && chmod -R 775 vendor/mpdf/mpdf/tmp


# ==========================================
# ETAPA 2: COMPILACIÓN FRONTEND
# ==========================================
FROM node:20-alpine AS frontend

WORKDIR /app

COPY package*.json ./

RUN if [ -f package-lock.json ]; then \
        npm ci; \
    else \
        npm install; \
    fi

COPY . .

# Ziggy se instala mediante Composer
COPY --from=php-base /var/www/html/vendor ./vendor

ARG VITE_REVERB_APP_KEY=local-reverb-key
ARG VITE_REVERB_HOST=localhost
ARG VITE_REVERB_PORT=8081
ARG VITE_REVERB_SCHEME=http

ENV VITE_REVERB_APP_KEY=${VITE_REVERB_APP_KEY}
ENV VITE_REVERB_HOST=${VITE_REVERB_HOST}
ENV VITE_REVERB_PORT=${VITE_REVERB_PORT}
ENV VITE_REVERB_SCHEME=${VITE_REVERB_SCHEME}

RUN npm run build


# ==========================================
# ETAPA 3: APLICACIÓN FINAL
# ==========================================
FROM php-base AS app

COPY --from=frontend /app/public/build ./public/build

EXPOSE 80

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["apache2-foreground"]
