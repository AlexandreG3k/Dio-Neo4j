# 🛡️ Detecção de Fraude Financeira e Análise de Vínculos com Neo4j

[![Neo4j](https://img.shields.io/badge/Neo4j-5.20.0-blue.svg?logo=neo4j)](https://neo4j.com/)
[![Cypher](https://img.shields.io/badge/Language-Cypher-orange.svg)](https://neo4j.com/developer/cypher/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED.svg?logo=docker)](https://www.docker.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![DIO Challenge](https://img.shields.io/badge/DIO-Projeto%20Neo4j-red.svg)](https://dio.me)

> Projeto prático desenvolvido para o Desafio de Projeto da **Digital Innovation One (DIO)** em parceria com o ecossistema **Neo4j**. Este repositório implementa um motor completo de detecção de fraudes financeiras (*Fraud Ring Detection*), identidades sintéticas e lavagem de dinheiro (*AML - Anti-Money Laundering*) utilizando modelagem e algoritmos em grafos.

---

## 📌 Sumário
1. [Contexto do Problema](#-contexto-do-problema)
2. [Por que Bancos de Dados em Grafos?](#-por-que-bancos-de-dados-em-grafos)
3. [Modelo de Dados do Grafo](#-modelo-de-dados-do-grafo)
4. [Estrutura do Repositório](#-estrutura-do-repositório)
5. [Como Executar o Projeto](#-como-executar-o-projeto)
   - [Opção 1: Via Docker Compose (Recomendado)](#opção-1-via-docker-compose-local-recomendado)
   - [Opção 2: Via Neo4j Desktop ou Neo4j AuraDB (Cloud)](#opção-2-via-neo4j-desktop-ou-auradb-cloud-grátis)
6. [Datasets e Carga de Dados](#-datasets-e-carga-de-dados)
7. [Queries de Negócio e Evidências](#-queries-de-negócio-e-evidências)
8. [Troubleshooting & "Cicatrizes" de Produção](#-troubleshooting--cicatrizes-de-produção)
9. [Instruções de Entrega na DIO](#-instruções-de-entrega-na-dio)
10. [Autor e Licença](#-autor-e-licença)

---

## 🎯 Contexto do Problema

Em instituições financeiras e fintechs, a fraude raramente ocorre de maneira isolada. Criminosos operam em **redes organizadas (anéis de fraude)** utilizando artifícios sofisticados:
- **Identidades Sintéticas:** Combinação de dados reais (ex: CPFs válidos) com endereços ou telefones falsificados para abrir contas laranjas.
- **Compartilhamento de Dispositivos (Device Sharing):** Um mesmo aparelho celular ou emulador utilizado para gerenciar dezenas de contas bancárias distintas.
- **Lavagem de Dinheiro Circular (*Smurfing / Layering*):** Desvio de recursos através de uma cadeia fechada de transferências rápidas ($A \to B \to C \to D \to A$) para ocultar a origem ilícita do capital.

### O Desafio
Identificar essas relações em tempo hábil para bloquear transferências suspeitas e reportar anéis criminosos aos órgãos reguladores (ex: COAF, Banco Central).

---

## 💡 Por que Bancos de Dados em Grafos?

| Critério | Bancos Relacionais (RDBMS / SQL) | Bancos em Grafos (Neo4j / Cypher) |
| :--- | :--- | :--- |
| **Relacionamentos** | Tabelas de junção (*JOIN tables*) e Chaves Estrangeiras | Cidadãos de primeira classe (*Pointers / Index-free Adjacency*) |
| **Complexidade de JOIN** | Custo exponencial a cada nível adicional de profundidade ($O(n^k)$) | Tempo constante por travessia de aresta ($O(1)$) |
| **Detecção de Ciclos** | Queries recursivas complexas (`WITH RECURSIVE`), lentas e propensas a estouro de memória | Expressão simples e natural: `(a)-[*3..6]->(a)` |
| **Evolução de Esquema** | Migrations rígidas de `ALTER TABLE` | Esquema flexível com Labels dinâmicos e propriedades livres |

Em bancos relacionais, identificar se cinco pessoas compartilham um mesmo dispositivo ou endereço exige 4 a 6 JOINs custosos. No **Neo4j**, a travessia de relações é imediata, permitindo respostas em milissegundos mesmo com bilhões de conexões.

---

## 📊 Modelo de Dados do Grafo

O esquema foi projetado para contemplar entidades centrais do sistema financeiro e suas interconexões:

```mermaid
graph LR
    %% Nós
    Cliente("(:Cliente)<br/>id, cpf, nome, email, telefone, data_cadastro, status")
    Conta("(:Conta)<br/>numero, tipo, banco, saldo, data_abertura, status")
    Dispositivo("(:Dispositivo)<br/>id, tipo, modelo, SO, ip_recorrente")
    Endereco("(:Endereco)<br/>id, logradouro, numero, bairro, cidade, estado, cep")
    Transacao("(:Transacao)<br/>id, valor, data_hora, tipo, status")

    %% Relacionamentos
    Cliente -->|TITULAR_DE| Conta
    Cliente -->|UTILIZOU| Dispositivo
    Cliente -->|RESIDE_EM| Endereco
    
    Conta -->|TRANSFERIU| Conta
    Conta -->|DEBITOU| Transacao
    Transacao -->|CREDITOU| Conta

    %% Estilos
    classDef clienteStyle fill:#1e88e5,stroke:#0d47a1,stroke-width:2px,color:#ffffff;
    classDef contaStyle fill:#43a047,stroke:#1b5e20,stroke-width:2px,color:#ffffff;
    classDef dispStyle fill:#fb8c00,stroke:#e65100,stroke-width:2px,color:#ffffff;
    classDef endStyle fill:#8e24aa,stroke:#4a148c,stroke-width:2px,color:#ffffff;
    classDef txStyle fill:#e53935,stroke:#b71c1c,stroke-width:2px,color:#ffffff;

    class Cliente clienteStyle;
    class Conta contaStyle;
    class Dispositivo dispStyle;
    class Endereco endStyle;
    class Transacao txStyle;
```

> 📖 Para a documentação detalhada dos tipos, índices e propriedades, consulte [docs/schema.md](docs/schema.md).

Para visualizar o modelo interativo gerado pelo próprio banco, execute no Neo4j Browser:
```cypher
CALL db.schema.visualization();
```

---

## 📂 Estrutura do Repositório

```text
DIO-NEO4J/
├── .gitignore
├── docker-compose.yml              # Ambiente conteinerizado do Neo4j 5 + APOC
├── README.md                       # Documentação completa e guia de execução
├── datasets/                       # Amostra de dados estruturados em CSV
│   ├── clientes.csv
│   ├── contas.csv
│   ├── dispositivos.csv
│   ├── enderecos.csv
│   └── transacoes.csv
├── scripts/                        # Scripts Cypher organizados em ordem de execução
│   ├── 01_constraints_indexes.cypher  # Restrições de unicidade e índices de busca
│   ├── 02_load_data.cypher            # Carga via LOAD CSV com conversão de tipos
│   ├── 03_business_queries.cypher     # Consultas analíticas e detecção de fraudes
│   └── seed_quickstart.cypher         # Script autocontido (Zero Dependencies)
└── docs/                           # Documentação complementar de apoio
    ├── schema.md                   # Dicionário de dados e esquema Mermaid
    └── business_cases.md           # Casos de uso e resultados detalhados
```

---

## 🚀 Como Executar o Projeto

### Opção 1: Via Docker Compose Local (Recomendado)

1. **Suba o contêiner do Neo4j:**
   ```bash
   docker compose up -d
   ```

2. **Acesse a interface visual do Neo4j Browser:**
   - URL: [http://localhost:7474](http://localhost:7474)
   - Usuário: `neo4j`
   - Senha: `antifraude123`

3. **Execute os scripts Cypher em ordem:**
   - Execute o conteúdo de [`scripts/01_constraints_indexes.cypher`](scripts/01_constraints_indexes.cypher)
   - Execute o conteúdo de [`scripts/02_load_data.cypher`](scripts/02_load_data.cypher)
   - Execute as queries de análise em [`scripts/03_business_queries.cypher`](scripts/03_business_queries.cypher)

---

### Opção 2: Via Neo4j AuraDB (Cloud Grátis) ou Neo4j Desktop

Como o **Neo4j AuraDB** roda na nuvem, ele não possui acesso aos arquivos locais via `file:///`. Para popular sua instância do Aura em menos de 1 minuto:

1. No console do [Neo4j Aura](https://console.neo4j.io/), abra a sua instância na aba **Query** (Workspace).
2. **Passo 1 (Schema):** Copie e execute o conteúdo de [`scripts/01_constraints_indexes.cypher`](scripts/01_constraints_indexes.cypher) para criar as constraints e índices. *(Dica: se a opção de múltiplas queries não estiver ativa no seu editor, ative "Enable multi-statement query editor" nas configurações do Query ou execute uma constraint por vez).*
3. **Passo 2 (Dados):** Copie e execute todo o conteúdo de [`scripts/seed_quickstart.cypher`](scripts/seed_quickstart.cypher) para criar todos os clientes, contas, dispositivos, endereços e transações de uma só vez.
4. **Passo 3 (Análises & Prints):** Execute individualmente as queries de [`scripts/03_business_queries.cypher`](scripts/03_business_queries.cypher) na aba **Query** ou explore visualmente na aba **Explore** (Bloom) para tirar os *prints* do seu repositório!

> 💡 **Carga via CSV no Aura:** O script [`scripts/02_load_data.cypher`](scripts/02_load_data.cypher) já está configurado para carregar os CSVs diretamente deste repositório no GitHub via `https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/...`. Caso prefira importar manualmente, use a aba **Import** (Data Importer) subindo os arquivos da pasta [`datasets/`](datasets/).

---

## 📥 Datasets e Carga de Dados

Os dados foram modelados para simular um cenário verossímil de fintech:
- **Legítimos:** Contas com movimentações cotidianas e dispositivos exclusivos.
- **Fraudulentos (Anel de Fraude):** Quatro clientes suspeitos (`Daniel`, `Eduardo`, `Fabiana`, `Helena`) que compartilham o mesmo smartphone Xiaomi (`DEV-901`) e o mesmo endereço residencial em Osasco/SP (`END-303`), efetuando transferências circulares em cascata.

Exemplo de comando de carga idempotente via `LOAD CSV`:
```cypher
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/clientes.csv' AS row
MERGE (c:Cliente { id: row.cliente_id })
ON CREATE SET
    c.cpf = row.cpf,
    c.nome = row.nome,
    c.email = row.email,
    c.telefone = row.telefone,
    c.data_cadastro = date(row.data_cadastro),
    c.status = row.status,
    c.criado_em = datetime();
```

---

## 🔍 Queries de Negócio e Evidências

### 1. Detecção de Dispositivos Compartilhados (*Device Sharing Ring*)
Identifica aparelhos celulares que operam múltiplas contas de clientes distintos.

```cypher
MATCH (d:Dispositivo)<-[u:UTILIZOU]-(c:Cliente)
WITH d, count(DISTINCT c) AS total_clientes, collect(c.nome) AS nomes_clientes
WHERE total_clientes > 1
RETURN d.id AS dispositivo_id, d.modelo AS modelo, total_clientes, nomes_clientes
ORDER BY total_clientes DESC;
```
**Resultado:**
```text
+----------------+-----------------------+----------------+-------------------------------------------------------------+
| dispositivo_id | modelo                | total_clientes | nomes_clientes                                              |
+----------------+-----------------------+----------------+-------------------------------------------------------------+
| "DEV-901"      | "Xiaomi Redmi Note 11"| 4              | ["Daniel Oliveira", "Eduardo Lima", "Fabiana Rocha", ...]    |
+----------------+-----------------------+----------------+-------------------------------------------------------------+
```

---

### 2. Detecção de Transferências Circulares (*Smurfing / AML*)
Localiza ciclos de transferências onde o recurso percorre de 3 a 6 intermediários e retorna à conta original.

```cypher
MATCH path = (origem:Conta)-[:TRANSFERIU*3..6]->(origem)
WITH path, 
     [n in nodes(path) | n.numero] AS contas_no_ciclo,
     [r in relationships(path) | r.valor] AS valores,
     length(path) AS saltos
RETURN 
    contas_no_ciclo,
    saltos,
    valores,
    reduce(total = 0.0, v in valores | total + v) AS volume_total_circulado;
```
**Resultado:**
- Ciclo detectado: `CTA-2001 -> CTA-2002 -> CTA-2003 -> CTA-2008 -> CTA-2001`
- Volume Total Lavado: **R$ 97.000,00** em 4 saltos.

---

### 3. Expansão de Subgrafo de Investigação (Compliance / 360°)
Obtém todo o subgrafo de vínculos a até 2 saltos a partir de um alvo investigado:

```cypher
MATCH (alvo:Cliente { cpf: '444.555.666-04' })
MATCH path = (alvo)-[*1..2]-(vizinho)
RETURN path;
```

---

## 🛠️ Troubleshooting & "Cicatrizes" de Produção

Durante o desenvolvimento deste projeto com Neo4j 5, foram enfrentados desafios comuns do mundo real. Abaixo estão documentados os problemas e as soluções adotadas:

### 1. Sintaxe de Constraints no Neo4j 5+
- **Sintoma:** O comando `CREATE CONSTRAINT ON (c:Cliente) ASSERT c.id IS UNIQUE` falha no Neo4j 5 com erro de sintaxe.
- **Causa:** A sintaxe com `ASSERT` foi descontinuada na versão 5 em favor do padrão Cypher unificado.
- **Solução:** Utilizar a nova sintaxe:
  ```cypher
  CREATE CONSTRAINT unique_cliente_id IF NOT EXISTS
  FOR (c:Cliente) REQUIRE c.id IS UNIQUE;
  ```

### 2. Conversão de Tipos e Tratamento de Nulos no `LOAD CSV`
- **Sintoma:** Propriedades numéricas lidas via CSV como strings causavam falha nas operações matemáticas (`sum()` e ordenações numéricas ordenavam lexicograficamente, ex: `"100"` antes de `"20"`).
- **Solução:** Aplicar casting explícito com `toFloat()`, `toInteger()`, `date()` e `datetime()`, além de usar `coalesce()` para evitar valores nulos indesejados.

### 3. Descontinuação de `USING PERIODIC COMMIT`
- **Sintoma:** Em bases massivas, `USING PERIODIC COMMIT` gera aviso de depreciação/erro no Neo4j 5.
- **Solução:** Em bases com milhões de linhas, adotar a nova cláusula estruturada:
  ```cypher
  LOAD CSV WITH HEADERS FROM 'file:///transacoes.csv' AS row
  CALL {
      WITH row
      // Lógica de MERGE/CREATE
  } IN TRANSACTIONS OF 5000 ROWS;
  ```

### 4. Permissões de Volume e Caminho de Importação no Docker
- **Sintoma:** Erro `Couldn't load the external resource at: file:///clientes.csv`.
- **Causa:** O Neo4j restringe o comando `LOAD CSV` ao diretório seguro `/var/lib/neo4j/import`.
- **Solução:** Mapeamento explícito no `docker-compose.yml`:
  ```yaml
  volumes:
    - ./datasets:/var/lib/neo4j/import:ro
  ```

### 5. `LOAD CSV` com `file:///` no Neo4j AuraDB
- **Sintoma:** Erro `Couldn't load the external resource at: file:///clientes.csv` ao tentar rodar `02_load_data.cypher` no Neo4j Aura.
- **Causa:** Por ser um serviço gerenciado em nuvem, o Neo4j AuraDB desabilita o acesso a arquivos locais via protocolo `file:///`.
- **Solução:** Utilizar o script autocontido [`scripts/seed_quickstart.cypher`](scripts/seed_quickstart.cypher), importar os CSVs pela aba **Import** do Aura Workspace ou hospedar os CSVs no GitHub e usar a URL pública `https://raw.githubusercontent.com/...` no `LOAD CSV`.

### 6. Mistura de Comandos de Schema (DDL) e Dados (DML) na mesma transação
- **Sintoma:** Erro `Cannot perform data updates in a transaction that has performed schema updates` ao rodar constraints e `CREATE` juntos.
- **Causa:** O Neo4j não permite criar índices/constraints e inserir nós dentro da mesma transação.
- **Solução:** Separar a criação de schema ([`scripts/01_constraints_indexes.cypher`](scripts/01_constraints_indexes.cypher)) da carga de dados ([`scripts/seed_quickstart.cypher`](scripts/seed_quickstart.cypher)) e habilitar múltiplas instruções separadas por `;` no editor do Aura Query.

---

## 🎓 Instruções de Entrega na DIO

1. Crie/abra o repositório no seu GitHub (`https://github.com/AlexandreG3k/Dio-Neo4j`).
2. Faça o push de todos os arquivos deste projeto:
   ```bash
   git init
   git add .
   git commit -m "feat: implementacao completa do projeto neo4j antifraude"
   git branch -M main
   git remote add origin https://github.com/AlexandreG3k/Dio-Neo4j.git
   git push -u origin main
   ```
3. Copie a URL do seu repositório no GitHub.
4. Acesse a plataforma da **DIO**, clique no botão **Entregar Desafio**, cole o link e inclua um breve resumo destacando a modelagem em grafos para detecção de anéis de fraude e lavagem de dinheiro!

---

## 👨‍💻 Autor & Licença

Projeto desenvolvido para fins educacionais e de portfólio profissional no ecossistema da **DIO**.

Distribuído sob a licença **MIT**. Consulte `LICENSE` para mais detalhes.
