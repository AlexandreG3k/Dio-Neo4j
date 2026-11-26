// ==============================================================================
// PROJETO: Detecção de Fraude Financeira e Análise de Vínculos (Neo4j)
// SCRIPT: 02_load_data.cypher
// OBJETIVO: Carga massiva e idempotente de dados via LOAD CSV
// PRE-REQUISITO: Executar 01_constraints_indexes.cypher previamente
// ==============================================================================

// ------------------------------------------------------------------------------
// 1. CARGA DE CLIENTES
// ------------------------------------------------------------------------------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/clientes.csv' AS row
MERGE (c:Cliente { id: row.cliente_id })
ON CREATE SET
    c.cpf = row.cpf,
    c.nome = row.nome,
    c.email = row.email,
    c.telefone = row.telefone,
    c.data_cadastro = date(row.data_cadastro),
    c.status = row.status,
    c.criado_em = datetime()
ON MATCH SET
    c.status = row.status,
    c.atualizado_em = datetime();

// ------------------------------------------------------------------------------
// 2. CARGA DE ENDEREÇOS E VÍNCULO RESIDE_EM
// ------------------------------------------------------------------------------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/enderecos.csv' AS row
MERGE (e:Endereco { id: row.endereco_id })
ON CREATE SET
    e.logradouro = row.logradouro,
    e.numero = toInteger(row.numero),
    e.bairro = row.bairro,
    e.cidade = row.cidade,
    e.estado = row.estado,
    e.cep = row.cep

WITH e, row
MATCH (c:Cliente { id: row.cliente_id })
MERGE (c)-[r:RESIDE_EM]->(e)
ON CREATE SET r.vinculado_em = datetime();

// ------------------------------------------------------------------------------
// 3. CARGA DE CONTAS E VÍNCULO TITULAR_DE
// ------------------------------------------------------------------------------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/contas.csv' AS row
MERGE (ct:Conta { numero: row.numero_conta })
ON CREATE SET
    ct.tipo = row.tipo,
    ct.banco = row.banco,
    ct.saldo = toFloat(row.saldo),
    ct.data_abertura = date(row.data_abertura),
    ct.status = row.status

WITH ct, row
MATCH (c:Cliente { id: row.cliente_id })
MERGE (c)-[r:TITULAR_DE]->(ct)
ON CREATE SET r.criado_em = datetime();

// ------------------------------------------------------------------------------
// 4. CARGA DE DISPOSITIVOS E VÍNCULO UTILIZOU
// ------------------------------------------------------------------------------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/dispositivos.csv' AS row
MERGE (d:Dispositivo { id: row.dispositivo_id })
ON CREATE SET
    d.tipo = row.tipo,
    d.modelo = row.modelo,
    d.sistema_operacional = row.sistema_operacional,
    d.ip_recorrente = row.ip_recorrente

WITH d, row
MATCH (c:Cliente { id: row.cliente_id })
MERGE (c)-[r:UTILIZOU]->(d)
ON CREATE SET
    r.data_primeiro_acesso = datetime(row.data_primeiro_acesso),
    r.total_acessos = 1
ON MATCH SET
    r.total_acessos = coalesce(r.total_acessos, 1) + 1;

// ------------------------------------------------------------------------------
// 5. CARGA DE TRANSAÇÕES FINANCEIRAS (RELACIONAMENTO TRANSFERIU + NÓ TRANSACAO)
// ------------------------------------------------------------------------------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/AlexandreG3k/Dio-Neo4j/main/datasets/transacoes.csv' AS row
MATCH (origem:Conta { numero: row.origem_conta })
MATCH (destino:Conta { numero: row.destino_conta })

// Criação do nó de auditoria da Transação
MERGE (t:Transacao { id: row.transacao_id })
ON CREATE SET
    t.valor = toFloat(row.valor),
    t.data_hora = datetime(row.data_hora),
    t.tipo = row.tipo,
    t.status = row.status

// Vínculos de auditoria de fluxo
MERGE (origem)-[:DEBITOU]->(t)
MERGE (t)-[:CREDITOU]->(destino)

// Relacionamento direto entre contas para otimizar travessia de caminhos de fraude
MERGE (origem)-[r:TRANSFERIU { id: row.transacao_id }]->(destino)
ON CREATE SET
    r.valor = toFloat(row.valor),
    r.data_hora = datetime(row.data_hora),
    r.tipo = row.tipo,
    r.status = row.status;
