# 💼 Casos de Uso de Negócio e Evidências Analíticas

Este documento detalha as perguntas de negócio reais que o grafo responde, os padrões de ataque investigados e os resultados retornados pelas consultas Cypher.

---

## Caso 1: Detecção de Dispositivos Compartilhados (Device Sharing Ring)

### 🎯 Contexto & Problema
Fraudadores profissionais frequentemente adquirem dados vazados na Dark Web, criam cadastros falsos e utilizam emuladores Android ou o mesmo aparelho físico para controlar simultaneamente várias contas.

### 🔍 Query Cypher
```cypher
MATCH (d:Dispositivo)<-[u:UTILIZOU]-(c:Cliente)
WITH d, count(DISTINCT c) AS total_clientes, collect(c.nome) AS nomes_clientes, collect(c.cpf) AS cpfs
WHERE total_clientes > 1
RETURN 
    d.id AS dispositivo_id,
    d.modelo AS modelo,
    d.ip_recorrente AS ip,
    total_clientes,
    nomes_clientes,
    cpfs
ORDER BY total_clientes DESC;
```

### 📊 Resultado Esperado
| dispositivo_id | modelo | ip | total_clientes | nomes_clientes | cpfs |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `DEV-901` | Xiaomi Redmi Note 11 | `192.168.1.100` | 4 | `["Daniel Oliveira", "Eduardo Lima", "Fabiana Rocha", "Helena Castro"]` | `["444.555.666-04", ...]` |

> **Insight de Negócio**: Identificamos um hardware único associado a 4 CPFs distintos com cadastros realizados em dias consecutivos. Este padrão indica **fraude em lote** gerida por um mesmo operador.

---

## Caso 2: Anel de Identidade Sintética (Endereço Compartilhado)

### 🎯 Contexto & Problema
A criação de identidades sintéticas mistura dados reais e fictícios. Frequentemente, correspondências bancárias e faturas são direcionadas para um mesmo "endereço seguro" controlado pela quadrilha.

### 🔍 Query Cypher
```cypher
MATCH (e:Endereco)<-[:RESIDE_EM]-(c:Cliente)
WITH e, count(DISTINCT c) AS total_moradores, collect(c.nome) AS clientes, collect(c.status) AS status_lista
WHERE total_moradores > 1
RETURN 
    e.id AS endereco_id,
    e.logradouro + ', ' + toString(e.numero) + ' - ' + e.bairro + ' (' + e.cidade + '/' + e.estado + ')' AS endereco_completo,
    total_moradores,
    clientes,
    status_lista
ORDER BY total_moradores DESC;
```

### 📊 Resultado Esperado
| endereco_id | endereco_completo | total_moradores | clientes | status_lista |
| :--- | :--- | :--- | :--- | :--- |
| `END-303` | Rua das Camelias, 42 - Jardim das Flores (Osasco/SP) | 4 | `["Daniel Oliveira", "Eduardo Lima", "Fabiana Rocha", "Helena Castro"]` | `["SUSPEITO", "SUSPEITO", "SUSPEITO", "SUSPEITO"]` |

---

## Caso 3: Detecção de Transferências Circulares (Smurfing / Lavagem de Dinheiro)

### 🎯 Contexto & Problema
Para despistar os sistemas de monitoramento AML (*Anti-Money Laundering*), criminosos pulverizam transações financeiras em ciclos fechados onde o dinheiro transita por contas laranjas antes de retornar ao beneficiário final. Detectar isso em SQL tradicional exigiria auto-joins com profundidade desconhecida; em grafos, é uma simples busca de ciclo direcionado.

### 🔍 Query Cypher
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
    reduce(total = 0.0, v in valores | total + v) AS volume_total_circulado
ORDER BY saltos ASC, volume_total_circulado DESC;
```

### 📊 Resultado Esperado
| contas_no_ciclo | saltos | valores | volume_total_circulado |
| :--- | :--- | :--- | :--- |
| `["CTA-2001", "CTA-2002", "CTA-2003", "CTA-2008", "CTA-2001"]` | 4 | `[25000.0, 24500.0, 24000.0, 23500.0]` | **R$ 97.000,00** |

> **Insight de Negócio**: Nota-se uma retenção de R$ 500,00 a cada repasse (comissão da mula/intermediário). O ciclo completo de 4 contas movimenta R$ 97.000,00 em menos de uma hora na madrugada.

---

## Caso 4: Rastreamento de Subgrafo a partir de um Suspeito

### 🎯 Contexto & Problema
Quando o time de investigação precisa abrir um dossiê para as autoridades policiais ou COAF, é fundamental obter em um clique a árvore completa de relações de um investigado.

### 🔍 Query Cypher
```cypher
MATCH (alvo:Cliente { cpf: '444.555.666-04' })
MATCH path = (alvo)-[*1..2]-(vizinho)
RETURN path;
```

### 🌐 Visualização do Grafo no Neo4j Browser
O Neo4j renderiza visualmente a estrela conectando o nó de Daniel Oliveira ao dispositivo `DEV-901`, ao endereço `END-303`, à sua conta `CTA-2001`, e por transitividade aos outros três comparsas e suas respectivas contas interligadas pelas transferências financeiras.

---

## Caso 5: Contas "Mula" / Passagem de Recursos (Hubs de Liquidez)

### 🎯 Contexto & Problema
Identificar contas que recebem valores elevados e realizam saques ou transferências com retenção mínima de saldo (comportamento típico de conta de passagem).

### 🔍 Query Cypher
```cypher
MATCH (c:Conta)
OPTIONAL MATCH (origem:Conta)-[in_tx:TRANSFERIU]->(c)
OPTIONAL MATCH (c)-[out_tx:TRANSFERIU]->(destino:Conta)
WITH c, 
     count(DISTINCT in_tx) AS total_entradas,
     coalesce(sum(in_tx.valor), 0.0) AS volume_entrada,
     count(DISTINCT out_tx) AS total_saidas,
     coalesce(sum(out_tx.valor), 0.0) AS volume_saida
WHERE total_entradas > 0 AND total_saidas > 0
RETURN 
    c.numero AS conta,
    c.banco AS banco,
    c.saldo AS saldo_atual,
    total_entradas,
    volume_entrada,
    total_saidas,
    volume_saida,
    abs(volume_entrada - volume_saida) AS retencao_estimada
ORDER BY volume_entrada DESC;
```
