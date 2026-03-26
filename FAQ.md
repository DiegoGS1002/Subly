# FAQ - Perguntas Frequentes

Respostas para as dúvidas mais comuns sobre o Subly.

## 📚 Geral

### O que é Subly?

Subly é uma plataforma SaaS moderna para gerenciamento de assinaturas recorrentes com integração nativa do Stripe. Permite gerenciar clientes, planos, assinaturas e faturas de forma intuitiva.

### Qual é o stack tecnológico?

- **Backend:** Laravel 13, Livewire 4, Laravel Cashier
- **Frontend:** Flux UI, Tailwind CSS, Alpine.js
- **Banco de Dados:** MySQL 8.0
- **Infraestrutura:** Docker, Docker Compose
- **Testes:** Pest.php

### Qual é a licença?

Subly é licenciado sob a licença MIT. Veja [LICENSE](LICENSE) para detalhes completos.

### Posso usar em produção?

Sim! O projeto foi projetado com melhores práticas de produção em mente. Certifique-se de:
- Configurar HTTPS
- Usar variáveis de ambiente seguras
- Fazer backup regular do banco de dados
- Monitorar logs
- Aplicar patches de segurança regularmente

---

## 🚀 Instalação e Setup

### Como faço para começar?

Siga o guia em [README.md](README.md) ou use o `QUICKSTART.sh`:

```bash
./QUICKSTART.sh
```

### Posso instalar sem Docker?

Sim, mas não é recomendado para desenvolvimento. Se preferir:

1. Instale MySQL 8.0 localmente
2. Configure `.env` com suas credenciais
3. Rode `php artisan migrate`

### Qual versão do PHP é necessária?

PHP 8.3 ou superior. Verifique com:

```bash
php --version
```

### Onde encontro o guia de setup?

Temos vários guias:
- [README.md](README.md) - Começar rápido
- [DOCKER_SETUP.md](DOCKER_SETUP.md) - Setup Docker detalhado
- [README_SETUP.md](README_SETUP.md) - Guia técnico
- [QUICKSTART.sh](QUICKSTART.sh) - Instruções rápidas

---

## 🐳 Docker

### Como iniciar os containers?

```bash
# Usando o helper
./dev.sh start

# Ou Docker Compose
docker compose up -d
```

### Posso mudar a porta do MySQL?

Sim! Edite `docker-compose.yml`:

```yaml
services:
  mysql:
    ports:
      - '3308:3306'  # Mude de 3307 para 3308
```

Depois atualize `.env`:

```env
DB_PORT=3308
```

### Como posso acessar o MySQL dentro do container?

```bash
./dev.sh db-cli

# Ou
docker compose exec mysql mysql -u root -psecret -D subly
```

### Como faço backup do banco de dados?

```bash
# Criar backup
docker compose exec mysql mysqldump -u root -psecret subly > backup.sql

# Restaurar backup
docker compose exec mysql mysql -u root -psecret subly < backup.sql
```

### Como faço reset completo do banco?

```bash
./dev.sh fresh

# Ou
docker compose down -v
docker compose up -d
php artisan migrate
```

⚠️ **AVISO:** Isso delete todos os dados!

---

## 🔌 Stripe Integration

### Como integrar o Stripe?

1. Crie uma conta em [stripe.com](https://stripe.com)
2. Obtenha as chaves em [https://dashboard.stripe.com/apikeys](https://dashboard.stripe.com/apikeys)
3. Adicione ao `.env`:
   ```env
   STRIPE_KEY=pk_test_...
   STRIPE_SECRET=sk_test_...
   ```

### Como configurar webhooks?

1. Instale Stripe CLI: https://stripe.com/docs/stripe-cli
2. Execute:
   ```bash
   stripe login
   stripe listen --forward-to http://127.0.0.1:8000/stripe/webhook
   ```
3. Copie o `whsec_...` que aparecer e adicione ao `.env`:
   ```env
   STRIPE_WEBHOOK_SECRET=whsec_test_...
   ```

### Qual é a diferença entre modo teste e produção?

- **Modo Teste:** Use `pk_test_` e `sk_test_` para testar sem cobrar
- **Modo Produção:** Use `pk_live_` e `sk_live_` (CUIDADO: cobra de verdade!)

Nunca commita chaves de produção no Git!

### Como testar pagamentos?

Use os números de cartão de teste do Stripe:
- **Cartão bem-sucedido:** 4242 4242 4242 4242
- **Cartão recusado:** 4000 0000 0000 0002
- **Data:** Qualquer data futura
- **CVC:** Qualquer 3 dígitos

### O Webhook não está funcionando

1. Verifique se o Stripe CLI está rodando
2. Confirme que está apontando para `http://127.0.0.1:8000/stripe/webhook`
3. Verifique os logs: `./dev.sh logs`
4. Verifique o Stripe Dashboard para eventos falhados

---

## 🧪 Testes

### Como rodar os testes?

```bash
# Todos
php artisan test

# Apenas features
php artisan test tests/Feature

# Apenas unitários
php artisan test tests/Unit

# Com output detalhado
php artisan test --verbose

# Com coverage
php artisan test --coverage
```

### Como escrever um novo teste?

```php
<?php

namespace Tests\Feature;

use Tests\TestCase;

class MyFeatureTest extends TestCase
{
    public function test_my_feature_works()
    {
        $response = $this->get('/my-route');
        $response->assertStatus(200);
    }
}
```

### Os testes estão falhando

1. Verifique se o MySQL está rodando: `./dev.sh db-status`
2. Rode migrations: `php artisan migrate`
3. Limpe cache: `php artisan cache:clear`
4. Tente novamente

---

## 📦 Dependências

### Como adicionar uma nova dependência PHP?

```bash
composer require nome/do-pacote

# Ou para dev
composer require --dev nome/do-pacote-dev
```

### Como adicionar uma dependência Node.js?

```bash
npm install nome-do-pacote

# Ou para dev
npm install --save-dev nome-do-pacote
```

### Como atualizar dependências?

```bash
# PHP
composer update

# Node
npm update
```

### Recebi um aviso de segurança

1. Atualize tudo:
   ```bash
   composer update
   npm update
   ```
2. Verifique vulnerabilidades:
   ```bash
   composer audit
   npm audit
   ```
3. Corrija os problemas

---

## 🔐 Segurança

### Como resetar a APP_KEY?

```bash
php artisan key:generate
```

⚠️ Isso invalida todas as sessions!

### Como habilitar 2FA?

2FA está integrado via Laravel Fortify. Está habilitado por padrão.

### Como mudei a senha e não consigo entrar?

1. Conecte ao MySQL: `./dev.sh db-cli`
2. Execute:
   ```sql
   UPDATE users SET password = '$2y$12$...seu-hash-bcrypt' WHERE email = 'seu@email.com';
   ```

Gere um hash com:
```php
php artisan tinker
echo bcrypt('sua-nova-senha');
```

### Como faço para auditar logs de segurança?

Os logs estão em `storage/logs/laravel.log`:

```bash
tail -f storage/logs/laravel.log
```

---

## 💾 Banco de Dados

### Como criei uma migration?

```bash
php artisan make:migration create_minha_tabela

# Com model
php artisan make:model NomeModel -m
```

### Como criei um seeder?

```bash
php artisan make:seeder NomeSeeder

# Rodar
php artisan db:seed
```

### Como faço rollback de migrations?

```bash
# Última
php artisan migrate:rollback

# Tudo
php artisan migrate:reset

# Refazer tudo
php artisan migrate:refresh
```

### Recebi erro "Base table or view already exists"

Já existe uma migration aplicada. Use `refresh`:

```bash
php artisan migrate:refresh --seed
```

---

## 🛠️ Desenvolvimento

### Como debug a aplicação?

1. Adicione `dd()` em qualquer lugar:
   ```php
   dd($variavel);
   ```

2. Use o Tinker:
   ```bash
   php artisan tinker
   >>> User::first()
   ```

3. Ative debug no `.env`:
   ```env
   APP_DEBUG=true
   ```

### Como criei um novo controlador?

```bash
php artisan make:controller NomeController -r

# Com model
php artisan make:controller NomeController -r -m NomeModel
```

### Como criei um novo modelo?

```bash
php artisan make:model NomeModel

# Com migration
php artisan make:model NomeModel -m

# Com factory e migration
php artisan make:model NomeModel -mf
```

### Como criei um novo componente Livewire?

```bash
php artisan make:livewire nome-componente
```

---

## 📱 Frontend

### Como faço build de assets?

```bash
# Development (watch)
npm run dev

# Production
npm run build
```

### Vite não está atualizando

1. Pare o servidor
2. Limpe cache:
   ```bash
   npm run build
   ```
3. Reinicie

### Como adiciono novos estilos?

Edite `resources/css/app.css`:

```css
@import "tailwindcss/base";
@import "tailwindcss/components";
@import "tailwindcss/utilities";

/* Seus estilos aqui */
```

---

## 🚀 Deployment

### Como faço deploy em produção?

1. Configure variáveis de ambiente
2. Rode migrations: `php artisan migrate --force`
3. Compile assets: `npm run build`
4. Configure SSL/HTTPS
5. Configure backups automáticos

### Qual é o requisito mínimo de servidor?

- **CPU:** 2 cores
- **RAM:** 2GB mínimo (4GB recomendado)
- **Armazenamento:** 20GB
- **Banda:** 1Mbps

### Como faço deploy com Docker?

```bash
# Build imagem
docker build -t subly:latest .

# Rodar
docker run -d \
  --name subly \
  -p 8000:8000 \
  -e APP_KEY=base64:... \
  -e DB_HOST=mysql \
  subly:latest
```

---

## 🐛 Problemas Comuns

### "Port already in use"

Encontre o processo:
```bash
lsof -i :8000
kill -9 PID
```

Ou mude a porta:
```bash
php artisan serve --port=8001
```

### "Connection refused"

1. Verifique se MySQL está rodando: `./dev.sh db-status`
2. Verifique credenciais no `.env`
3. Aguarde 15 segundos se acabou de subir

### "Segmentation fault"

Aumentar PHP memory limit no `.env`:
```env
PHP_MEMORY_LIMIT=512M
```

Ou em `php.ini`:
```ini
memory_limit = 512M
```

### "CORS error"

Configure CORS em `config/cors.php`:

```php
'paths' => ['api/*', 'sanctum/csrf-cookie'],
'allowed_methods' => ['*'],
'allowed_origins' => ['*'],
'allowed_origins_patterns' => ['*'],
```

---

## 📞 Suporte

### Onde posso obter ajuda?

1. Leia a documentação:
   - [README.md](README.md)
   - [ARCHITECTURE.md](ARCHITECTURE.md)
   - [DOCKER_SETUP.md](DOCKER_SETUP.md)

2. Procure por issues no GitHub

3. Abra uma nova issue se não encontrar

4. Envie um email para suporte@seu-email.com

### Como reporto um bug?

Abra uma issue com:
- Descrição clara
- Passos para reproduzir
- Comportamento esperado
- Logs/screenshots
- Ambiente (OS, versões)

### Como sugiro uma feature?

Abra uma discussion ou issue com:
- Descrição da feature
- Por que é útil
- Exemplos de uso
- Implementação proposta

---

## 🔗 Links Úteis

- [Documentação Laravel](https://laravel.com/docs)
- [Documentação Stripe](https://stripe.com/docs)
- [Documentação Livewire](https://livewire.laravel.com)
- [Docker Documentation](https://docs.docker.com)
- [Tailwind CSS](https://tailwindcss.com)

---

**Última atualização:** 25 de Março de 2026

Não achou sua pergunta? [Abra uma issue no GitHub](https://github.com/seu-usuario/subly/issues)!

