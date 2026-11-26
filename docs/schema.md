# 📊 Modelo de Dados do Grafo (Graph Schema)

Este documento descreve detalhadamente o esquema conceitual, lógico e físico do banco de dados em grafos **Neo4j** utilizado no projeto de **Detecção de Fraude Financeira e Análise de Vínculos (AML)**.

---

## 1. Diagrama do Esquema (Graph Schema)

O diagrama abaixo ilustra os **Rótulos (Labels)** dos nós, suas propriedades e as **Direções e Tipos dos Relacionamentos**:

```mermaid
graph LR
    %% Definição de Nós
    Cliente("(:Cliente)<br/>id, cpf, nome, email, telefone, data_cadastro, status")
    Conta("(:Conta)<br/>numero, tipo, banco, saldo, data_abertura, status")
    Dispositivo("(:Dispositivo)<br/>id, tipo, modelo, sistema_operacional, ip_recorrente")
    Endereco("(:Endereco)<br/>id, logradouro, numero, bairro, cidade, estado, cep")
    Transacao("(:Transacao)<br/>id, valor, data_hora, tipo, status")

    %% Relacionamentos
    Cliente -->|TITULAR_DE| Conta
    Cliente -->|UTILIZOU| Dispositivo
    Cliente -->|RESIDE_EM| Endereco
    
    Conta -->|TRANSFERIU| Conta
    Conta -->|DEBITOU| Transacao
    Transacao -->|CREDITOU| Conta

    %% Estilização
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

---

## 2. Dicionário de Dados

### 🏷️ Nós (Labels) e Propriedades

| Rótulo (Label) | Propriedade | Tipo | Descrição |
| :--- | :--- | :--- | :--- |
| **Cliente** | `id` | String (Unique) | Código interno único do cliente (`CLI-001`) |
| | `cpf` | String (Unique) | Cadastro de Pessoa Física |
| | `nome` | String | Nome completo |
| | `email` | String | Endereço de e-mail |
| | `telefone` | String | Telefone de contato no formato E.164 |
| | `data_cadastro` | Date | Data em que realizou o onboarding |
| | `status` | String | Classificação de risco (`ATIVO`, `SUSPEITO`, `BLOQUEADO`) |
| **Conta** | `numero` | String (Unique) | Identificador da conta bancária (`CTA-1001`) |
| | `banco` | String | Instituição financeira emissora |
| | `tipo` | String | Modalidade (`CORRENTE`, `POUPANCA`, `PAGAMENTO`) |
| | `saldo` | Float | Saldo contábil disponível em R$ |
| | `status` | String | Estado operacional (`ATIVA`, `BLOQUEADA`) |
| **Dispositivo** | `id` | String (Unique) | Identificador de hardware/IMEI/DeviceID (`DEV-001`) |
| | `tipo` | String | Categoria (`SMARTPHONE`, `NOTEBOOK`, `DESKTOP`) |
| | `modelo` | String | Marca e modelo comercial do equipamento |
| | `sistema_operacional` | String | Versão do SO (ex: `iOS 16.5`, `Android 13`) |
| | `ip_recorrente` | String | Endereço IPv4 de acesso |
| **Endereco** | `id` | String (Unique) | Identificador geográfico unificado (`END-101`) |
| | `logradouro` | String | Rua, avenida, alameda |
| | `numero` | Integer | Número predial |
| | `bairro` | String | Bairro |
| | `cidade` | String | Município |
| | `estado` | String | Unidade Federativa (UF) |
| | `cep` | String | Código de Endereçamento Postal |
| **Transacao** | `id` | String (Unique) | Identificador da ordem de pagamento (`TX-1001`) |
| | `valor` | Float | Montante transferido em Reais (R$) |
| | `data_hora` | DateTime | Timestamp ISO-8601 da transação |
| | `tipo` | String | Meio (`PIX`, `TED`, `DOC`, `BOLETO`) |
| | `status` | String | Situação (`CONCLUIDA`, `REJEITADA`, `EM_ANALISE`) |

---

### 🔗 Relacionamentos (Edges)

| Relação | Origem | Destino | Propriedades | Justificativa de Negócio |
| :--- | :--- | :--- | :--- | :--- |
| **`TITULAR_DE`** | `(:Cliente)` | `(:Conta)` | `criado_em` | Vínculo de posse jurídica da conta bancária. |
| **`UTILIZOU`** | `(:Cliente)` | `(:Dispositivo)` | `data_primeiro_acesso`, `total_acessos` | Rastreabilidade de telemetria e login. |
| **`RESIDE_EM`** | `(:Cliente)` | `(:Endereco)` | `vinculado_em` | Comprovante de residência cadastral. |
| **`TRANSFERIU`** | `(:Conta)` | `(:Conta)` | `id`, `valor`, `data_hora`, `tipo`, `status` | **Relacionamento direto** entre contas: permite travessias ultrarrápidas de grafos para detecção de ciclos (*graph traversal*). |
| **`DEBITOU` / `CREDITOU`** | `(:Conta)` / `(:Transacao)` | `(:Transacao)` / `(:Conta)` | - | Permite auditoria completa e temporal como nó individual. |

---

## 3. Visualizando o Esquema no Neo4j

Para visualizar o esquema dinâmico gerado diretamente pela instância do Neo4j, execute a procedure nativa:

```cypher
CALL db.schema.visualization();
```

Também é possível exportar a modelagem para o [Arrows.app](https://arrows.app/) para desenhar esquemas colaborativos e apresentações corporativas.
