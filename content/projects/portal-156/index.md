---
title: "Portal 156"
description: "Análise dos chamados do SP156 e proposta de previsão de solicitações para apoiar o planejamento das equipes de abordagem social de São Paulo."
date: 2026-09-16
status: "active"
tags:
  - data-science
  - machine-learning
  - statistics
repository: ""
website: ""
featured: true
---

Um dos motivos para escrever sobre esse projeto é que ele foi a primeira parte do meu trabalho de graduação. E eu tirei uma nota consideravelmente boa (9), o que é uma conquista, considerando o nível de exigência da banca que me avaliou. 

A ideia surgiu porque eu e os meus colegas sempre tivemos interesse no tema "resolução de problemas urbanos com tecnologia", e utilizaríamos Ciência de Dados, por ser a nossa graduação. 

Então tentamos sair dos temas óbvios (apesar de suas relevâncias), como trânsito, filas de hospitais e segurança pública. Direcionamos a nossa atenção para temas de assistência social, pois é uma área com muito a explorar e muita pouca aplicação de soluções de dados no nosso país.

Durante os dias de definição do tema, encontramos trabalhos de graduação de algumas faculdades de Nova York que buscavam investigar problemas de inconsistências de dados sobre pessoas em situação de rua, comparando dados de portais de atendimento com os levantamentos oficiais da prefeitura. 

Foi um dos temas que mais nos chamou a atenção, mas a gente não queria fazer exatamente isso. Pensamos que, com os dados do SP156, o portal de atendimento da prefeitura de São Paulo, a gente podia apoiar as equipes de assistência social aqui em São Paulo que atuam no atendimento das pessoas em situação de rua do município.

Mas como a gente faria exatamente isso?


## O projeto

É importante começar explicando o que é o Serviço Especializado de Abordagem Social (SEAS) e o SP156:

- **SEAS**: O serviço de assistência social que atende pessoas em situação de rua, identificando as necessidades delas e oferecendo orientação e encaminhamento à rede socioassistencial.

- **SP156:** O portal de atendimento da prefeitura de São Paulo. Os chamados oferecem a possibilidade de entender onde e quando parte das demandas de abordagem social é comunicada à Prefeitura.

De acordo com a Norma Técnica nº 11/SMADS/2024 e com os dados do próprio SP156, as equipes do SEAS atendem a solicitações encaminhadas pelo SP156.

Então, percebemos que, com o acesso aos dados históricos dessas solicitações, podemos investigar a existência de padrões nelas. E que a possibilidade de antecipar essa demanda poderia oferecer informações úteis ao planejamento dessas equipes.

A partir disso, surgiram as perguntas (bem delimitadas) que orientaram todo o projeto:

**É possível prever quantas solicitações de assistência social serão registradas em cada distrito de São Paulo na próxima semana? E como esses dados poderiam ajudar no planejamento das equipes do SEAS?**


## O que os dados do SP156 nos revelaram?

Primeiro, importamos os dados do portal e filtramos as solicitações que envolvem pessoas em situação de rua.

| Característica                                                                 | Resultado           |
| ------------------------------------------------------------------------------ | ------------------- |
| Total de registros                                                             | 322.910             |
| Solicitações de assistência social (condições climáticas e serviços genéricos) | 321.574             |
| Denúncias de violações de direitos, violência ou discriminação                 | 1.336               |
| Período analisado                                                              | Jan/2025 – Jun/2026 |
| Distritos identificados                                                        | 96                  |

E analisando a distribuição mensal das solicitações de assistência social, identificamos:

![Volume mensal de solicitações de assistência social no SP156](img/chamados-por-mes.png)

- Volume **máximo** de chamados observado: **20.118**
- Volume **mínimo** de chamados observado: **16.162**
- **Amplitude:** **3.956** solicitações entre o maior e o menor mês, cerca de **19,7% abaixo do máximo.**

Essa diferença mostra que o volume varia ao longo do tempo. Mas temos apenas um ano completo na base, então ainda não podemos afirmar que essa variação se repete.

E é importante ressaltar que **a quantidade de chamados não representa a quantidade de pessoas em situação de rua.**

Além dessa variação mensal, encontramos diferenças importantes entre os distritos:

![Distritos com maior volume de registros no SP156](img/chamados-por-distrito.png)

**29,7% dos registros** da nossa base estavam concentrados **em apenas três** dos 96 distritos.

Os distritos representam realidades muito diferentes em termos de demanda registrada. Isso pode afetar o treinamento dos modelos, que podem apresentar um bom resultado **geral**, mas ter dificuldades em distritos com menos chamados.

Por esse motivo, **vamos avaliar os erros do modelo também por território**.

Também analisamos a distribuição diária dos registros, considerando todos os distritos:

![Distribuição dos registros por combinação de distrito e dia](img/registros-por-distrito-e-dia.png)

| Indicador                       | Quantidade |
| ------------------------------- | ---------- |
| Distritos                       | 96         |
| Dias analisados                 | 546        |
| Combinações distrito × dia      | 52.416     |
| Combinações sem registros (Un.) | 11.884     |
| Combinações sem registros (%)   | 22,7%      |

Quase um quarto das combinações entre distritos e dias não apresenta nenhum registro com distrito identificado.

Isso nos levou a escolher inicialmente uma granularidade semanal por distrito, em vez de diária.

E, por último, cruzamos os dados com o **Índice Paulista de Vulnerabilidade Social (IPVS)**, para entender a relação entre as características socioeconômicas dos territórios e o volume de solicitações.

![Vulnerabilidade residencial e volume de registros no SP156 por distrito](img/vulnerabilidade-e-chamados.png)

| Distrito      | Registros SP156 | Moradores nos grupos de alta vulnerabilidade do IPVS |
| ------------- | --------------- | ---------------------------------------------------- |
| Santana       | 44.772          | 0,9%                                                 |
| Sé            | 29.019          | 6,9%                                                 |
| República     | 22.105          | 3,6%                                                 |
| Grajaú        | 1.980           | 60,9%                                                |
| Brasilândia   | 1.053           | 52,0%                                                |
| Jardim Ângela | 872             | 70,1%                                                |

Pra mim, esse é um dos dados mais interessantes do ponto de vista social: **os distritos com maior vulnerabilidade residencial não são necessariamente aqueles com a maior quantidade de registros.**

Por isso, decidimos utilizar o IPVS como variável complementar para o treinamento dos modelos, e também pra avaliá-los em contextos socioeconômicos diferentes.


## Como vamos prever as solicitações?

Decidimos usar três abordagens com níveis diferentes de complexidade, e comparar elas no fim do treinamento.

#### Referências simples (baselines)

Antes de utilizar algoritmos complexos e sofisticados, precisamos entender se eles conseguem superar previsões simples, baseadas no histórico.

![Previsões de referência com o valor da última semana e a média das últimas quatro semanas](img/previsoes-de-referencia.png)

No exemplo acima, temos o histórico das últimas 4 semanas de um distrito, e queremos entender quantos chamados virão na próxima.

Para isso, a primeira alternativa é definir como referência o valor da última semana, que foi 26.  

A segunda considera a média das últimas 4 semanas, chegando a 20 chamados.

$$
(18 + 22 + 14 + 26) \div 4 = 20
$$

Essas duas referências serão nosso ponto de partida para avaliar o desempenho dos modelos mais complexos.

### Modelagem estatística

Como estamos querendo prever a quantidade de chamados, precisamos de modelos estatísticos próprios para contagem.

A primeira opção será a **regressão de Poisson**, que estima a quantidade média de chamados. Para as mesmas condições, o modelo assume que a média e a variância são iguais.

![Ilustração da regressão de Poisson para prever contagens](img/regressao-de-poisson.png)

Caso a essa variabilidade seja maior que a média (o que é chamado de sobredispersão), vamos optar pela Regressão Binomial Negativa, que possui um parâmetro adicional para lidar com essa diferença.

![Ilustração da regressão binomial negativa para contagens com sobredispersão](img/regressao-binomial-negativa.png)

### Machine Learning

Vamos testar um modelo de Machine Learning chamado XGBoost. 

Ele funciona construindo árvores de decisão sequencialmente, com cada nova árvore acrescentando uma contribuição para a previsão, tentando corrigir os erros das previsões anteriores.

![Ilustração do XGBoost com árvores de decisão construídas em sequência](img/xgboost.png)

Isso permite que o modelo aprenda relações mais complexas entre as variáveis que utilizarmos. Por exemplo, uma mudança de temperatura pode estar associada a comportamentos diferentes dependendo do histórico de chamados de cada distrito.

### Avaliação

Todas as estratégias serão avaliadas em condições iguais: mesmas semanas, distritos e métricas. E para entendermos o desempenho do modelo, vamos utilizar duas métricas:

O **Erro Absoluto Médio (MAE),** que é a **média das diferenças absolutas entre os valores previstos e os observados**, sendo a sua fórmula:

$$
\operatorname{MAE}=\frac{1}{n}\sum_{i=1}^{n}|y_i-\hat{y}_i|
$$

Na fórmula, $n$ é o número total de observações, $y_i$ é o valor observado e $\hat{y}_i$ é o valor previsto. As barras verticais indicam o valor absoluto, garantindo que os erros positivos e negativos não se cancelem.

Um exemplo ilustrativo:

| Distrito  | Observado | Previsto | Erro absoluto |
| --------- | --------- | -------- | ------------- |
| Santana   | 25        | 18       | 7             |
| Sé        | 30        | 33       | 3             |
| República | 15        | 17       | 2             |

Nesse caso:

$$
MAE = \frac{7+3+2}{3} = \frac{12}{3} = 4
$$

Isso significa que o modelo errou, em média, 4 solicitações por distrito naquela semana.

Também vamos calcular o **erro médio com sinal,** que vai permitir identificar a tendência de superestimar ou subestimar a demanda:

$$
ME = \frac{-7+3+2}{3} = \frac{-2}{3} \approx -0{,}67
$$

Então, os resultados desse exemplo são:

| Métrica | Resultado | O que nos informa?         |
| ------- | --------- | -------------------------- |
| MAE     | 4,00      | Magnitude média dos erros. |
| ME      | −0,67     | Direção média dos erros.   |

No contexto do nosso projeto, identificar uma tendência de subestimação é relevante, pois queremos evitar que as equipes do SEAS planejem sua atuação considerando uma demanda inferior à que será registrada.

## Conclusão

Uma das coisas que achei mais interessantes durante o desenvolvimento desse projeto foi ver a transformação da nossa ideia em um relato técnico, que agora está bem mais robusto e "fundamentado". 

É divertido estressar o planejamento de um projeto durante seis meses sem a necessidade de executar ainda, sinto que perdemos um pouco dessa liberdade com nossas culturas ágeis. E fico ansioso pra saber quais dificuldades vamos enfrentar na aplicação disso tudo.

Ainda não sabemos qual dos modelos vai apresentar o melhor desempenho, mas conseguimos estruturar uma metodologia para investigar isso. E, particularmente, acho muito interessante a possibilidade de utilizar dados que já são disponibilizados publicamente para construir soluções que possam contribuir com o planejamento de serviços públicos. Sinto que precisamos mais disso no nosso país.

## Referências

- Prefeitura de São Paulo. [Dados Abertos do SP156](https://dados.prefeitura.sp.gov.br/dataset/dados-do-sp156).
- SMADS (2024). [Norma Técnica nº 11/SMADS/2024](https://prefeitura.sp.gov.br/documents/d/assistencia_social/sei_117105275_nota_tecnica-pdf)
- Fundação SEADE. [Índice Paulista de Vulnerabilidade Social (IPVS)](http://ipvs.seade.gov.br/).
- INMET. [Dados meteorológicos históricos](https://portal.inmet.gov.br/dadoshistoricos).
- Hyndman, R. J.; Athanasopoulos, G. (2021). [Forecasting: Principles and Practice](https://otexts.com/fpp3/).
- NIST. [Poisson Distribution](https://www.itl.nist.gov/div898/handbook/eda/section3/eda366j.htm).
- Statsmodels. [Negative Binomial Regression](https://www.statsmodels.org/stable/generated/statsmodels.discrete.discrete_model.NegativeBinomial.html).
- Chen, T.; Guestrin, C. (2016). [XGBoost: A Scalable Tree Boosting System](https://arxiv.org/abs/1603.02754).
