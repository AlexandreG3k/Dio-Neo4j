# 🛡️ Detecção de Fraude Bancária com Neo4j Aura

Projeto prático desenvolvido para o desafio de banco de dados em grafos da **DIO**, utilizando o **Neo4j AuraDB** e a linguagem **Cypher**.

---

## 📌 1. Contexto do Problema

Em bancos digitais, fraudadores costumam agir em grupo usando contas "laranjas" para movimentar dinheiro ilícito. Alguns sinais clássicos desse comportamento são:
- **Mesmo celular:** várias pessoas diferentes acessando suas contas pelo mesmo aparelho.
- **Mesmo endereço:** vários clientes sem parentesco cadastrados no mesmo endereço.
- **Transferências em ciclo:** dinheiro que sai da conta A, passa por B, C e D e volta para A.

### Por que usar Banco de Dados em Grafos?
Em bancos relacionais (SQL), descobrir se um cliente está ligado a outros por dispositivo, endereço e transferências exige vários `JOINs` pesados e lentos. No **Neo4j**, as conexões já ficam ligadas diretamente nos nós, tornando esse tipo de investigação simples e visual.

---

## 📊 2. Modelo do Grafo

O modelo possui **4 tipos de nós (Labels)** e **4 tipos de relacionamentos**:

```mermaid
graph LR
    Cliente("(:Cliente)<br/>id, cpf, nome, status")
    Conta("(:Conta)<br/>numero, banco, saldo, status")
    Dispositivo("(:Dispositivo)<br/>id, modelo, ip")
    Endereco("(:Endereco)<br/>id, logradouro, numero, cidade, estado")

    Cliente -->|TITULAR_DE| Conta
    Cliente -->|UTILIZOU| Dispositivo
    Cliente -->|RESIDE_EM| Endereco
    Conta -->|"TRANSFERIU<br/>(id, valor, data, tipo, status)"| Conta
```

Para ver esse esquema gerado direto no Neo4j Aura, rode:
```cypher
CALL db.schema.visualization();
```

---

## 📂 3. Estrutura do Repositório

```text
Dio-Neo4j/
├── datasets/                          # Amostra de dados em CSV
│   ├── clientes.csv
│   ├── contas.csv
│   ├── dispositivos.csv
│   ├── enderecos.csv
│   └── transacoes.csv
├── scripts/                           # Scripts Cypher na ordem de execução
│   ├── 01_constraints_indexes.cypher  # Passo 1: Regras de unicidade (Constraints)
│   ├── 02_load_data.cypher            # Passo 2 (Opção A): Carga via LOAD CSV (GitHub)
│   ├── seed_quickstart.cypher         # Passo 2 (Opção B): Carga direta com CREATE
│   └── 03_business_queries.cypher     # Passo 3: Consultas de análise de fraude
├── prints/                            # Prints gerados no Neo4j Aura
└── README.md
```

---

## 🚀 4. Como Executar no Neo4j Aura

1. Acesse sua instância no [Neo4j Aura Console](https://console.neo4j.io/) e abra a aba **Query**.
   *(Se quiser rodar um arquivo inteiro de uma vez, ative **Enable multi-statement query editor** nas configurações da aba Query).*

2. **Passo 1 — Criar Constraints:**
   Execute [`scripts/01_constraints_indexes.cypher`](scripts/01_constraints_indexes.cypher) para garantir que não existam IDs duplicados.

3. **Passo 2 — Carregar os Dados (escolha uma opção):**
   - **Opção A (via `LOAD CSV` do GitHub):** execute [`scripts/02_load_data.cypher`](scripts/02_load_data.cypher). *(O repositório precisa estar público no GitHub).*
   - **Opção B (direto com `CREATE`):** execute [`scripts/seed_quickstart.cypher`](scripts/seed_quickstart.cypher). Funciona mesmo antes de subir os CSVs.

   > *(Se já havia dados antigos de outro teste no seu banco, limpe antes com `MATCH (n) DETACH DELETE n;`)*

4. **Passo 3 — Executar as Consultas:**
   Rode **uma query por vez** do arquivo [`scripts/03_business_queries.cypher`](scripts/03_business_queries.cypher).

---

## 🔍 5. Perguntas de Negócio e Queries

### 1. Visualizar todo o grafo
```cypher
MATCH (n)-[r]->(m)
RETURN n, r, m;
```

### 2. Quais clientes estão usando o mesmo dispositivo?
```cypher
MATCH (c:Cliente)-[:UTILIZOU]->(d:Dispositivo)
WITH d, count(c) AS total_clientes, collect(c.nome) AS clientes
WHERE total_clientes > 1
RETURN d.id AS dispositivo, d.modelo AS modelo, total_clientes, clientes;
```
- **Resultado encontrado:** O celular `DEV-901` (Xiaomi Redmi Note 11) foi usado por **4 clientes suspeitos** (`Daniel Oliveira`, `Eduardo Lima`, `Fabiana Rocha` e `Helena Castro`).

### 3. Quais clientes estão cadastrados no mesmo endereço?
```cypher
MATCH (c:Cliente)-[:RESIDE_EM]->(e:Endereco)
WITH e, count(c) AS total_moradores, collect(c.nome) AS clientes
WHERE total_moradores > 1
RETURN e.id AS endereco, e.logradouro AS rua, e.cidade AS cidade, total_moradores, clientes;
```
- **Resultado encontrado:** Os mesmos 4 clientes estão cadastrados no endereço `END-303` (Osasco/SP).

### 4. Existem transferências em ciclo entre contas?
```cypher
MATCH path = (c:Conta)-[:TRANSFERIU*3..5]->(c)
RETURN path;
```
- **Resultado encontrado:** Ciclo fechado entre as contas `CTA-2001 -> CTA-2002 -> CTA-2003 -> CTA-2008 -> CTA-2001`.

### 5. Quanto cada conta suspeita movimentou?
```cypher
MATCH (c:Conta)-[t:TRANSFERIU]->()
WHERE c.status = 'BLOQUEADA'
RETURN c.numero AS conta, count(t) AS qtd_envios, sum(t.valor) AS total_enviado
ORDER BY total_enviado DESC;
```

> 📸 **Evidências Visuais:** Depois de rodar as queries 1 e 4 (e `CALL db.schema.visualization();`), salve os prints na pasta [`prints/`](prints/) e adicione aqui no README com `![Descrição](prints/nome-do-arquivo.png)`.

---

## 🛠️ 6. Dificuldades Encontradas (Troubleshooting)

1. **`LOAD CSV` com `file:///` não funciona no Neo4j Aura:**
   - **Problema:** O Aura fica na nuvem e não acessa arquivos locais do computador.
   - **Solução:** Hospedar os CSVs no GitHub e usar a URL `raw.githubusercontent.com` no `LOAD CSV`, ou usar um script direto com `CREATE`.

2. **Erro ao rodar `CREATE CONSTRAINT` junto com `CREATE` de nós:**
   - **Problema:** O Neo4j não aceita alterações de schema (constraints) e inserção de dados na mesma transação.
   - **Solução:** Separar a criação das constraints no [`scripts/01_constraints_indexes.cypher`](scripts/01_constraints_indexes.cypher) e rodar os dados depois.

3. **Números tratados como texto no `LOAD CSV`:**
   - **Problema:** Valores do CSV vêm como texto por padrão e quebram somas com `sum()`.
   - **Solução:** Converter explicitamente com `toFloat(row.valor)` e `toInteger(row.numero)`.

---

## 📤 7. Publicando no GitHub

```bash
git init
git add .
git commit -m "feat: projeto neo4j deteccao de fraude"
git branch -M main
git remote add origin https://github.com/AlexandreG3k/Dio-Neo4j.git
git push -u origin main
```
