#!/bin/bash

# Subly Development Helper
# Usage: ./dev.sh [command]

set -e

COMMAND="${1:-help}"

case "$COMMAND" in
    start)
        echo "🚀 Iniciando Subly..."
        docker compose up -d
        echo "✅ MySQL rodando em 127.0.0.1:3307"
        echo ""
        echo "Execute em outro terminal:"
        echo "  php artisan serve --host=0.0.0.0 --port=8000"
        ;;

    stop)
        echo "⛔ Parando containers..."
        docker compose down
        echo "✅ Pronto"
        ;;

    restart)
        $0 stop
        $0 start
        ;;

    logs)
        docker compose logs -f mysql
        ;;

    migrate)
        echo "🔄 Rodando migrations..."
        php artisan migrate
        ;;

    seed)
        echo "🌱 Executando seeders..."
        php artisan db:seed
        ;;

    fresh)
        echo "🔄 Refresh database..."
        docker compose down -v
        docker compose up -d
        sleep 20
        php artisan migrate --fresh
        ;;

    serve)
        echo "🌐 Laravel server em http://localhost:8000"
        php artisan serve --host=0.0.0.0 --port=8000
        ;;

    test)
        echo "🧪 Executando testes..."
        php artisan test
        ;;

    tinker)
        echo "🎮 Abrindo Tinker..."
        php artisan tinker
        ;;

    db-status)
        echo "📊 Status do banco de dados:"
        docker compose ps mysql
        ;;

    db-cli)
        echo "🔌 Conectando ao MySQL..."
        docker compose exec mysql mysql -u root -psecret -D subly
        ;;

    *)
        echo "Subly Development Helper"
        echo ""
        echo "Comandos disponíveis:"
        echo "  start          - Inicia MySQL no Docker"
        echo "  stop           - Para todos os containers"
        echo "  restart        - Reinicia containers"
        echo "  logs           - Ver logs do MySQL"
        echo "  migrate        - Rodar migrations"
        echo "  seed           - Executar seeders"
        echo "  fresh          - Reset completo do banco"
        echo "  serve          - Rodar Laravel dev server"
        echo "  test           - Executar testes Pest"
        echo "  tinker         - REPL interativa"
        echo "  db-status      - Ver status do MySQL"
        echo "  db-cli         - Conectar ao MySQL CLI"
        echo ""
        echo "Exemplo:"
        echo "  ./dev.sh start"
        echo "  ./dev.sh serve"
        ;;
esac

