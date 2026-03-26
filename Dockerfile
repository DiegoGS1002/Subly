FROM php:8.3-cli

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    libzip-dev \
    default-mysql-client \
    nodejs \
    npm \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install PHP extensions
RUN docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /var/www

# Copy composer files first for better layer caching
COPY composer.json composer.lock ./
RUN composer install --no-scripts --no-autoloader --no-interaction --prefer-dist

# Copy package files for npm cache
COPY package*.json ./
RUN npm ci

# Copy the rest of the application
COPY . .

# Finalize autoloader and build frontend assets
RUN composer dump-autoload --optimize \
    && npm run build \
    && chmod +x /var/www/docker/entrypoint.sh

EXPOSE 8000

ENTRYPOINT ["/var/www/docker/entrypoint.sh"]

