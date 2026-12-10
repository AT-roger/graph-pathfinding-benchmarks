import glob
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

# Carregar arquivos
folder = "."
files = glob.glob(f"{folder}/metricas_*.csv")

metodos = []
listas_iteracoes = []
num_vertices_list = []

for f in files:
    df = pd.read_csv(f, usecols=["iteracoes_metodo1", "num_vertices"])
    
    listas_iteracoes.append(df["iteracoes_metodo1"].values)
    num_vertices_list.append(df["num_vertices"].values)
    
    metodo = f.split("metricas_")[1].split(".csv")[0]
    metodos.append(metodo)

num_vertices_all = np.concatenate(num_vertices_list)
matriz = np.column_stack(listas_iteracoes)
vencedores = np.argmin(matriz, axis=1)

colors = plt.cm.rainbow(np.linspace(0, 1, len(metodos)))

plt.figure(figsize=(16,9))

usados_na_legenda = [False] * len(metodos)

for i in range(len(vencedores)):
    winner_index = vencedores[i]
    label = metodos[winner_index] if not usados_na_legenda[winner_index] else ""
    usados_na_legenda[winner_index] = True
    
    plt.scatter(matriz[i, winner_index], num_vertices_all[i],
                color=colors[winner_index],
                label=label,
                s=64,
                edgecolors='white',
                linewidth=0.5,
                alpha=0.7)

plt.xlabel("Iterações do Método Vencedor", fontsize=16, labelpad=15)  # labelpad afasta do eixo
plt.ylabel("Número de Vértices", fontsize=16, labelpad=15)

plt.title("Método Vencedor por Instância", fontsize=18, pad=20)  # pad afasta do título do gráfico

plt.grid(True, which="both", linestyle="--", linewidth=0.5, alpha=0.7)

plt.legend(loc="lower right", fontsize=14, frameon=True, shadow=True)

plt.tick_params(axis='both', which='major', labelsize=12, direction='inout', length=6, width=1)
plt.tick_params(axis='both', which='minor', labelsize=10, direction='in', length=4)

plt.tight_layout(pad=2)  # mais espaço para os labels
plt.savefig("proporcao_vitorias_fullhd.png", dpi=300)
plt.show()

