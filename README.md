# godialog-ai-assignment

Este projeto é uma aplicação web de Gerenciamento de Chatbots desenvolvida para a godialog.ai. O objetivo é fornecer uma plataforma onde usuários possam criar, gerenciar e testar perfis de chatbot definindo regras de conversação simples e simulando interações em tempo real.

A aplicação foi construída em um padrão de Monolito Híbrido, utilizando Ruby on Rails 8 (API, Auth, Jobs e Action Cable) e Vue 3 (Interface de Usuário) com estilização minimalista via CSS simples.

## Setup

O projeto é containerizado usando Docker para garantir um ambiente de desenvolvimento consistente e de fácil inicialização.

### Pré-requisitos
- Docker
- Docker Compose



### Passos de Inicialização
### 1. Clonar o repositório:
```bash

git clone https://github.com/adoniranfranceh/godialog-ai-assignment.git
cd godialog-ai-assignment
```

#### 2. Copiar Arquivo de Ambiente:
Crie o arquivo de ambiente local (`.env`) a partir do exemplo fornecido.

```bash
cp .env.example .env
```

#### 3. Criação das imagens:
Este comando irá construir as imagens definidas
```bash
docker-compose build
```

#### 4. Inicializar Contêineres:
Inicie os serviços (Rails, PostgreSQL) em background (-d) ou em foreground para ver os logs diretamente.

```bash
docker-compose up
```

#### 5. Acesso:
Rode o seed

*Garanta que os containers estejam levantados*

```bash
docker-compose exec app rails db:seed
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
| **Devise & Papéis** | Devise foi escolhido pela rapidez na implementação da autenticação. Os papéis (`Admin`/`User`) foram implementados via *enum* simples no modelo. |


## Testes
Testes básicos foram implementados usando RSpec para a lógica crítica do backend:

1. Verificações de autorização (ex: um User não pode acessar chatbots de outros usuários).

2. Testes de integração de API para CRUD de chatbots (verificando códigos de resposta HTTP e estrutura de JSON).

3. Testes unitários para o Action Cable Job (garantindo que a mensagem seja persistida e transmitida em tempo real).

### Para rodar os testes:
Garanta que os containers estejam levantados
```
docker-compose exec app rspec
```

## Reflexão
### Desafios e soluções
O principal desafio foi garantir a integridade e o fluxo de dados em tempo real do Action Cable. Foi crucial desacoplar o recebimento da mensagem do processamento da resposta do bot. Isso foi resolvido criando o job `ProcessBotResponseJob` (Active Job + Sidekiq/Redis). O usuário envia a mensagem, o servidor a persiste e enfileira o job. O job processa a regra, simula um delay de digitação (`sleep`), persiste a resposta do bot e só então a transmite via Action Cable. Isso garante que a UI não seja bloqueada e simula um comportamento de bot mais natural. Outro desafio foi a correta sanitização do campo `rules` (JSONB) para evitar erros de parsing durante a criação/edição.

### Abordagens inovadoras

Minha abordagem de inovação concentrou-se em dois pilares: **robustez no *backend*** e **melhoria na usabilidade do *frontend***.

**1. Mecanismo de Correspondência Inteligente (Backend):**
Criei o *Service Object* **`ChatbotResponseService`** edicado para aprimorar a correspondência de mensagens. Ele implementa normalização (remoção de acentos e pontuação), prioridade implícita entre correspondência exata e parcial e uso de Rails.cache para evitar consultas repetitivas. Essa estrutura tornou o bot mais inteligente, responsivo e tolerante a variações de texto, sem depender de Regex complexas.
* **Performance:** Uso de `Rails.cache` para evitar consultas repetitivas ao JSONB, garantindo alta performance em interações de tempo real.

Essa estrutura oferece um comportamento de *chatbot* mais natural e tolerante a erros de digitação, sem a complexidade de ter que gerenciar Regex.

**2. Validação de JSON em tempo real (Frontend):**
No *frontend*, adicionei um recurso de **Validação de JSON em Tempo Real** no formulário de regras. Ao invés de depender do *backend* para retornar um erro genérico, o usuário recebe *feedback* imediato e específico sobre erros de sintaxe (como vírgulas ou aspas ausentes). Isso melhora drasticamente a usabilidade, prevenindo a frustração do usuário antes que o dado inválido seja enviado.

**3. Painel de Monitoramento (incompleta)**

Iniciei a criação de um Painel de Monitoramento e Visualização para separar chatbots públicos e privados e  permitindo que usuários vissem interações de outros usuários em tempo real via Redis e Action Cable. A estrutura foi parcialmente implementada, mas acabou desativada em razão ao prazo estabelecido de entrega.

## Para produção
Em produção na godialog.ai, a arquitetura precisaria ser adaptada para suportar maior escalabilidade, robustez e manutenção contínua, provavelmente migrando para microsserviços ou serviços separados:

**1. Separação FE/BE:**
O frontend (Vue, compilado com Vite) seria servido via CDN, enquanto o backend Rails atuaria apenas como API. Essa separação facilita a escalabilidade horizontal, permite deploys independentes e melhora a performance global.

**2. Autorização Robusta:**
Seria essencial implementar uma camada de autorização consistente, usando gems como **Pundit** ou **CanCanCan**, para isolar e testar a lógica de permissões (`Admin` vs `User`) de forma clara e segura, prevenindo acessos indevidos e simplificando auditoria.

**3. Escalabilidade de Tempo Real:**
O Action Cable poderia ser migrado para AnyCable, que utiliza um servidor Go separado para gerenciar WebSockets, enquanto o processamento pesado do Ruby é delegado ao Sidekiq. Com isso, a aplicação Rails principal ficaria responsável apenas por requisições HTTP, aumentando a concorrência e permitindo suportar milhares de chats simultâneos de forma estável.

**4. Versionamento de API:**
A API teria versionamento (`/api/v1/chatbots`), garantindo que mudanças não retrocompatíveis possam ser implementadas sem impactar clientes legados, permitindo evolução contínua do sistema sem quebrar integrações existentes.

## Agradecimentos
Deixo aqui minha sincera gratidão pela oportunidade de participar deste desafio. Estou muito animado para que vocês avaliem minha abordagem e espero, com entusiasmo, que ela seja o primeiro passo para futuras contribuições como parte da equipe.

---

Desenvolvido com ♡ para o desafio godialog.ai.
