// ==============================================================================
// PROJETO: Detecção de Fraude Financeira e Análise de Vínculos (Neo4j)
// SCRIPT: 03_business_queries.cypher
// OBJETIVO: Consultas analíticas e respostas a perguntas de negócio (Cypher)
// ==============================================================================

// ==============================================================================
// CASO 1: DETECÇÃO DE DISPOSITIVOS COMPARTILHADOS (DEVICE SHARING)
// Pergunta: Existem dispositivos que foram utilizados por mais de um cliente?
// Justificativa: Em fraudes bancárias, fraudadores usam o mesmo emulador/aparelho
//                para operar dezenas de contas 'laranjas' ou falsas.
// ==============================================================================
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


// ==============================================================================
// CASO 2: ANEL DE IDENTIDADE SINTÉTICA (MESMO ENDEREÇO RESIDENCIAL)
// Pergunta: Quais endereços concentram um número desproporcional de clientes cadastrados?
// Justificativa: Pessoas distintas cadastradas no mesmo endereço e operando contas
//                digitais geralmente caracterizam anéis de fraude de identidade sintética.
// ==============================================================================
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


// ==============================================================================
// CASO 3: DETECÇÃO DE TRANSFERÊNCIAS CIRCULARES (LAVAGEM DE DINHEIRO / SMURFING)
// Pergunta: Existem sequências de transações que formam um ciclo fechado
//           (ex: A -> B -> C -> D -> A)?
// Justificativa: Operações circulares são o padrão clássico de 'layering' (ocultação)
//                onde o dinheiro circula entre intermediários para despistar o compliance.
// ==============================================================================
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


// ==============================================================================
// CASO 4: INVESTIGAÇÃO DE GRAFO EXPANDIDO A PARTIR DE UM CPF SUSPEITO (SUBGRAFO)
// Pergunta: Dado o CPF '444.555.666-04' (Daniel Oliveira), qual é toda a sua
//           rede de conexões de até 2 saltos (dispositivos, contas, parceiros)?
// Justificativa: Dá suporte ao time de analistas de compliance (AML) com a visualização
//                completa da teia criminal ao redor de um alvo.
// ==============================================================================
MATCH (alvo:Cliente { cpf: '444.555.666-04' })
MATCH path = (alvo)-[*1..2]-(vizinho)
RETURN path;


// ==============================================================================
// CASO 5: IDENTIFICAÇÃO DE CONTAS "MULA" / CONCENTRADORAS DE FLUXO (CENTRALIDADE)
// Pergunta: Quais contas recebem transferências e repassam imediatamente quase
//           a totalidade dos recursos (comportamento de conta de passagem)?
// ==============================================================================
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


// ==============================================================================
// CASO 6: ANÁLISE DE CAMINHO MAIS CURTO (SHORTEST PATH)
// Pergunta: Existe vínculo direto ou indireto entre uma conta legítima (ex: CTA-1001)
//           e uma conta de alto risco (ex: CTA-2003)?
// ==============================================================================
MATCH (c1:Conta { numero: 'CTA-1001' }), (c2:Conta { numero: 'CTA-2003' })
MATCH path = shortestPath((c1)-[*]-(c2))
RETURN path;
