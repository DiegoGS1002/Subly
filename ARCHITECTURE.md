# Arquitetura e Boas Práticas - Subly

Documento que descreve a arquitetura, padrões de design e boas práticas utilizados no Subly.

## 📐 Arquitetura Geral

### Padrão MVC com Domain Driven Design

```
Request
   ↓
Routes (routes/web.php)
   ↓
Controllers (app/Http/Controllers)
   ↓
Models (app/Models) ← Eloquent ORM
   ↓
Services (app/Services) - Lógica de negócio
   ↓
Database (database/migrations, seeders)
   ↓
Response (Blade views, JSON API)
```

## 🏗️ Estrutura de Pastas

```
app/
├── Actions/                 # Ações de negócio (Fortify)
├── Concerns/               # Traits compartilhados
├── Http/
│   ├── Controllers/        # Controladores HTTP
│   ├── Middleware/         # Middlewares customizados
│   └── Requests/           # Form Requests (validação)
├── Livewire/              # Componentes Livewire
│   ├── Actions/           # Ações de componentes
│   └── Pages/             # Páginas dinâmicas
├── Models/                # Modelos Eloquent
├── Providers/             # Service Providers
├── Services/              # Lógica de negócio
├── Notifications/         # Notificações
└── Exceptions/            # Exceções customizadas
```

## 🎯 Padrões de Design

### 1. Service Layer

Encapsula lógica de negócio complexa:

```php
<?php

namespace App\Services;

use App\Models\Subscription;

class SubscriptionService
{
    /**
     * Cria nova assinatura
     */
    public function create(User $user, Plan $plan): Subscription
    {
        return $user->subscriptions()->create([
            'stripe_id' => $this->createStripeSubscription($user, $plan),
            'plan_id' => $plan->id,
            'status' => 'active',
        ]);
    }

    /**
     * Cancela assinatura
     */
    public function cancel(Subscription $subscription): void
    {
        $subscription->update(['status' => 'canceled']);
        
        // Notificar usuário
        event(new SubscriptionCanceled($subscription));
    }

    private function createStripeSubscription(User $user, Plan $plan)
    {
        // Lógica Stripe
    }
}
```

**Uso em Controlador:**

```php
<?php

class SubscriptionController extends Controller
{
    public function __construct(private SubscriptionService $service) {}

    public function store(Request $request)
    {
        $subscription = $this->service->create(
            auth()->user(),
            Plan::find($request->plan_id)
        );

        return redirect('/subscriptions')->with('success', 'Subscription created');
    }
}
```

### 2. Repository Pattern (opcional)

Para operações mais complexas:

```php
<?php

namespace App\Repositories;

use App\Models\User;

interface UserRepositoryInterface
{
    public function find(int $id): ?User;
    public function findByEmail(string $email): ?User;
    public function create(array $data): User;
}

class UserRepository implements UserRepositoryInterface
{
    public function find(int $id): ?User
    {
        return User::find($id);
    }

    public function findByEmail(string $email): ?User
    {
        return User::where('email', $email)->first();
    }

    public function create(array $data): User
    {
        return User::create($data);
    }
}
```

### 3. Events & Listeners

Para desacoplamento:

```php
<?php

namespace App\Events;

use App\Models\Subscription;

class SubscriptionCreated
{
    public function __construct(public Subscription $subscription) {}
}
```

```php
<?php

namespace App\Listeners;

use App\Events\SubscriptionCreated;

class SendSubscriptionConfirmation
{
    public function handle(SubscriptionCreated $event): void
    {
        $event->subscription->user->notify(
            new SubscriptionConfirmation($event->subscription)
        );
    }
}
```

### 4. Data Transfer Objects (DTOs)

Para transferência de dados:

```php
<?php

namespace App\Data;

class CreateSubscriptionDTO
{
    public function __construct(
        public int $userId,
        public int $planId,
        public ?string $couponCode = null,
    ) {}

    public static function fromRequest(Request $request): self
    {
        return new self(
            userId: auth()->id(),
            planId: $request->integer('plan_id'),
            couponCode: $request->string('coupon_code'),
        );
    }
}
```

## 🧵 Padrões de Codificação

### Models

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Laravel\Cashier\Billable;

class User extends Model
{
    use HasFactory, Billable;

    protected $fillable = ['name', 'email', 'password'];

    protected $hidden = ['password', 'remember_token'];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    // Relações
    public function subscriptions()
    {
        return $this->hasMany(Subscription::class);
    }

    // Scopes
    public function scopeActive($query)
    {
        return $query->where('active', true);
    }

    // Métodos
    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }
}
```

**Boas práticas:**
- Use type hints
- Cast apropriados
- Defina `$fillable` explicitamente
- Use scopes para queries comuns
- Agrupe relações, scopes e métodos

### Controladores

```php
<?php

namespace App\Http\Controllers;

use App\Models\Subscription;
use Illuminate\Http\Request;

class SubscriptionController extends Controller
{
    public function __construct(private SubscriptionService $service) {}

    /**
     * Listar assinaturas do usuário
     */
    public function index(): View
    {
        return view('subscriptions.index', [
            'subscriptions' => auth()->user()->subscriptions()->paginate(),
        ]);
    }

    /**
     * Mostrar formulário de criação
     */
    public function create(): View
    {
        return view('subscriptions.create', [
            'plans' => Plan::active()->get(),
        ]);
    }

    /**
     * Criar assinatura
     */
    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'plan_id' => 'required|exists:plans,id',
        ]);

        try {
            $subscription = $this->service->create(
                auth()->user(),
                Plan::find($validated['plan_id'])
            );

            return redirect('/subscriptions')
                ->with('success', 'Subscription created successfully');
        } catch (Exception $e) {
            return back()
                ->withInput()
                ->with('error', 'Failed to create subscription');
        }
    }
}
```

**Boas práticas:**
- Injetar serviços no construtor
- Validar sempre
- Uma responsabilidade por controlador/método
- Retornar responses apropriadas

### Validações

```php
<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class CreateSubscriptionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return auth()->check();
    }

    public function rules(): array
    {
        return [
            'plan_id' => [
                'required',
                'exists:plans,id',
                function ($attribute, $value, $fail) {
                    $plan = Plan::find($value);
                    
                    if (!$plan->available) {
                        $fail('This plan is currently unavailable');
                    }
                },
            ],
            'coupon_code' => 'nullable|exists:coupons,code',
            'payment_method' => 'required|string',
        ];
    }

    public function messages(): array
    {
        return [
            'plan_id.required' => 'Please select a plan',
            'plan_id.exists' => 'Selected plan does not exist',
        ];
    }
}
```

**Uso em Controlador:**

```php
public function store(CreateSubscriptionRequest $request)
{
    $subscription = $this->service->create(
        auth()->user(),
        Plan::find($request->plan_id)
    );
    
    // $request->validated() já contém dados validados
}
```

## 🔐 Segurança

### SQL Injection Prevention

```php
// ❌ ERRADO
$users = DB::select("SELECT * FROM users WHERE id = " . $id);

// ✅ CORRETO
$users = User::where('id', $id)->get();
// ou
$users = DB::select('SELECT * FROM users WHERE id = ?', [$id]);
```

### Cross-Site Scripting (XSS)

```blade
<!-- ❌ ERRADO -->
{!! $userInput !!}

<!-- ✅ CORRETO -->
{{ $userInput }}
```

### CSRF Protection

```blade
<!-- Sempre em forms -->
@csrf

<!-- JavaScript requests -->
headers: {
    'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]').content
}
```

### Rate Limiting

```php
Route::middleware('throttle:60,1')->group(function () {
    Route::post('/subscriptions', [SubscriptionController::class, 'store']);
});
```

## ⚡ Performance

### N+1 Queries

```php
// ❌ ERRADO - N+1 query
$users = User::all();
foreach ($users as $user) {
    echo $user->subscriptions->count(); // Query por user!
}

// ✅ CORRETO - Use eager loading
$users = User::with('subscriptions')->get();
```

### Caching

```php
// Cache simples
$users = Cache::remember('users.active', 3600, function () {
    return User::active()->get();
});

// Cache em modelos
public function getRouteKeyName()
{
    return 'slug';
}

// Query com cache
$users = User::query()
    ->remember(3600)
    ->get();
```

### Lazy Evaluation

```php
// Melhor para grandes datasets
$users = User::cursor(); // Generator, não carrega tudo em memória

foreach ($users as $user) {
    // Processa um de cada vez
}
```

## 📊 Logging

```php
use Illuminate\Support\Facades\Log;

Log::channel('single')
    ->info('User created', [
        'user_id' => $user->id,
        'email' => $user->email,
    ]);

Log::error('Payment failed', [
    'subscription_id' => $subscription->id,
    'error' => $e->getMessage(),
]);
```

**Configuração em `config/logging.php`:**

```php
'channels' => [
    'single' => [
        'driver' => 'single',
        'path' => storage_path('logs/laravel.log'),
    ],
    'subscriptions' => [
        'driver' => 'single',
        'path' => storage_path('logs/subscriptions.log'),
    ],
],
```

## 🧪 Testes

### Unit Test

```php
<?php

namespace Tests\Unit\Services;

use App\Services\SubscriptionService;
use Tests\TestCase;

class SubscriptionServiceTest extends TestCase
{
    public function test_creates_subscription()
    {
        $service = new SubscriptionService();
        $user = User::factory()->create();
        $plan = Plan::factory()->create();

        $subscription = $service->create($user, $plan);

        $this->assertDatabaseHas('subscriptions', [
            'user_id' => $user->id,
            'plan_id' => $plan->id,
        ]);
    }
}
```

### Feature Test

```php
<?php

namespace Tests\Feature;

use Tests\TestCase;

class SubscriptionTest extends TestCase
{
    public function test_user_can_create_subscription()
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user)
            ->post('/subscriptions', [
                'plan_id' => Plan::factory()->create()->id,
            ]);

        $response->assertRedirect('/subscriptions');
        $this->assertDatabaseHas('subscriptions', [
            'user_id' => $user->id,
        ]);
    }
}
```

## 📚 Convenções de Nomenclatura

| Elemento | Padrão | Exemplo |
|----------|--------|---------|
| Models | Singular, PascalCase | `User`, `Subscription` |
| Controllers | PascalCase + Controller | `UserController` |
| Migrations | snake_case com timestamp | `2024_03_25_create_users_table` |
| Services | PascalCase + Service | `SubscriptionService` |
| Events | PascalCase + evento | `SubscriptionCreated` |
| Listeners | PascalCase + Listener | `SendSubscriptionEmail` |
| Scopes | camelCase | `scopeActive()` |
| Métodos | camelCase | `getActiveUsers()` |
| Variáveis | camelCase | `$activeUsers` |
| Constantes | UPPER_SNAKE_CASE | `MAX_RETRY_ATTEMPTS` |
| Views | kebab-case em pastas | `resources/views/user-profile.blade.php` |

## 🔗 Dependências Injetadas

```php
// ✅ CORRETO - Injetar no construtor
public function __construct(private UserRepository $users) {}

// ✅ CORRETO - Injetar em método
public function show(Request $request, User $user)
{
    // $user é resolvido via Route Model Binding
}

// ❌ ERRADO - Resolver do container manualmente
$users = app(UserRepository::class);
```

## 📖 Documentação de Código

```php
<?php

/**
 * Cria uma nova assinatura para o usuário
 *
 * @param User $user Usuário para criar assinatura
 * @param Plan $plan Plano a ser assinado
 * @param array $options Opções adicionais
 * 
 * @return Subscription A assinatura criada
 * 
 * @throws InvalidPlanException Se o plano for inválido
 * @throws PaymentFailedException Se o pagamento falhar
 * 
 * @example
 * $subscription = $service->create($user, $plan);
 */
public function create(
    User $user,
    Plan $plan,
    array $options = []
): Subscription {
    // implementação
}
```

## 🎓 Recursos Úteis

- [Laravel Best Practices](https://github.com/alexeymezenin/laravel-best-practices)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)
- [Design Patterns](https://refactoring.guru/design-patterns)
- [Clean Code](https://www.oreilly.com/library/view/clean-code-a/9780136083238/)

---

**Última atualização:** 25 de Março de 2026

