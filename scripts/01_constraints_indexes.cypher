// ==============================================================================
// PASSO 1: CRIAR RESTRIÇÕES DE UNICIDADE (CONSTRAINTS)
// Objetivo: Evitar nós duplicados (ex: dois clientes com o mesmo id)
// ==============================================================================

CREATE CONSTRAINT unique_cliente_id IF NOT EXISTS
FOR (c:Cliente) REQUIRE c.id IS UNIQUE;

CREATE CONSTRAINT unique_conta_numero IF NOT EXISTS
FOR (ct:Conta) REQUIRE ct.numero IS UNIQUE;

CREATE CONSTRAINT unique_dispositivo_id IF NOT EXISTS
FOR (d:Dispositivo) REQUIRE d.id IS UNIQUE;

CREATE CONSTRAINT unique_endereco_id IF NOT EXISTS
FOR (e:Endereco) REQUIRE e.id IS UNIQUE;
