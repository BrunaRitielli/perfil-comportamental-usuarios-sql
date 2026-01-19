
# Projeto Final – Perfil Comportamental de Usuários (SQL)

## 🎯 Objetivo
Construir  tabela analítica de perfil comportamental por cliente, utilizando SQL, a partir de dados de transações, clientes, produtos e pontos.

O objetivo é consolidar métricas que permitam análises de engajamento, uso de produtos, frequência e comportamento temporal dos usuários.

## 📚 Contexto do Projeto
Este projeto foi desenvolvido como conclusão de estudo de um curso de SQL.

A proposta do problema foi apresentada pelo instrutor, e o código foi reproduzido passo a passo como parte do processo de aprendizado, com total compreensão da lógica, das métricas e das decisões técnicas envolvidas.

O foco deste repositório é documentar o raciocínio analítico, a organização do SQL e a aplicação prática dos conceitos aprendidos.

## 📊 Métricas Construídas

1. Quantidade de transações  
   - Vida  
   - D7, D14, D28, D56  

2. Dias desde a última transação  

3. Idade do cliente na base  

4. Produto mais utilizado  
   - Vida  
   - D7, D14, D28, D56  

5. Saldo atual de pontos  

6. Pontos acumulados positivos  
   - Vida  
   - D7, D14, D28, D56  

7. Pontos acumulados negativos  
   - Vida  
   - D7, D14, D28, D56  

8. Dia da semana mais ativo (D28)  

9. Período do dia mais ativo (D28)  

10. Engajamento  
    - Relação entre transações em D28 versus Vida  

## 🧠 Lógica e Estrutura do Código
O projeto foi estruturado utilizando CTEs (WITH) para organizar o fluxo de cálculo em etapas claras:

- Normalização e tratamento de datas  
- Cálculo de métricas temporais (recência e janelas móveis)  
- Agregações de transações e pontos  
- Enriquecimento das transações com dados de produto  
- Identificação do produto mais utilizado por período com ROW_NUMBER  
- Análise de comportamento por dia da semana e período do dia  
- Consolidação final em uma única tabela analítica por cliente  

Os comentários no código explicam cada etapa do processo, facilitando a leitura e o entendimento do fluxo analítico.

## 🛠️ Tecnologias Utilizadas
- SQL  
  - CTEs (WITH)  
  - Window Functions (ROW_NUMBER)  
  - Funções de data (julianday, strftime)  
  - Agregações condicionais  
- Banco de dados relacional (SQLite)

## 📂 Fonte dos Dados
Os dados utilizados neste projeto fazem parte do material de estudo do curso e não estão incluídos neste repositório.

Para execução do SQL, é necessário que existam no banco de dados as seguintes tabelas:

- transacoes  
- clientes  
- transacao_produto  
- produtos  

O foco deste projeto é a construção da lógica analítica em SQL, e não a disponibilização dos dados brutos.


## 🚀 Resultado Final
O resultado é uma tabela consolidada de perfil comportamental por cliente, pronta para apoiar análises de:

- CRM  
- Engajamento  
- Segmentação de usuários  
- Estratégias de marketing e retenção  

## 📌 Observação Final
Este projeto representa um marco de aprendizado em SQL analítico e serviu como base para o desenvolvimento de projetos futuros autorais, utilizando os mesmos conceitos de forma independente.
