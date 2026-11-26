// ==============================================================================
// PASSO 2 (OPÇÃO B): CARGA RÁPIDA COM CREATE (SEM PRECISAR DE CSV)
// Pré-requisito: Execute o 01_constraints_indexes.cypher antes deste script.
// ==============================================================================

CREATE
  // 1. Clientes legítimos
  (c1:Cliente { id: 'CLI-001', cpf: '111.222.333-01', nome: 'Alice Silva', status: 'ATIVO' }),
  (c2:Cliente { id: 'CLI-002', cpf: '222.333.444-02', nome: 'Bernardo Santos', status: 'ATIVO' }),
  (c3:Cliente { id: 'CLI-003', cpf: '333.444.555-03', nome: 'Carolina Mendes', status: 'ATIVO' }),
  (c7:Cliente { id: 'CLI-007', cpf: '777.888.999-07', nome: 'Gabriel Souza', status: 'ATIVO' }),

  // 2. Clientes suspeitos (compartilham celular, endereço e trocam PIX entre si)
  (c4:Cliente { id: 'CLI-004', cpf: '444.555.666-04', nome: 'Daniel Oliveira', status: 'SUSPEITO' }),
  (c5:Cliente { id: 'CLI-005', cpf: '555.666.777-05', nome: 'Eduardo Lima', status: 'SUSPEITO' }),
  (c6:Cliente { id: 'CLI-006', cpf: '666.777.888-06', nome: 'Fabiana Rocha', status: 'SUSPEITO' }),
  (c8:Cliente { id: 'CLI-008', cpf: '888.999.000-08', nome: 'Helena Castro', status: 'SUSPEITO' }),

  // 3. Endereços
  (e1:Endereco { id: 'END-101', logradouro: 'Avenida Paulista', numero: 1000, cidade: 'Sao Paulo', estado: 'SP' }),
  (e2:Endereco { id: 'END-102', logradouro: 'Rua Oscar Freire', numero: 500, cidade: 'Sao Paulo', estado: 'SP' }),
  (e3:Endereco { id: 'END-103', logradouro: 'Avenida Atlantica', numero: 1500, cidade: 'Rio de Janeiro', estado: 'RJ' }),
  (e7:Endereco { id: 'END-107', logradouro: 'Rua da Bahia', numero: 200, cidade: 'Belo Horizonte', estado: 'MG' }),
  (eFraud:Endereco { id: 'END-303', logradouro: 'Rua das Camelias', numero: 42, cidade: 'Osasco', estado: 'SP' }),

  // 4. Dispositivos
  (d1:Dispositivo { id: 'DEV-001', modelo: 'iPhone 14', ip: '189.40.12.5' }),
  (d2:Dispositivo { id: 'DEV-002', modelo: 'Samsung Galaxy S22', ip: '177.18.23.44' }),
  (d3:Dispositivo { id: 'DEV-003', modelo: 'MacBook Pro M2', ip: '201.86.101.9' }),
  (d7:Dispositivo { id: 'DEV-007', modelo: 'Motorola Edge 30', ip: '179.155.60.2' }),
  (dFraud:Dispositivo { id: 'DEV-901', modelo: 'Xiaomi Redmi Note 11', ip: '192.168.1.100' }),

  // 5. Contas bancárias
  (cta1:Conta { numero: 'CTA-1001', banco: 'Nubank', saldo: 15420.50, status: 'ATIVA' }),
  (cta2:Conta { numero: 'CTA-1002', banco: 'Itau', saldo: 8500.00, status: 'ATIVA' }),
  (cta3:Conta { numero: 'CTA-1003', banco: 'Bradesco', saldo: 32000.75, status: 'ATIVA' }),
  (cta7:Conta { numero: 'CTA-1007', banco: 'Inter', saldo: 9400.20, status: 'ATIVA' }),
  (cta4:Conta { numero: 'CTA-2001', banco: 'FintechX', saldo: 450.00, status: 'BLOQUEADA' }),
  (cta5:Conta { numero: 'CTA-2002', banco: 'FintechX', saldo: 120.00, status: 'BLOQUEADA' }),
  (cta6:Conta { numero: 'CTA-2003', banco: 'FintechY', saldo: 35.00, status: 'BLOQUEADA' }),
  (cta8:Conta { numero: 'CTA-2008', banco: 'FintechX', saldo: 890.00, status: 'BLOQUEADA' }),

  // 6. Relacionamentos: Cliente -> Endereço
  (c1)-[:RESIDE_EM]->(e1),
  (c2)-[:RESIDE_EM]->(e2),
  (c3)-[:RESIDE_EM]->(e3),
  (c7)-[:RESIDE_EM]->(e7),
  (c4)-[:RESIDE_EM]->(eFraud),
  (c5)-[:RESIDE_EM]->(eFraud),
  (c6)-[:RESIDE_EM]->(eFraud),
  (c8)-[:RESIDE_EM]->(eFraud),

  // 7. Relacionamentos: Cliente -> Conta
  (c1)-[:TITULAR_DE]->(cta1),
  (c2)-[:TITULAR_DE]->(cta2),
  (c3)-[:TITULAR_DE]->(cta3),
  (c7)-[:TITULAR_DE]->(cta7),
  (c4)-[:TITULAR_DE]->(cta4),
  (c5)-[:TITULAR_DE]->(cta5),
  (c6)-[:TITULAR_DE]->(cta6),
  (c8)-[:TITULAR_DE]->(cta8),

  // 8. Relacionamentos: Cliente -> Dispositivo
  (c1)-[:UTILIZOU]->(d1),
  (c2)-[:UTILIZOU]->(d2),
  (c3)-[:UTILIZOU]->(d3),
  (c7)-[:UTILIZOU]->(d7),
  (c4)-[:UTILIZOU]->(dFraud),
  (c5)-[:UTILIZOU]->(dFraud),
  (c6)-[:UTILIZOU]->(dFraud),
  (c8)-[:UTILIZOU]->(dFraud),

  // 9. Transferências legítimas
  (cta1)-[:TRANSFERIU { id: 'TX-1001', valor: 150.00, data: date('2023-08-10'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta2),
  (cta2)-[:TRANSFERIU { id: 'TX-1002', valor: 320.50, data: date('2023-08-11'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta3),
  (cta1)-[:TRANSFERIU { id: 'TX-1003', valor: 500.00, data: date('2023-08-15'), tipo: 'TED', status: 'CONCLUIDA' }]->(cta7),

  // 10. Transferências suspeitas (ciclo fechado entre 4 contas)
  (cta4)-[:TRANSFERIU { id: 'TX-9001', valor: 25000.00, data: date('2023-09-03'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta5),
  (cta5)-[:TRANSFERIU { id: 'TX-9002', valor: 24500.00, data: date('2023-09-03'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta6),
  (cta6)-[:TRANSFERIU { id: 'TX-9003', valor: 24000.00, data: date('2023-09-03'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta8),
  (cta8)-[:TRANSFERIU { id: 'TX-9004', valor: 23500.00, data: date('2023-09-03'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta4),
  (cta4)-[:TRANSFERIU { id: 'TX-9005', valor: 15.00, data: date('2023-09-03'), tipo: 'PIX', status: 'REJEITADA' }]->(cta1),
  (cta8)-[:TRANSFERIU { id: 'TX-9006', valor: 4800.00, data: date('2023-09-04'), tipo: 'PIX', status: 'CONCLUIDA' }]->(cta5);
