// ==============================================================================
// PASSO 2 (OPÇÃO A): CARGA DOS DADOS VIA LOAD CSV (DIRETO DO GITHUB)
// Pré-requisito: Ter executado o 01_constraints_indexes.cypher e o repositório
//                estar público no GitHub (branch main).
// ==============================================================================

// 1. Carregar Clientes
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/clientes.csv' AS row
MERGE (c:Cliente { id: row.cliente_id })
SET c.cpf = row.cpf,
    c.nome = row.nome,
    c.status = row.status;

// 2. Carregar Endereços e ligar aos Clientes (:RESIDE_EM)
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/enderecos.csv' AS row
MERGE (e:Endereco { id: row.endereco_id })
SET e.logradouro = row.logradouro,
    e.numero = toInteger(row.numero),
    e.cidade = row.cidade,
    e.estado = row.estado
WITH e, row
MATCH (c:Cliente { id: row.cliente_id })
MERGE (c)-[:RESIDE_EM]->(e);

// 3. Carregar Contas e ligar aos Clientes (:TITULAR_DE)
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/contas.csv' AS row
MERGE (ct:Conta { numero: row.numero_conta })
SET ct.banco = row.banco,
    ct.saldo = toFloat(row.saldo),
    ct.status = row.status
WITH ct, row
MATCH (c:Cliente { id: row.cliente_id })
MERGE (c)-[:TITULAR_DE]->(ct);

// 4. Carregar Dispositivos e ligar aos Clientes (:UTILIZOU)
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/dispositivos.csv' AS row
MERGE (d:Dispositivo { id: row.dispositivo_id })
SET d.modelo = row.modelo,
    d.ip = row.ip
WITH d, row
MATCH (c:Cliente { id: row.cliente_id })
MERGE (c)-[:UTILIZOU]->(d);

// 5. Carregar Transferências entre Contas (:TRANSFERIU)
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/transacoes.csv' AS row
MATCH (origem:Conta { numero: row.origem_conta })
MATCH (destino:Conta { numero: row.destino_conta })
MERGE (origem)-[t:TRANSFERIU { id: row.transacao_id }]->(destino)
SET t.valor = toFloat(row.valor),
    t.data = date(row.data),
    t.tipo = row.tipo,
    t.status = row.status;
