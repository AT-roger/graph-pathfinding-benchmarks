# Relatório de atividades - CC0328

## Leitura do Arquivo de Grafo

Um dos principais desafios que precederam a implementação dos algoritmos foi a leitura do arquivo de grafo. Pois, não haviam garantias de que as arestas sempre estivessem organizadas em uma ordem específica, e nem mesmo era possível prever quantas conexões cada vértice teria. Diante dessa imprevisibilidade, busquei uma estrutura de dados que:

1. **Economizasse memória**, já que uma das minhas suposições era que grafos de ruas geralmente são esparsos — ou seja, a maioria dos nós se conecta com poucos vizinhos.

2. **Agrupasse rapidamente** todas as conexões de um nó mantendo um fácil, mesmo que as arestas viessem completamente embaralhadas, pois, em todos os algoritmos implementados, para cada nó $u$, é necessário acessar todos os seus vizinhos.

## Estrutura de Dados Escolhida

### **Compressed Row Storage (CRS)**

Acabei optando pela CRS pois, ao contrário de uma matriz de adjacência tradicional, ela armazena apenas os valores válidos:

### Benefícios:

* **Acesso eficiente por linha**: No Dijkstra (e em outros algoritmos de caminhos mínimos), é fundamental listar rápido todos os vizinhos de um vértice $u$. A CRS mantém as conexões de cada nó armazenadas de forma contígua, permitindo varrer apenas o trecho relevante do vetor.

* **Independência da ordem de leitura**: As arestas podem vir em qualquer sequência no arquivo de entrada, mas a CRS agrupa todas as conexões de um mesmo vértice em um bloco contínuo na memória. Assim, não é preciso pré-ordenar nada — basta ler e inserir.

### Representação Interna

```julia
int[] rowsptr;  # Tamanho V+1: marca o início/fim de cada linha em indices[]/weights[]
int[] indices;  # Tamanho E: armazena, para cada aresta, o índice do vértice destino
int[] weights;  # Tamanho E: armazena, para cada aresta, o peso A[i][j]
```

### Complexidade

**Uso de Memória**: Graças à CRS, a memória total consumida é `O(V + 2E)`, visto que armazenamos apenas as arestas existentes e um vetor de ponteiros de início/fim para cada vértice.

---

### Exemplo visual

Segue abaixo um grafo de exemplo com cinco nós:

```plaintext
  0 ———→ 1 ———→ 4
  |        ↘
  |          2
  ↓          
  2 ———→ 3 ———→ 4
```
  
Representação da CRS em formato de tabela:

| Ponteiro | Aresta | Peso |
| :------: | :----: | :--: |
|     0    |  0 → 1 |   1  |
|          |  0 → 2 |   4  |
|     2    |  1 → 2 |   2  |
|          |  1 → 4 |   7  |
|     4    |  2 → 3 |   3  |
|     5    |  3 → 4 |   1  |

Representação da CRS em código:

* **rowsptr** =  { 0, 2, 4, 5, 6, 6 }
* **indices**  = { 1, 2, 2, 4, 3, 4 }
* **weights**  = { 1, 4, 2, 7, 3, 1 }


# Análise de Complexidade dos Algoritmos de Dijkstra

Análise comparativa entre as implementações de Dijkstra presentes no código, focando em suas complexidades de tempo e custos de inicialização.

## Tabela Comparativa

| Algoritmo | Complexidade de Tempo | Estruturas de Dados (Inicialização) | Observações |
|-----------|----------------------|-----------------------------------|------------|
| Dijkstra Normal (`norm_dijkstra`) | O(V²) | - Vetor de distâncias: O(V)<br>- Vetor de predecessores: O(V)<br>- Vetor de visitados: O(V) | Implementação clássica sem otimizações de estrutura de dados. A cada iteração, verifica todos os vértices não visitados para encontrar o de menor distância. |
| Dijkstra com MinHeap (`dijkstra_com_minheap`) | O(E log V) | - Estrutura MinHeap:<br>  - Vetor heap: O(V)<br>  - Vetor de posições (prts): O(V)<br>  - Vetor de distâncias: O(V)<br>- Vetor de predecessores: O(V)<br>- Vetor de visitados: O(V) | Implementação com um heap mínimo personalizado, que permite atualizações eficientes de prioridade com O(log V). Mantém mapeamento de vértices para posições no heap. |
| Dial Dijkstra (`dial_dijkstra`) | O(E + V·W) | - Vetor de distâncias: O(V)<br>- Vetor de predecessores: O(V)<br>- Vetor de visitados: O(V)<br>- Buckets cíclicos: O(W) | W é o maior peso de aresta. Usa buckets para evitar a fila de prioridade. Funciona bem quando os pesos das arestas são pequenos e limitados. |

## Detalhes de Complexidade

### Dijkstra Normal
- **Tempo**: O(V²), onde V é o número de vértices
- **Espaço**: O(3V)
- **Operação mais custosa**: Encontrar o vértice com distância mínima entre os não visitados, que requer O(V) tempo a cada iteração.

### Dijkstra com MinHeap
- **Tempo**: O(E log V)
- **Espaço**: O(5V)
- **Operação mais custosa**: Operações de `bubble_up!` e `bubble_down!` para manter a propriedade do heap após atualizações de distância, ambas O(log V).

### Dial Dijkstra
- **Tempo**: O(E + V·W), onde W é o maior peso de aresta
- **Espaço**: O(3V + (W + t)), onde t é o tamanho do maior bucket
- **Operação mais custosa**: Procurar o próximo bucket não vazio, que pode levar até O(W) operações.

## Comparação de Eficiência

Seguindo meu experimentos, a implementação `dijkstra_com_minheap` é geralmente a mais eficiente na minha percepção para uso geral, pois:

1. Mantém um mapeamento explícito de vértices para posições no heap
2. Implementa operações de atualização de prioridade eficientes
3. Evita inserções duplicadas no heap
4. Possui um comportamento semelhante ao Dial

Já o Dial Dijkstra pareceu ser a melhor escolha quando os pesos das arestas são inteiros pequenos e o valor máximo de W é razoavelmente pequeno em relação ao número de vértices, já que quando eu aumentei o W ele passou a perder para o `dijkstra_com_minheap`. (Esses outros testes não estão listados aqui)

## TABELA DE RESULTADOS (Tempo em segundos)

| Vértices | Dijkstra Normal | Dijkstra MinHeap | Dial Dijkstra |
|----------|----------------|-----------------|--------------|
| 100      | 0.000177       | 0.000048        | 0.000059     |
| 1000     | 0.000511       | 0.000050        | 0.000036     |
| 2000     | 0.000515       | 0.000032        | 0.000027     |
| 5000     | 0.010389       | 0.000243        | 0.000133     |
| 10000    | 1.195054       | 0.005073        | 0.001630     |
| 20000    | 0.724539       | 0.008110        | 0.003713     |
| 50000    | 4.394128       | 0.022966        | 0.008610     |
| 100000   | 11.070032      | 0.028206        | 0.013255     |
| 1000000  | 404.934777     | 0.235279        | 0.122096     |

## Gráfico comparativo

![Texto alternativo](comparacao_algoritmos.png)

## Considerações finais

Como é possível ver, embora os algoritmos possuam a mesma base de operações, o dijkstra normal é muito punido devido a busca em tempo linear para encontrar o mínimo, mesmo que ele seja mais barato em alocação de memória que os outros algoritmos.

## Ambiente de execução

- Google colab
- Modo: CPU
- 12.7 Gb de memória RAM
- 107 Gb de memória de Disco