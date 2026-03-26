# Guia de Contribuição - Subly

Obrigado por estar interessado em contribuir para o Subly! Este documento fornece diretrizes e instruções para contribuir ao projeto.

## 📋 Índice

- [Código de Conduta](#código-de-conduta)
- [Como Começar](#como-começar)
- [Processo de Contribuição](#processo-de-contribuição)
- [Padrões de Código](#padrões-de-código)
- [Commits](#commits)
- [Pull Requests](#pull-requests)
- [Reporting Bugs](#reporting-bugs)
- [Sugestões de Features](#sugestões-de-features)

## 🤝 Código de Conduta

Este projeto adere a um Código de Conduta para garantir um ambiente acolhedor. Por favor:

- Seja respeitoso com outros contribuintes
- Aceite críticas construtivas
- Foque no que é melhor para a comunidade
- Mostre empatia com outros membros

## 🚀 Como Começar

### 1. Setup do Ambiente

```bash
# Clone seu fork
git clone https://github.com/seu-usuario/subly.git
cd subly

# Adicione repositório original como upstream
git remote add upstream https://github.com/original-owner/subly.git

# Instale dependências
composer install
npm install

# Configure ambiente
cp .env.example .env
php artisan key:generate

# Inicie MySQL
./dev.sh start
```

### 2. Crie uma Branch

```bash
# Atualize main
git checkout main
git pull upstream main

# Crie feature branch
git checkout -b feature/descricao-curta

# Ou bugfix branch
git checkout -b fix/descricao-do-bug
```

**Nomenclatura de branches:**
- `feature/` - Nova feature
- `fix/` - Correção de bug
- `docs/` - Mudanças em documentação
- `refactor/` - Refatoração de código
- `test/` - Testes
- `chore/` - Tarefas de build/CI

## 📝 Processo de Contribuição

### 1. Faça suas Mudanças

```bash
# Edite os arquivos necessários
# Teste localmente
./dev.sh serve
php artisan test
npm run build
```

### 2. Escreva Testes

Para todo novo código:

```php
<?php

namespace Tests\Feature;

use App\Models\User;
use Tests\TestCase;

class YourFeatureTest extends TestCase
{
    public function test_your_feature_works()
    {
        $user = User::factory()->create();
        
        $response = $this->actingAs($user)
            ->get('/your-route');
        
        $response->assertStatus(200);
    }
}
```

Execute testes:
```bash
php artisan test
```

### 3. Mantenha o Código Limpo

```bash
# Format com Pint
composer pint

# Verifique linting
composer pint --test
```

### 4. Atualize Documentação

Se necessário, atualize:
- `README.md`
- Comentários no código
- Arquivo de changelog

### 5. Commit suas Mudanças

```bash
git add .
git commit -m "feat: adiciona nova feature incrível"

# Se necessário, rebase
git rebase -i upstream/main
```

### 6. Push e Pull Request

```bash
git push origin feature/descricao-curta
```

Depois vá ao GitHub e abra um Pull Request.

## 💻 Padrões de Código

### PHP (PSR-12)

```php
<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Response;

class UserController extends Controller
{
    /**
     * Exibe lista de usuários
     */
    public function index(): Response
    {
        $users = User::paginate();
        
        return response()->view('users.index', [
            'users' => $users,
        ]);
    }

    /**
     * Valida entrada do usuário
     */
    private function validateUserInput(array $data): array
    {
        return [
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users',
            'password' => 'required|min:8|confirmed',
        ];
    }
}
```

**Regras:**
- Use namespace apropriado
- Type hints sempre
- Métodos privados/protected quando necessário
- Documente métodos públicos
- Máximo 80 caracteres por linha (quando possível)

### JavaScript

```javascript
// Use const por padrão
const userId = 123;

// Arrow functions
const getUser = async (id) => {
  const response = await fetch(`/api/users/${id}`);
  return response.json();
};

// Nomes descritivos
const handleUserSubmit = (event) => {
  event.preventDefault();
  // fazer algo
};
```

### Vue/Livewire Components

```php
<?php

namespace App\Livewire;

use Livewire\Component;

class UserForm extends Component
{
    #[\Livewire\Attributes\Validate('required|email')]
    public string $email = '';

    #[\Livewire\Attributes\Validate('required|min:8')]
    public string $password = '';

    public function submit(): void
    {
        $this->validate();
        
        // Processar
    }

    public function render()
    {
        return view('livewire.user-form');
    }
}
```

## 📌 Commits

### Formato de Commit Message

```
type(scope): subject

body

footer
```

**Type:**
- `feat` - Nova feature
- `fix` - Correção de bug
- `docs` - Mudanças em documentação
- `style` - Formatação, espaçamento
- `refactor` - Refatoração de código
- `perf` - Melhoria de performance
- `test` - Adicionar testes
- `chore` - Tarefas de build/CI

**Exemplos:**

```
feat(auth): adiciona autenticação com 2FA

- Implementa verificação de código TOTP
- Adiciona armazenamento de backup codes
- Atualiza validação de login

Closes #123
```

```
fix(stripe): corrige processamento de webhooks

O sistema não estava processando corretamente
webhooks com status de pagamento cancelado.

Closes #456
```

## 🔄 Pull Requests

### Descrição do PR

Use este template:

```markdown
## Descrição
Breve descrição das mudanças

## Tipo
- [ ] Bug fix
- [ ] Nova feature
- [ ] Breaking change
- [ ] Mudança em documentação

## Como foi testado?
Descreva como você testou as mudanças

## Checklist
- [ ] Código segue padrões do projeto
- [ ] Testes adicionados/atualizados
- [ ] Documentação atualizada
- [ ] Nenhuma warning de linting
- [ ] Build passa localmente

## Screenshots (se aplicável)
```

### Review Process

1. Mínimo 1 aprovação antes de merge
2. Todos os checks (CI/tests) devem passar
3. Sem conflitos com `main`
4. Code coverage não deve diminuir

## 🐛 Reporting Bugs

### Antes de Reportar

1. Verificar documentação
2. Procurar por issues existentes
3. Tentar reproducir localmente

### Reportar um Bug

Use este template:

```markdown
## Descrição do Bug
[Descrição clara do problema]

## Passos para Reproduzir
1. Vá para '...'
2. Clique em '...'
3. Role até '...'
4. Veja o erro

## Comportamento Esperado
[Descrição do comportamento esperado]

## Comportamento Atual
[Descrição do que realmente acontece]

## Screenshots
[Se aplicável]

## Ambiente
- OS: [ex: Ubuntu 22.04]
- PHP: [ex: 8.3.0]
- Laravel: [ex: 13.0]
- Navegador: [ex: Chrome 120]

## Logs
```
[Cole relevantes erro/log snippets]
```

## 💡 Sugestões de Features

### Antes de Sugerir

1. Verificar se já não existe
2. Pesquisar issues/discussions
3. Considerar se está alinhado com escopo

### Sugerir uma Feature

Use este template:

```markdown
## Descrição
[Descrição clara da feature desejada]

## Motivação
Por que isso seria útil?

## Solução Proposta
Como você gostaria que fosse implementado?

## Exemplos
[Exemplos de uso da feature]

## Contexto Adicional
[Qualquer outro contexto importante]
```

## ✅ Checklist Final

Antes de fazer um PR, verifique:

- [ ] Código limpo e bem formatado
  ```bash
  composer pint
  ```

- [ ] Testes passando
  ```bash
  php artisan test
  ```

- [ ] Sem warnings de linting
  ```bash
  composer pint --test
  ```

- [ ] Build de assets OK
  ```bash
  npm run build
  ```

- [ ] Documentação atualizada
- [ ] Commit messages claras
- [ ] Nenhuma mudança desnecessária
- [ ] Código comentado quando complexo

## 🔗 Úteis

- [Documentação Laravel](https://laravel.com/docs)
- [PSR-12 Code Style](https://www.php-fig.org/psr/psr-12/)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [Git Workflow](https://git-scm.com/book/en/v2/Git-Branching-Workflow)

## 📞 Dúvidas?

- Abra uma discussion no GitHub
- Verifique documentação existente
- Pergunte em PRs de contribuintes veteranos

---

Obrigado por contribuir! 🙏

Sua contribuição é importante para fazer o Subly melhor! ❤️

