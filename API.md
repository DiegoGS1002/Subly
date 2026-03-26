# API Reference - Subly

Documentação das endpoints da API do Subly. A API utiliza JSON para requisições e respostas.

## 📋 Autenticação

Todas as requisições devem incluir o header de autenticação:

```bash
Authorization: Bearer YOUR_API_TOKEN
Content-Type: application/json
```

## 🔐 Obter Token API

```bash
POST /api/auth/token
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password",
  "device_name": "Mobile App"
}
```

**Response (200):**
```json
{
  "token": "1|abcdef123456..."
}
```

## 👥 Usuários

### Listar Usuários

```bash
GET /api/users
Authorization: Bearer TOKEN
```

**Query Parameters:**
- `page` (integer) - Página (padrão: 1)
- `per_page` (integer) - Itens por página (padrão: 15)
- `search` (string) - Buscar por nome ou email

**Response (200):**
```json
{
  "data": [
    {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com",
      "created_at": "2024-03-25T10:00:00Z",
      "stripe_id": "cus_123abc"
    }
  ],
  "meta": {
    "current_page": 1,
    "total": 50,
    "per_page": 15
  }
}
```

### Obter Usuário

```bash
GET /api/users/{id}
Authorization: Bearer TOKEN
```

**Response (200):**
```json
{
  "data": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "created_at": "2024-03-25T10:00:00Z",
    "stripe_id": "cus_123abc",
    "subscriptions": [
      {
        "id": 1,
        "stripe_id": "sub_123abc",
        "plan_id": 1,
        "status": "active",
        "current_period_start": "2024-03-25T00:00:00Z",
        "current_period_end": "2024-04-25T00:00:00Z"
      }
    ]
  }
}
```

### Criar Usuário

```bash
POST /api/users
Authorization: Bearer TOKEN
Content-Type: application/json

{
  "name": "Jane Doe",
  "email": "jane@example.com",
  "password": "password123"
}
```

**Response (201):**
```json
{
  "data": {
    "id": 2,
    "name": "Jane Doe",
    "email": "jane@example.com",
    "created_at": "2024-03-25T10:15:00Z"
  }
}
```

**Erros (422):**
```json
{
  "message": "The given data was invalid",
  "errors": {
    "email": ["The email has already been taken"]
  }
}
```

### Atualizar Usuário

```bash
PUT /api/users/{id}
Authorization: Bearer TOKEN
Content-Type: application/json

{
  "name": "Jane Smith",
  "email": "jane.smith@example.com"
}
```

**Response (200):**
```json
{
  "data": {
    "id": 2,
    "name": "Jane Smith",
    "email": "jane.smith@example.com"
  }
}
```

### Deletar Usuário

```bash
DELETE /api/users/{id}
Authorization: Bearer TOKEN
```

**Response (204):** No content

## 📋 Planos

### Listar Planos

```bash
GET /api/plans
```

**Query Parameters:**
- `active` (boolean) - Filtrar planos ativos

**Response (200):**
```json
{
  "data": [
    {
      "id": 1,
      "name": "Starter",
      "description": "Para iniciantes",
      "price": 29.99,
      "currency": "USD",
      "interval": "month",
      "interval_count": 1,
      "trial_days": 14,
      "features": ["Feature 1", "Feature 2"],
      "stripe_id": "price_123abc",
      "active": true
    }
  ]
}
```

### Obter Plano

```bash
GET /api/plans/{id}
```

**Response (200):**
```json
{
  "data": {
    "id": 1,
    "name": "Starter",
    "description": "Para iniciantes",
    "price": 29.99,
    "currency": "USD",
    "interval": "month",
    "interval_count": 1,
    "trial_days": 14,
    "features": ["Feature 1", "Feature 2"],
    "stripe_id": "price_123abc",
    "active": true
  }
}
```

## 📦 Assinaturas

### Listar Assinaturas

```bash
GET /api/subscriptions
Authorization: Bearer TOKEN
```

**Query Parameters:**
- `status` (string) - Filtrar por status (active, canceled, past_due)
- `user_id` (integer) - Filtrar por usuário

**Response (200):**
```json
{
  "data": [
    {
      "id": 1,
      "user_id": 1,
      "plan_id": 1,
      "stripe_id": "sub_123abc",
      "status": "active",
      "current_period_start": "2024-03-25T00:00:00Z",
      "current_period_end": "2024-04-25T00:00:00Z",
      "trial_ends_at": null,
      "created_at": "2024-03-25T10:00:00Z",
      "plan": {
        "id": 1,
        "name": "Starter",
        "price": 29.99
      }
    }
  ]
}
```

### Obter Assinatura

```bash
GET /api/subscriptions/{id}
Authorization: Bearer TOKEN
```

**Response (200):**
```json
{
  "data": {
    "id": 1,
    "user_id": 1,
    "plan_id": 1,
    "stripe_id": "sub_123abc",
    "status": "active",
    "current_period_start": "2024-03-25T00:00:00Z",
    "current_period_end": "2024-04-25T00:00:00Z",
    "trial_ends_at": null,
    "created_at": "2024-03-25T10:00:00Z"
  }
}
```

### Criar Assinatura

```bash
POST /api/subscriptions
Authorization: Bearer TOKEN
Content-Type: application/json

{
  "user_id": 1,
  "plan_id": 1,
  "payment_method": "pm_123abc"
}
```

**Response (201):**
```json
{
  "data": {
    "id": 1,
    "user_id": 1,
    "plan_id": 1,
    "stripe_id": "sub_123abc",
    "status": "active",
    "current_period_start": "2024-03-25T00:00:00Z",
    "current_period_end": "2024-04-25T00:00:00Z"
  }
}
```

**Erros (422):**
```json
{
  "message": "The given data was invalid",
  "errors": {
    "payment_method": ["Payment method is required"]
  }
}
```

### Atualizar Assinatura

```bash
PUT /api/subscriptions/{id}
Authorization: Bearer TOKEN
Content-Type: application/json

{
  "plan_id": 2,
  "payment_method": "pm_456def"
}
```

**Response (200):**
```json
{
  "data": {
    "id": 1,
    "user_id": 1,
    "plan_id": 2,
    "status": "active"
  }
}
```

### Cancelar Assinatura

```bash
POST /api/subscriptions/{id}/cancel
Authorization: Bearer TOKEN
```

**Query Parameters:**
- `at_period_end` (boolean) - Cancelar no final do período

**Response (200):**
```json
{
  "data": {
    "id": 1,
    "status": "canceled",
    "canceled_at": "2024-03-25T10:30:00Z"
  }
}
```

### Reativar Assinatura

```bash
POST /api/subscriptions/{id}/resume
Authorization: Bearer TOKEN
```

**Response (200):**
```json
{
  "data": {
    "id": 1,
    "status": "active",
    "current_period_end": "2024-04-25T00:00:00Z"
  }
}
```

## 💳 Faturas

### Listar Faturas

```bash
GET /api/invoices
Authorization: Bearer TOKEN
```

**Query Parameters:**
- `subscription_id` (integer) - Filtrar por assinatura
- `status` (string) - Filtrar por status (draft, open, paid, void, uncollectible)

**Response (200):**
```json
{
  "data": [
    {
      "id": 1,
      "stripe_id": "in_123abc",
      "subscription_id": 1,
      "amount": 2999,
      "currency": "USD",
      "status": "paid",
      "date": "2024-03-25T00:00:00Z",
      "due_date": "2024-04-25T00:00:00Z",
      "paid_at": "2024-03-26T10:00:00Z",
      "invoice_url": "https://invoice.stripe.com/..."
    }
  ]
}
```

### Obter Fatura

```bash
GET /api/invoices/{id}
Authorization: Bearer TOKEN
```

**Response (200):**
```json
{
  "data": {
    "id": 1,
    "stripe_id": "in_123abc",
    "subscription_id": 1,
    "amount": 2999,
    "currency": "USD",
    "status": "paid",
    "date": "2024-03-25T00:00:00Z",
    "due_date": "2024-04-25T00:00:00Z",
    "paid_at": "2024-03-26T10:00:00Z",
    "invoice_url": "https://invoice.stripe.com/...",
    "items": [
      {
        "id": 1,
        "description": "Starter Plan",
        "quantity": 1,
        "unit_price": 2999,
        "total": 2999
      }
    ]
  }
}
```

### Baixar Fatura (PDF)

```bash
GET /api/invoices/{id}/pdf
Authorization: Bearer TOKEN
```

**Response (200):** PDF file

## ⚠️ Respostas de Erro

### 400 Bad Request

```json
{
  "message": "Invalid request parameters",
  "error": "bad_request"
}
```

### 401 Unauthorized

```json
{
  "message": "Unauthenticated",
  "error": "unauthorized"
}
```

### 403 Forbidden

```json
{
  "message": "This action is unauthorized",
  "error": "forbidden"
}
```

### 404 Not Found

```json
{
  "message": "Resource not found",
  "error": "not_found"
}
```

### 422 Validation Error

```json
{
  "message": "The given data was invalid",
  "errors": {
    "email": ["The email field is required"]
  }
}
```

### 429 Too Many Requests

```json
{
  "message": "Too many requests",
  "error": "rate_limit_exceeded",
  "retry_after": 60
}
```

### 500 Server Error

```json
{
  "message": "Server error",
  "error": "internal_server_error"
}
```

## 🔄 Rate Limiting

- **Limite:** 1000 requisições por hora por token
- **Header de Resposta:**
  ```
  X-RateLimit-Limit: 1000
  X-RateLimit-Remaining: 999
  X-RateLimit-Reset: 1711353600
  ```

## 📝 Webhooks

### Eventos Disponíveis

- `subscription.created` - Assinatura criada
- `subscription.updated` - Assinatura atualizada
- `subscription.deleted` - Assinatura cancelada
- `invoice.created` - Fatura criada
- `invoice.paid` - Fatura paga
- `invoice.payment_failed` - Pagamento falhado
- `customer.payment_method.attached` - Método de pagamento adicionado
- `customer.payment_method.detached` - Método de pagamento removido

### Payload do Webhook

```json
{
  "id": "evt_123abc",
  "type": "subscription.created",
  "timestamp": "2024-03-25T10:00:00Z",
  "data": {
    "id": 1,
    "user_id": 1,
    "plan_id": 1,
    "stripe_id": "sub_123abc",
    "status": "active"
  }
}
```

### Resposta Esperada

O servidor deve responder com status 200 para confirmar o recebimento:

```json
{
  "success": true
}
```

## 🧪 Exemplos de Uso

### JavaScript/Fetch

```javascript
// Criar assinatura
const response = await fetch('/api/subscriptions', {
  method: 'POST',
  headers: {
    'Authorization': 'Bearer TOKEN',
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    user_id: 1,
    plan_id: 1,
    payment_method: 'pm_123abc'
  })
});

const { data } = await response.json();
console.log(data);
```

### cURL

```bash
curl -X POST http://localhost:8000/api/subscriptions \
  -H "Authorization: Bearer TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "plan_id": 1,
    "payment_method": "pm_123abc"
  }'
```

### Python

```python
import requests

headers = {
    'Authorization': 'Bearer TOKEN',
    'Content-Type': 'application/json'
}

data = {
    'user_id': 1,
    'plan_id': 1,
    'payment_method': 'pm_123abc'
}

response = requests.post(
    'http://localhost:8000/api/subscriptions',
    headers=headers,
    json=data
)

print(response.json())
```

## 📚 Recursos Adicionais

- [OpenAPI/Swagger Spec](./openapi.yaml) - Especificação completa
- [Postman Collection](./postman-collection.json) - Coleção Postman
- [Changelog API](./CHANGELOG.md) - Histórico de mudanças

---

**Última atualização:** 25 de Março de 2026
**Versão da API:** 1.0.0

