#!/bin/bash
# Quick Start Guide for Subly
# Este arquivo contém os comandos mais comuns para começar

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║              🚀 GUIA RÁPIDO - SUBLY                           ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Check if running from Subly root
if [ ! -f "docker-compose.yml" ]; then
    echo "❌ Execute este script do diretório raiz do Subly"
    exit 1
fi

echo "📋 COMANDOS RÁPIDOS:"
echo ""
echo "1️⃣  INICIAR DESENVOLVIMENTO (2 terminais)"
echo "   Terminal 1:"
echo "      ./dev.sh start"
echo ""
echo "   Terminal 2:"
echo "      ./dev.sh serve"
echo ""
echo "2️⃣  ACESSAR APLICAÇÃO"
echo "   http://localhost:8000"
echo ""
echo "3️⃣  RODAR MIGRATIONS"
echo "   ./dev.sh migrate"
echo ""
echo "4️⃣  CONECTAR AO MySQL"
echo "   ./dev.sh db-cli"
echo ""
echo "5️⃣  VER LOGS DO MySQL"
echo "   ./dev.sh logs"
echo ""
echo "6️⃣  PARAR TUDO"
echo "   ./dev.sh stop"
echo ""
echo "────────────────────────────────────────────────────────────────"
echo ""
echo "🔗 DOCUMENTAÇÃO COMPLETA:"
echo "   - SETUP_RESUMO.md (resumo visual)"
echo "   - DOCKER_SETUP.md (guia detalhado)"
echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║  ✨ Tudo pronto! Comece agora: ./dev.sh start                 ║"
echo "╚════════════════════════════════════════════════════════════════╝"

