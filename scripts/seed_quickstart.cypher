// ==============================================================================
// PROJETO: Detecção de Fraude Financeira e Análise de Vínculos (Neo4j)
// SCRIPT: seed_quickstart.cypher
// OBJETIVO: Carga autocontida (Zero Dependencies) para Neo4j AuraDB, Sandbox
//           ou Neo4j Desktop (sem depender de LOAD CSV local).
// PRÉ-REQUISITO: Execute primeiro o script 01_constraints_indexes.cypher!
//                (Separado propositalmente para evitar erro de DDL + DML na
//                 mesma transação no Neo4j Aura Query.)
// ==============================================================================

CREATE
  // --------------------------------------------------------------------------
  // 1. CLIENTES
  // --------------------------------------------------------------------------
  // Clientes Legítimos
  (c1:Cliente { id: 'CLI-001', cpf: '111.222.333-01', nome: 'Alice Silva', email: 'alice.silva@exemplo.com.br', telefone: '+5511988880001', data_cadastro: date('2023-01-15'), status: 'ATIVO' }),
  (c2:Cliente { id: 'CLI-002', cpf: '222.333.444-02', nome: 'Bernardo Santos', email: 'bernardo.santos@exemplo.com.br', telefone: '+5511988880002', data_cadastro: date('2023-02-10'), status: 'ATIVO' }),
  (c3:Cliente { id: 'CLI-003', cpf: '333.444.555-03', nome: 'Carolina Mendes', email: 'carolina.mendes@exemplo.com.br', telefone: '+5521977770003', data_cadastro: date('2023-03-05'), status: 'ATIVO' }),
  (c7:Cliente { id: 'CLI-007', cpf: '777.888.999-07', nome: 'Gabriel Souza', email: 'gabriel.souza@exemplo.com.br', telefone: '+5531988880007', data_cadastro: date('2023-05-12'), status: 'ATIVO' }),

  // Clientes Suspeitos (Anel de Fraude de Identidade Sintética)
  (c4:Cliente { id: 'CLI-004', cpf: '444.555.666-04', nome: 'Daniel Oliveira', email: 'daniel.oliveira@tempmail.org', telefone: '+5511966669999', data_cadastro: date('2023-08-20'), status: 'SUSPEITO' }),
  (c5:Cliente { id: 'CLI-005', cpf: '555.666.777-05', nome: 'Eduardo Lima', email: 'eduardo.lima@tempmail.org', telefone: '+5511966669999', data_cadastro: date('2023-08-22'), status: 'SUSPEITO' }),
  (c6:Cliente { id: 'CLI-006', cpf: '666.777.888-06', nome: 'Fabiana Rocha', email: 'fabiana.rocha@tempmail.org', telefone: '+5511966669999', data_cadastro: date('2023-08-23'), status: 'SUSPEITO' }),
  (c8:Cliente { id: 'CLI-008', cpf: '888.999.000-08', nome: 'Helena Castro', email: 'helena.castro@tempmail.org', telefone: '+5541999990008', data_cadastro: date('2023-09-01'), status: 'SUSPEITO' }),

  // --------------------------------------------------------------------------
  // 2. ENDEREÇOS
  // --------------------------------------------------------------------------
  (e1:Endereco { id: 'END-101', logradouro: 'Avenida Paulista', numero: 1000, bairro: 'Bela Vista', cidade: 'Sao Paulo', estado: 'SP', cep: '01310-100' }),
  (e2:Endereco { id: 'END-102', logradouro: 'Rua Oscar Freire', numero: 500, bairro: 'Cerqueira Cesar', cidade: 'Sao Paulo', estado: 'SP', cep: '01426-001' }),
  (e3:Endereco { id: 'END-103', logradouro: 'Avenida Atlantica', numero: 1500, bairro: 'Copacabana', cidade: 'Rio de Janeiro', estado: 'RJ', cep: '22070-000' }),
  (e7:Endereco { id: 'END-107', logradouro: 'Rua da Bahia', numero: 200, bairro: 'Centro', cidade: 'Belo Horizonte', estado: 'MG', cep: '30160-010' }),
  (eFraud:Endereco { id: 'END-303', logradouro: 'Rua das Camelias', numero: 42, bairro: 'Jardim das Flores', cidade: 'Osasco', estado: 'SP', cep: '06000-000' }),

  // --------------------------------------------------------------------------
  // 3. DISPOSITIVOS
  // --------------------------------------------------------------------------
  (d1:Dispositivo { id: 'DEV-001', tipo: 'SMARTPHONE', modelo: 'iPhone 14', sistema_operacional: 'iOS 16.5', ip_recorrente: '189.40.12.5' }),
  (d2:Dispositivo { id: 'DEV-002', tipo: 'SMARTPHONE', modelo: 'Samsung Galaxy S22', sistema_operacional: 'Android 13', ip_recorrente: '177.18.23.44' }),
  (d3:Dispositivo { id: 'DEV-003', tipo: 'NOTEBOOK', modelo: 'MacBook Pro M2', sistema_operacional: 'macOS 13.4', ip_recorrente: '201.86.101.9' }),
  (d7:Dispositivo { id: 'DEV-007', tipo: 'SMARTPHONE', modelo: 'Motorola Edge 30', sistema_operacional: 'Android 13', ip_recorrente: '179.155.60.2' }),
  (dFraud:Dispositivo { id: 'DEV-901', tipo: 'SMARTPHONE', modelo: 'Xiaomi Redmi Note 11', sistema_operacional: 'Android 12', ip_recorrente: '192.168.1.100' }),

  // --------------------------------------------------------------------------
  // 4. CONTAS BANCÁRIAS
  // --------------------------------------------------------------------------
  (cta1:Conta { numero: 'CTA-1001', tipo: 'CORRENTE', banco: 'Nubank', saldo: 15420.50, data_abertura: date('2023-01-16'), status: 'ATIVA' }),
  (cta2:Conta { numero: 'CTA-1002', tipo: 'POUPANCA', banco: 'Itau', saldo: 8500.00, data_abertura: date('2023-02-12'), status: 'ATIVA' }),
  (cta3:Conta { numero: 'CTA-1003', tipo: 'CORRENTE', banco: 'Bradesco', saldo: 32000.75, data_abertura: date('2023-03-08'), status: 'ATIVA' }),
  (cta7:Conta { numero: 'CTA-1007', tipo: 'CORRENTE', banco: 'Inter', saldo: 9400.20, data_abertura: date('2023-05-15'), status: 'ATIVA' }),

  (cta4:Conta { numero: 'CTA-2001', tipo: 'PAGAMENTO', banco: 'FintechX', saldo: 450.00, data_abertura: date('2023-08-20'), status: 'BLOQUEADA' }),
  (cta5:Conta { numero: 'CTA-2002', tipo: 'PAGAMENTO', banco: 'FintechX', saldo: 120.00, data_abertura: date('2023-08-22'), status: 'BLOQUEADA' }),
  (cta6:Conta { numero: 'CTA-2003', tipo: 'PAGAMENTO', banco: 'FintechY', saldo: 35.00, data_abertura: date('2023-08-23'), status: 'BLOQUEADA' }),
  (cta8:Conta { numero: 'CTA-2008', tipo: 'PAGAMENTO', banco: 'FintechX', saldo: 890.00, data_abertura: date('2023-09-02'), status: 'BLOQUEADA' }),

  // --------------------------------------------------------------------------
  // 5. NÓS DE TRANSAÇÃO (AUDITORIA)
  // --------------------------------------------------------------------------
  (tx1:Transacao { id: 'TX-1001', valor: 150.00, data_hora: datetime('2023-08-10T14:22:10'), tipo: 'PIX', status: 'CONCLUIDA' }),
  (tx2:Transacao { id: 'TX-1002', valor: 320.50, data_hora: datetime('2023-08-11T18:05:00'), tipo: 'PIX', status: 'CONCLUIDA' }),
  (tx3:Transacao { id: 'TX-1003', valor: 500.00, data_hora: datetime('2023-08-15T09:12:30'), tipo: 'TED', status: 'CONCLUIDA' }),
  (tx91:Transacao { id: 'TX-9001', valor: 25000.00, data_hora: datetime('2023-09-03T02:10:00'), tipo: 'PIX', status: 'CONCLUIDA' }),
  (tx92:Transacao { id: 'TX-9002', valor: 24500.00, data_hora: datetime('2023-09-03T02:25:00'), tipo: 'PIX', status: 'CONCLUIDA' }),
  (tx93:Transacao { id: 'TX-9003', valor: 24000.00, data_hora: datetime('2023-09-03T02:40:00'), tipo: 'PIX', status: 'CONCLUIDA' }),
  (tx94:Transacao { id: 'TX-9004', valor: 23500.00, data_hora: datetime('2023-09-03T03:00:00'), tipo: 'PIX', status: 'CONCLUIDA' }),
  (tx95:Transacao { id: 'TX-9005', valor: 15.00, data_hora: datetime('2023-09-03T03:15:00'), tipo: 'PIX', status: 'REJEITADA' }),
  (tx96:Transacao { id: 'TX-9006', valor: 4800.00, data_hora: datetime('2023-09-04T11:20:00'), tipo: 'PIX', status: 'CONCLUIDA' }),

  // --------------------------------------------------------------------------
  // 6. RELACIONAMENTOS ESTRUTURAIS
  // --------------------------------------------------------------------------
  // Cliente -> Endereço
  (c1)-[:RESIDE_EM]->(e1),
  (c2)-[:RESIDE_EM]->(e2),
  (c3)-[:RESIDE_EM]->(e3),
  (c7)-[:RESIDE_EM]->(e7),
  (c4)-[:RESIDE_EM]->(eFraud),
  (c5)-[:RESIDE_EM]->(eFraud),
  (c6)-[:RESIDE_EM]->(eFraud),
  (c8)-[:RESIDE_EM]->(eFraud),

  // Cliente -> Conta
  (c1)-[:TITULAR_DE]->(cta1),
  (c2)-[:TITULAR_DE]->(cta2),
  (c3)-[:TITULAR_DE]->(cta3),
  (c7)-[:TITULAR_DE]->(cta7),
  (c4)-[:TITULAR_DE]->(cta4),
  (c5)-[:TITULAR_DE]->(cta5),
  (c6)-[:TITULAR_DE]->(cta6),
  (c8)-[:TITULAR_DE]->(cta8),

  // Cliente -> Dispositivo
  (c1)-[:UTILIZOU { data_primeiro_acesso: datetime('2023-01-16T10:15:00'), total_acessos: 45 }]->(d1),
  (c2)-[:UTILIZOU { data_primeiro_acesso: datetime('2023-02-12T14:30:00'), total_acessos: 32 }]->(d2),
  (c3)-[:UTILIZOU { data_primeiro_acesso: datetime('2023-03-08T09:00:00'), total_acessos: 18 }]->(d3),
  (c7)-[:UTILIZOU { data_primeiro_acesso: datetime('2023-05-15T11:20:00'), total_acessos: 27 }]->(d7),
  (c4)-[:UTILIZOU { data_primeiro_acesso: datetime('2023-08-20T22:10:00'), total_acessos: 12 }]->(dFraud),
  (c5)-[:UTILIZOU { data_primeiro_acesso: datetime('2023-08-22T19:40:00'), total_acessos: 15 }]->(dFraud),
  (c6)-[:UTILIZOU { data_primeiro_acesso: datetime('2023-08-23T01:15:00'), total_acessos: 8 }]->(dFraud),
  (c8)-[:UTILIZOU { data_primeiro_acesso: datetime('2023-09-02T03:50:00'), total_acessos: 19 }]->(dFraud),

  // --------------------------------------------------------------------------
  // 7. FLUXOS FINANCEIROS (TRANSFERIU + DEBITOU / CREDITOU)
  // --------------------------------------------------------------------------
  // Transações Legítimas
  (cta1)-[:DEBITOU]->(tx1)-[:CREDITOU]->(cta2),
  (cta1)-[:TRANSFERIU { id: 'TX-1001', valor: 150.00, data_hora: datetime('2023-08-10T14:22:10'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta2),

  (cta2)-[:DEBITOU]->(tx2)-[:CREDITOU]->(cta3),
  (cta2)-[:TRANSFERIU { id: 'TX-1002', valor: 320.50, data_hora: datetime('2023-08-11T18:05:00'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta3),

  (cta1)-[:DEBITOU]->(tx3)-[:CREDITOU]->(cta7),
  (cta1)-[:TRANSFERIU { id: 'TX-1003', valor: 500.00, data_hora: datetime('2023-08-15T09:12:30'), tipo: 'TED', status: 'CONCLUIDA' }]->(cta7),

  // Transações Suspeitas (Ciclo Smurfing Circular + Tentativa de Contato com Conta Legítima)
  (cta4)-[:DEBITOU]->(tx91)-[:CREDITOU]->(cta5),
  (cta4)-[:TRANSFERIU { id: 'TX-9001', valor: 25000.00, data_hora: datetime('2023-09-03T02:10:00'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta5),

  (cta5)-[:DEBITOU]->(tx92)-[:CREDITOU]->(cta6),
  (cta5)-[:TRANSFERIU { id: 'TX-9002', valor: 24500.00, data_hora: datetime('2023-09-03T02:25:00'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta6),

  (cta6)-[:DEBITOU]->(tx93)-[:CREDITOU]->(cta8),
  (cta6)-[:TRANSFERIU { id: 'TX-9003', valor: 24000.00, data_hora: datetime('2023-09-03T02:40:00'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta8),

  (cta8)-[:DEBITOU]->(tx94)-[:CREDITOU]->(cta4),
  (cta8)-[:TRANSFERIU { id: 'TX-9004', valor: 23500.00, data_hora: datetime('2023-09-03T03:00:00'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta4),

  (cta4)-[:DEBITOU]->(tx95)-[:CREDITOU]->(cta1),
  (cta4)-[:TRANSFERIU { id: 'TX-9005', valor: 15.00, data_hora: datetime('2023-09-03T03:15:00'), tipo: 'PIX', status: 'REJEITADA' }]->(cta1),

  (cta8)-[:DEBITOU]->(tx96)-[:CREDITOU]->(cta5),
  (cta8)-[:TRANSFERIU { id: 'TX-9006', valor: 4800.00, data_hora: datetime('2023-09-04T11:20:00'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta5);
