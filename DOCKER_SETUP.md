# Setup do Subly com Docker + MySQL + Stripe

## ✅ O que foi configurado

### 1. **Docker + MySQL**
- ✅ `docker-compose.yml` - MySQL rodando em porta `3307` (localhost)
- ✅ `Dockerfile` - Imagem PHP 8.3 (para referência futura)
- ✅ `.dockerignore` - Arquivos ignorados no build
- ✅ `docker/entrypoint.sh` - Script de inicialização

### 2. **Banco de Dados**
- ✅ MySQL Server 8.0 rodando em Docker
- ✅ Banco `subly` criado automaticamente
- ✅ Usuário `root` com senha `secret` com permissões globais

### 3. **Migrations Executadas**
```bash
✅ Users table (with 2FA columns)
✅ Cache table
✅ Jobs table
✅ Cashier customers columns (Stripe integration)
✅ Subscriptions table
✅ Subscription items table
✅ Meter ID columns (usage-based billing)
```

### 4. **Laravel Cashier**
- ✅ `laravel/cashier` v16.5.0 instalado
- ✅ Trait `Billable` adicionado ao model `User`
- ✅ APP_KEY gerado e armazenado no `.env`

---

## 📋 Estado Atual do `.env`

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3307
DB_DATABASE=subly
DB_USERNAME=root
DB_PASSWORD=secret

STRIPE_KEY=pk_test_...          # Preencher com suas chaves
STRIPE_SECRET=sk_test_...       # Preencher com suas chaves
STRIPE_WEBHOOK_SECRET=whsec_... # Preencher após configurar Stripe CLI
CASHIER_CURRENCY=usd
```

---

## 🚀 Como Usar Agora

### **1. Subir apenas o MySQL (Abordagem do Gemini)**
```bash
cd /home/dg/projects/Subly

# Subir MySQL
docker compose up -d

# Verificar se está saudável
docker compose ps
```

### **2. Rodar Laravel em Desenvolvimento Local**
```bash
# Terminal 1: Servidor Laravel
php artisan serve --host=0.0.0.0 --port=8000

# Aplicação em: http://localhost:8000
```

### **3. Instalar dependências frontend (se não feito)**
```bash
npm install && npm run dev
```

---

## 🔌 Próximos Passos: Stripe CLI + Webhooks

### **Passo 1: Login no Stripe CLI**
```bash
# Fazer download: https://stripe.com/docs/stripe-cli
stripe login

# Vai pedir seu código de pareamento do dashboard do Stripe
# Copie o código que aparecer em: https://dashboard.stripe.com/stripecli
```

### **Passo 2: Configurar Webhooks Locais**
```bash
# Terminal 2 (novo terminal, deixar rodando)
stripe listen --forward-to http://127.0.0.1:8000/stripe/webhook

# Vai gerar algo como:
# > Ready! Your webhook signing secret is: whsec_test_xxxxxxxxxxxxxxxx
```

### **Passo 3: Adicionar ao `.env`**
```env
STRIPE_WEBHOOK_SECRET=whsec_test_xxxxxxxxxxxxxxxx
```

### **Passo 4: Obter Chaves de API**
1. Acesse: https://dashboard.stripe.com/apikeys
2. Na seção **Standard Keys**:
   - Copie **Publishable key** → `STRIPE_KEY=pk_test_...`
   - Copie **Secret key** → `STRIPE_SECRET=sk_test_...`

3. Atualize `.env`:
```env
STRIPE_KEY=pk_test_xxxxxxxxxxxxxxxx
STRIPE_SECRET=sk_test_xxxxxxxxxxxxxxxx
STRIPE_WEBHOOK_SECRET=whsec_test_xxxxxxxxxxxxxxxx
```

---

## 📦 Arquivos Criados

| Arquivo | Descrição |
|---------|-----------|
| `Dockerfile` | Imagem PHP 8.3-CLI com extensões |
| `docker-compose.yml` | Apenas MySQL (abordagem recomendada) |
| `docker/entrypoint.sh` | Script de inicialização automática |
| `.dockerignore` | Arquivos ignorados no build Docker |
| `DOCKER_SETUP.md` | Este arquivo |

---

## 🐛 Troubleshooting

### MySQL não conecta
```bash
# Aguardar 10-15 segundos após docker compose up
# Ver logs:
docker compose logs mysql

# Reiniciar limpo:
docker compose down -v
docker compose up -d
```

### Porta 3307 já em uso
```bash
# Encontrar o processo:
lsof -i :3307

# Usar outra porta no docker-compose.yml:
ports:
  - '3308:3306'  # Mudar para 3308 e atualizar DB_PORT=3308 no .env
```

### Erro de autoloader do Cashier
```bash
# Regenerar autoloader:
composer dump-autoload -o
```

---

## 📊 Estrutura Docker

```
Subly (Local)
├── docker compose up -d  →  MySQL 8.0 (Docker)
│                           └─ Port 3307
└── php artisan serve     →  Laravel Dev Server
    └─ http://localhost:8000

stripe listen →  Webhooks locais para Stripe
```

---

## ✨ Próximas Implementações

- [ ] Criar modelos de Subscription, Plan, Invoice
- [ ] Implementar checkout Stripe
- [ ] Adicionar webhooks para payment_intent.succeeded
- [ ] Dashboard de faturas/assinaturas
- [ ] Testes Pest.php para Cashier

---

**Última atualização:** 25/03/2026
**Status:** ✅ Pronto para desenvolvimento

