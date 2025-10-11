# Documentação da API

A API foi desenvolvida em conformidade com o padrão RESTful, utilizando **Action Controller::API** para gerenciar o CRUD de chatbots e suas regras. A autenticação é baseada em sessão de usuário (via Devise).

## 1. Chatbots (CRUD)

| Método | Endpoint | Descrição | Requer Autenticação | 
| :----- | :----- | :----- | :----- | 
| `GET` | `/api/chatbots` | Lista todos os chatbots do usuário autenticado (ou todos, se Admin). | Sim | 
| `POST` | `/api/chatbots` | Cria um novo perfil de chatbot. | Sim | 
| `GET` | `/api/chatbots/:id` | Retorna um chatbot específico. | Sim | 
| `PUT/PATCH` | `/api/chatbots/:id` | Atualiza o nome, saudação e regras de um chatbot. | Sim | 
| `DELETE` | `/api/chatbots/:id` | Exclui um chatbot. | Sim | 

### Estrutura de Dados do Chatbot

Os chatbots usam um campo JSONB no PostgreSQL para armazenar as regras de conversação.

| Campo | Tipo | Descrição | 
| :--- | :--- | :--- | 
| `name` | String | Nome do chatbot. | 
| `greeting` | Text | Mensagem de boas-vindas inicial. | 
| `rules` | JSONB | Pares chave-valor de regras: a chave é a *trigger* (palavra-chave), o valor é a resposta. | 

#### Exemplo de Requisição `POST /api/chatbots`
```json
{
  "chatbot": {
    "name": "Bot de Vendas",
    "greeting": "Olá! Seja bem-vindo à godialog.ai. Como posso te ajudar hoje?",
    "rules": {
      "olá": "Olá! Eu sou o Bot de Vendas, pronto para te atender.",
      "preço": "Nossos planos começam em R$99. Você gostaria de uma demo?",
      "tchau": "Até breve! Tenha um ótimo dia!"
    }
  }
}
```

#### Exemplo de Resposta `201 Created`
```json
{
  "id": 5,
  "name": "Bot de Vendas",
  "greeting": "Olá! Seja bem-vindo à godialog.ai. Como posso te ajudar hoje?",
  "rules": {
    "olá": "Olá! Eu sou o Bot de Vendas, pronto para te atender.",
    "preço": "Nossos planos começam em R$99. Você gostaria de uma demo?",
    "tchau": "Até breve! Tenha um ótimo dia!"
  },
  "user_id": 101,
  "created_at": "2025-10-11T12:00:00.000Z",
  "updated_at": "2025-10-11T12:00:00.000Z"
}
```

## 2. Tempo Real (Action Cable)

A simulação de chat e a transmissão de mensagens em tempo real são gerenciadas através de WebSockets via Action Cable.

| Serviço | Endpoint | Descrição | 
| :--- | :--- | :--- | 
| `WebSocket` | `/cable` | Conexão principal para Action Cable. | 
| `Subscription` | `ChatbotChannel` | Canais assinados por `chatbot_id` (ex: `{"channel": "ChatbotChannel", "id": 5}`). Usado para transmitir novas mensagens e respostas do bot. |
