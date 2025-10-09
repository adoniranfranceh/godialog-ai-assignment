# godialog-ai-assignment

Este projeto é uma aplicação Full-Stack desenvolvida para a godialog.ai. O objetivo é construir uma plataforma para que usuários possam criar, gerenciar e testar perfis de chatbot definindo regras de conversação simples e simulando interações em tempo real.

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
Este comando irá construir as imagens definidas no Dockerfile
```bash
docker-compose build
```

#### 3. Inicializar Contêineres:
Inicie os serviços (Rails, PostgreSQL) em background (-d) ou em foreground para ver os logs diretamente.

```bash
docker-compose up
```
