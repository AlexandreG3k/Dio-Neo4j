// ==============================================================================
// PROJETO: Detecção de Fraude Financeira e Análise de Vínculos (Neo4j)
// SCRIPT: 01_constraints_indexes.cypher
// OBJETIVO: Criação de restrições de integridade (unicidade) e índices de busca
// COMPATIBILIDADE: Neo4j 5.x+
// ==============================================================================

// 1. Garantir unicidade do identificador e CPF do Cliente
CREATE CONSTRAINT unique_cliente_id IF NOT EXISTS
FOR (c:Cliente) REQUIRE c.id IS UNIQUE;

CREATE CONSTRAINT unique_cliente_cpf IF NOT EXISTS
FOR (c:Cliente) REQUIRE c.cpf IS UNIQUE;

// 2. Garantir unicidade do número da Conta bancária
CREATE CONSTRAINT unique_conta_numero IF NOT EXISTS
FOR (ct:Conta) REQUIRE ct.numero IS UNIQUE;

// 3. Garantir unicidade do Dispositivo
CREATE CONSTRAINT unique_dispositivo_id IF NOT EXISTS
FOR (d:Dispositivo) REQUIRE d.id IS UNIQUE;

// 4. Garantir unicidade do Endereço
CREATE CONSTRAINT unique_endereco_id IF NOT EXISTS
FOR (e:Endereco) REQUIRE e.id IS UNIQUE;

// 5. Garantir unicidade do identificador da Transação
CREATE CONSTRAINT unique_transacao_id IF NOT EXISTS
FOR (t:Transacao) REQUIRE t.id IS UNIQUE;

// ------------------------------------------------------------------------------
// ÍNDICES SECUNDÁRIOS PARA OTIMIZAÇÃO DE BUSCA E FILTROS DE NEGÓCIO
// ------------------------------------------------------------------------------

// Índice para busca rápida de clientes por status (ex: ATIVO vs SUSPEITO)
CREATE INDEX idx_cliente_status IF NOT EXISTS
FOR (c:Cliente) ON (c.status);

// Índice para busca de transações por data/hora
CREATE INDEX idx_transacao_data IF NOT EXISTS
FOR (t:Transacao) ON (t.data_hora);

// Índice no relacionamento TRANSFERIU para buscas por intervalo de valores
CREATE INDEX idx_rel_transferiu_valor IF NOT EXISTS
FOR ()-[r:TRANSFERIU]-() ON (r.valor);
