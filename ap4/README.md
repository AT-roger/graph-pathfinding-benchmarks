# AP4 — Benchmark de A* e ALT

O trabalho compara A* com 12 variantes de ALT. As variantes mudam a seleção dos landmarks, a quantidade de landmarks e o subconjunto usado para calcular a heurística. Foram avaliadas 300 instâncias por método, com seis tamanhos entre 64 e 2.048 vértices, cinco densidades relativas e dez sementes por combinação. O relatório aponta `ALT-FK1M1` como a variante com mais vitórias por número de iterações no conjunto avaliado.

- [Script principal em Julia](Codigo9-main.jl)
- [Relatório em Markdown](LO471214-2.md), [PDF original](LO471214-2.pdf) e [figura de vitórias](figura-03-vitorias.png)
- [Métricas de A*](metricas_Astar.csv) e 12 arquivos `metricas_ALT*.csv`
- Scripts de análise [porcentagem de vitórias](Codigo10-CGPT.py), [vitórias por instância](Codigo11-CGPT.py) e [tempo médio](Codigo12-CGPT.py)

## Executar o benchmark

O relatório registra Julia 1.11.5. A partir da raiz do repositório, use um diretório de execução separado para preservar os CSVs originais.

```sh
mkdir execucao
cd execucao
julia --project=. -e 'using Pkg; Pkg.add(["Clustering", "Distances", "CSV", "DataFrames", "Plots", "ProgressMeter"])'
julia --project=. ../ap4/Codigo9-main.jl
cd ..
```

O script fornecido está configurado para a variante `ALT-TK2M1` e grava `metricas_ALTTK2M1.csv`. O relatório descreve a execução manual das demais variantes.

## Gerar os gráficos com os CSVs originais

Os scripts leem os CSVs e escrevem os PNGs no diretório corrente. Para evitar sobrescrever as figuras anexadas, copie os arquivos `metricas_*.csv` para uma pasta de trabalho antes de rodar os scripts a partir dela.

```sh
python -m pip install -r ap4/requirements.txt
```

Na pasta de trabalho, execute os scripts abaixo substituindo `../ap4/` pelo caminho até a pasta desta etapa, se necessário.

```sh
python ../ap4/Codigo10-CGPT.py
python ../ap4/Codigo11-CGPT.py
python ../ap4/Codigo12-CGPT.py
```
