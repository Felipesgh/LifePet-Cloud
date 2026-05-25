# LifePet API

## Descrição do Projeto

A LifePet API é uma aplicação desenvolvida em Java Spring Boot para gerenciamento veterinário de pets, permitindo cadastro de tutores, pets, consultas e informações médicas.

A aplicação foi conteinerizada utilizando Docker e executada em uma Máquina Virtual Linux na Azure.

## Benefícios para o Negócio

- Centralização de informações veterinárias
- Controle de histórico de pets
- Facilidade no gerenciamento de consultas
- Persistência de dados em nuvem
- API escalável e conteinerizada

## Tecnologias Utilizadas

- Java 21
- Spring Boot
- Maven
- Docker
- Docker Compose
- Banco H2
- Azure CLI
- Azure VM Linux

## Arquitetura da Solução
Usuário
   ↓
Azure VM Linux
   ↓
Docker Compose
 ├── lifepet-app
 └── lifepet-h2

## Rotas da API
### Tutor

- GET /tutores
- POST /tutores
- PUT /tutores/{id}
- DELETE /tutores/{id}

### Pet

- GET /pets
- POST /pets
- PUT /pets/{id}
- DELETE /pets/{id}

## Swagger

http://20.110.234.166:8080/swagger-ui/index.html

## Banco H2 Console

http://20.110.234.166:81

# How To - Instalação da Solução

## Clonar o projeto

git clone https://github.com/Felipesgh/lifepet-cloud.git

cd lifepet-cloud

cd lifepet-api

## Executar com Docker Compose

docker compose up -d --build

## Verificar containers

docker ps

## Parar containers

docker compose down

# Docker Compose
```yaml
services:

  lifepet-h2:
    image: oscarfonts/h2

    container_name: lifepet-h2

    ports:
      - "1521:1521"
      - "81:81"

    environment:
      H2_OPTIONS: "-tcp -tcpAllowOthers -ifNotExists"

    volumes:
      - h2-data:/opt/h2-data

    restart: always

  lifepet-app:
    build: .

    container_name: lifepet-app

    ports:
      - "8080:8080"

    depends_on:
      - lifepet-h2

    restart: always

volumes:
  h2-data:
```

# Dockerfile
```Dockerfile
FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app

COPY pom.xml .
COPY .mvn .mvn
COPY mvnw .
COPY src src

RUN chmod +x mvnw
RUN ./mvnw clean package -DskipTests

# Runtime
FROM eclipse-temurin:21-jre

WORKDIR /app

RUN useradd -m appuser

COPY --from=build /app/target/*.jar app.jar

RUN chown -R appuser:appuser /app

USER appuser

EXPOSE 8080

ENTRYPOINT ["java","-jar","app.jar"]
```

# Azure CLI Script
```sh
#!/bin/bash

az login

az group create \
  --name rg-lifepet \
  --location eastus2

az vm create \
  --resource-group rg-lifepet \
  --name vm-lifepet \
  --image Ubuntu2204 \
  --admin-username azureuser \
  --generate-ssh-keys \
  --size Standard_D2s_v3

az vm open-port \
  --resource-group rg-lifepet \
  --name vm-lifepet \
  --port 8080

az vm open-port \
  --resource-group rg-lifepet \
  --name vm-lifepet \
  --port 22

az vm run-command invoke \
  --resource-group rg-lifepet \
  --name vm-lifepet \
  --command-id RunShellScript \
  --scripts "
    sudo apt update &&
    sudo apt install -y docker.io docker-compose git nano &&
    sudo systemctl enable docker &&
    sudo systemctl start docker &&
    sudo usermod -aG docker azureuser
  "

az vm show \
  -d \
  -g rg-lifepet \
  -n vm-lifepet \
  --query publicIps \
  -o tsv > outputs/ip.txt

echo "VM criada!"
```

## Persistência de Dados

A aplicação utiliza volume nomeado Docker:

volumes:h2-data:

Garantindo persistência mesmo após reinicialização dos containers.

# Execução em Background

A aplicação é executada em background utilizando:

docker compose up -d

# Usuário Sem Privilégios Administrativos

A aplicação roda utilizando o usuário: appuser

Sem privilégios root.

# Operações Testadas

- CRUD funcionando
- Persistência validada
- Swagger funcionando
- Banco H2 conteinerizado
- Aplicação executando em nuvem
- Containers funcionando em background

# Integrantes da Equipe
Aguinel Junior - RM564857

Felipe Garcia - RM563485

Henrique Gonçalves - RM562086

Leonardo Saavedra - RM562229

Vitor Mendes - RM565376