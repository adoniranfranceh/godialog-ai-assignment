# godialog-ai-assignment

Este projeto é uma aplicação web de Gerenciamento de Chatbots desenvolvida para a godialog.ai. O objetivo é fornecer uma plataforma onde usuários possam criar, gerenciar e testar perfis de chatbot definindo regras de conversação simples e simulando interações em tempo real.

A aplicação foi construída em um padrão de Monolito Híbrido, utilizando Ruby on Rails 8 (API, Auth, Jobs e Action Cable) e Vue 3 (Interface de Usuário) com estilização minimalista via CSS simples.

## Setup

O projeto é containerizado usando Docker para garantir um ambiente de desenvolvimento consistente e de fácil inicialização.

### Pré-requisitos
- Docker
- Docker Compose

### Passos de Inicialização
#### 1. Copiar Arquivo de Ambiente:
Crie o arquivo de ambiente local (`.env`) a partir do exemplo fornecido.

```bash
cp .env.example .env
```

#### 2. Criação das imagems:
Este comando irá construir as imagens definidas
```bash
docker-compose build
```

#### 3. Inicializar Contêineres:
Inicie os serviços (Rails, PostgreSQL) em background (-d) ou em foreground para ver os logs diretamente.

```bash
docker-compose up
```

#### 4. Acesso:
Rode o seed

*Garanta que os containers estejam levantados*

```bash
docker-compose exec rails db:seed
```

A aplicação estará acessível em http://localhost:3000.

Para fazer login ou teste, crie uma conta usando o formulário de cadastro, ou se o seed for configurado para criar usuários:

-Exemplo de Credenciais:
  **Usuário**
   - email: `user1@godialog.ai`;
   - password: `password123`

   **Admin**
   - email: `admin@godialog.ai`
   - password: `password123`

## Documentação da API

[Documentação Detalhada da API](API.md)

## Decisões de Design e Tecnologias

O projeto utiliza **Rails 8** (API mode + Devise) e **Vue 3** (integrado via Esbuild) com **Action Cable/Redis** para tempo real.

| Tecnologia | Motivo |
| :--- | :--- |
| **Rails + Action Cable** | Oferece uma solução robusta e integrada de *full-stack* para tempo real e processamento em *background* (Active Job). |
| **Vue 3 + Esbuild** | Opção para manter *frontend* e *backend* no mesmo ambiente (*monorepo*), aproveitando a velocidade de *build* do **Esbuild** para agilizar o desenvolvimento dentro do prazo do desafio. |
| **Devise & Papéis** | Devise foi escolhido pela rapidez na implementação da autenticação (requisito de 3-4 horas). Os papéis (`Admin`/`User`) foram implementados via *enum* simples no modelo. |


## Testes
Testes básicos foram implementados usando RSpec para a lógica crítica do backend:

1. Verificações de autorização (ex: um User não pode acessar chatbots de outros usuários).

2. Testes de integração de API para CRUD de chatbots (verificando códigos de resposta HTTP e estrutura de JSON).

3. Testes unitários para o Action Cable Job (garantindo que a mensagem seja persistida e transmitida em tempo real).

### Para rodar os testes:
Garanta que os containers estejam levantados
```
docker-compose exec web rspec
```

## Reflexão
### Quais desafios você enfrentou e como os resolveu?
O principal desafio foi garantir a integridade e o fluxo de dados em tempo real do Action Cable. Foi crucial desacoplar o recebimento da mensagem do processamento da resposta do bot. Isso foi resolvido criando o job `ProcessBotResponseJob` (Active Job + Sidekiq/Redis). O usuário envia a mensagem, o servidor a persiste e enfileira o job. O job processa a regra, simula um delay de digitação (`sleep`), persiste a resposta do bot e só então a transmite via Action Cable. Isso garante que a UI não seja bloqueada e simula um comportamento de bot mais natural. Outro desafio foi a correta sanitização do campo `rules` (JSONB) para evitar erros de parsing durante a criação/edição.

### Que recurso ou abordagem inovadora você adicionou e por quê?

Minha abordagem de inovação concentrou-se em dois pilares: **robustez no *backend*** e **melhoria na usabilidade do *frontend***.

**1. Mecanismo de Correspondência Inteligente (Backend):**
Criei o *Service Object* **`ChatbotResponseService`** para ir além da busca simples de chave-valor. O serviço implementa:
* **Normalização:** Uso de `I18n.transliterate` e manipulação de *strings* para tornar as regras agnósticas a acentos, pontuação e caixa alta.
* **Prioridade Implícita:** O motor tenta primeiro a **correspondência exata** e, em seguida, a **correspondência parcial** (`.include?`), permitindo que as regras atuem como *triggers* de inclusão (ex: a regra "preço" é ativada por "Qual o preço?").
* **Performance:** Uso de `Rails.cache` para evitar consultas repetitivas ao JSONB, garantindo alta performance em interações de tempo real.

Essa estrutura oferece um comportamento de *chatbot* mais natural e tolerante a erros de digitação, sem a complexidade de ter que gerenciar Regex.

**2. Validação de JSON em Tempo Real (UI/UX):**
No *frontend*, adicionei um recurso de **Validação de JSON em Tempo Real** no formulário de regras. Ao invés de depender do *backend* para retornar um erro genérico, o usuário recebe *feedback* imediato e específico sobre erros de sintaxe (como vírgulas ou aspas ausentes). Isso melhora drasticamente a usabilidade, prevenindo a frustração do usuário antes que o dado inválido seja enviado.

### Como você estenderia isso para um sistema em produção na godialog.ai?
Em produção na godialog.ai, acredito que arquitetura seria migrada para um microsserviço ou serviços separados:

1. Separação FE/BE: O frontend (Vue, compilado por Vite) seria servido via CDN, e o backend Rail seria apenas uma API, facilitando a escalabilidade horizontal.

2. Autorização Robustas: Adicionar uma gem de autorização como Pundit ou CanCanCan para isolar e testar a lógica de permissões (`Admin` vs `User`).

3. Escalabilidade de Tempo Real: Migrar o Action Cable para o **AnyCable**, que usa um servidor Go separado para gerenciar WebSockets e move o processamento Ruby para o Sidekiq, permitindo que a aplicação Rails principal lide apenas com requisições HTTP, melhorando a concorrência em 1000+ chats simultâneos.

4. Versionamento de API: A API passaria a ter versão (`/api/v1/chatbots`) para permitir a implementação de mudanças não retrocompatíveis sem quebrar clientes legados.
