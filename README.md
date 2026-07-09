## Rodando com Docker

Construa a imagem:

```bash
make build
```

Suba a aplicação:

```bash
make up
```

A API ficará disponível em:

```text
http://localhost:3000
```

O `make up` prepara o banco de desenvolvimento, prepara o banco de teste, roda os testes e depois sobe a aplicação.

Caso queira apenas subir a aplicação sem rodar o fluxo completo:

```bash
make server
```

O entrypoint executa `db:prepare` automaticamente quando o servidor Rails sobe. Isso cria o banco e roda as migrations quando necessário.

Para parar os containers:

```bash
make down
```

## Banco de dados

Caso precise preparar o banco manualmente:

```bash
make db-prepare
```

Para rodar as seeds:

```bash
docker compose exec web bin/rails db:seed
```

As seeds criam alguns produtos iniciais.

## Testes

Para rodar toda a suíte:

```bash
make test
```

Para rodar um arquivo específico:

```bash
docker compose run --rm test bundle exec rspec spec/requests/products_spec.rb
```

## Endpoints principais

Health check:

```text
GET /
GET /up
```

Produtos:

```text
GET    /products
POST   /products
GET    /products/:id
PATCH  /products/:id
PUT    /products/:id
DELETE /products/:id
```

Carrinho:

```text
GET    /cart
POST   /cart
POST   /cart/add_item
DELETE /cart/:product_id
```

Sidekiq Web:

```text
GET /sidekiq
```

## Exemplos de uso

Criar produto:

```bash
curl -X POST http://localhost:3000/products \
  -H "Content-Type: application/json" \
  -d '{"product":{"name":"Notebook","price":3999.99}}'
```

Listar produtos:

```bash
curl http://localhost:3000/products
```

Adicionar item ao carrinho:

```bash
curl -X POST http://localhost:3000/cart \
  -H "Content-Type: application/json" \
  -d '{"product_id":1,"quantity":2}'
```

Ver carrinho:

```bash
curl http://localhost:3000/cart
```

Remover item do carrinho:

```bash
curl -X DELETE http://localhost:3000/cart/1
```

## Job de carrinho abandonado

O job `MarkCartAsAbandonedJob` chama `Carts::CleanupService`.

Ele faz duas limpezas:

- marca carrinhos ativos sem interação há 3 horas ou mais como `abandoned`
- remove carrinhos abandonados há 7 dias ou mais

Para executar manualmente:

```bash
docker compose exec web bin/rails runner 'MarkCartAsAbandonedJob.new.perform'
```

Para enfileirar no Sidekiq:

```bash
docker compose exec web bin/rails runner 'MarkCartAsAbandonedJob.perform_async'
```

Para rodar um processo Sidekiq manualmente:

```bash
docker compose run --rm web bundle exec sidekiq -C config/sidekiq.yml
```

O agendamento está em `config/sidekiq.yml`:

```text
0 0,12 * * *
```

Ou seja, o job está configurado para rodar todos os dias à meia-noite e ao meio-dia.

## Comandos úteis

Preparar banco de teste:

```bash
make test-db-prepare
```

Abrir um shell no container da aplicação:

```bash
make bash
```
