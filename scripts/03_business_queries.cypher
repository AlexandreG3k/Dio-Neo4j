// ==============================================================================
// PASSO 3: CONSULTAS DE NEGÓCIO (EXECUTE UMA DE CADA VEZ NO NEO4J AURA)
// ==============================================================================

// 1. VER O MODELO (ESQUEMA) DO GRAFO
CALL db.schema.visualization();

// 2. VER TODO O GRAFO NA TELA
MATCH (n)-[r]->(m)
RETURN n, r, m;

// 3. QUEM COMPARTILHA O MESMO DISPOSITIVO? (Tabela)
// Regra de fraude: mais de 1 cliente usando o mesmo aparelho celular
MATCH (c:Cliente)-[:UTILIZOU]->(d:Dispositivo)
WITH d, count(c) AS total_clientes, collect(c.nome) AS clientes
WHERE total_clientes > 1
RETURN d.id AS dispositivo, d.modelo AS modelo, total_clientes, clientes;

// 4. QUEM MORA NO MESMO ENDEREÇO? (Tabela)
// Regra de fraude: vários clientes distintos cadastrados no mesmo endereço
MATCH (c:Cliente)-[:RESIDE_EM]->(e:Endereco)
WITH e, count(c) AS total_moradores, collect(c.nome) AS clientes
WHERE total_moradores > 1
RETURN e.id AS endereco, e.logradouro AS rua, e.cidade AS cidade, total_moradores, clientes;

// 5. EXISTEM TRANSFERÊNCIAS EM CICLO? (Visual / Grafo)
// Regra de fraude: dinheiro sai de uma conta, passa por outras e volta para a mesma
MATCH path = (c:Conta)-[:TRANSFERIU*3..5]->(c)
RETURN path;

// 6. QUANTO CADA CONTA SUSPEITA MOVIMENTOU? (Tabela)
MATCH (c:Conta)-[t:TRANSFERIU]->()
WHERE c.status = 'BLOQUEADA'
RETURN c.numero AS conta, count(t) AS qtd_envios, sum(t.valor) AS total_enviado
ORDER BY total_enviado DESC;
