import glob
import re
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

folder = "."
files = glob.glob(f"{folder}/metricas_*.csv")

metodos = []
listas_iteracoes = []

for f in files:
    df = pd.read_csv(f, usecols=["iteracoes_metodo1"])
    iteracoes = df["iteracoes_metodo1"].tolist()
    listas_iteracoes.append(iteracoes)
    
    metodo = re.search(r"metricas_(.*)\.csv", f).group(1)
    metodos.append(metodo)

matriz = np.column_stack(listas_iteracoes)

# Índice do método vencedor (menor valor em cada linha)
vencedores = np.argmin(matriz, axis=1)

contagem_vitorias = [np.sum(vencedores == i) for i in range(len(metodos))]
total = len(vencedores)
proporcoes_vitorias = np.array(contagem_vitorias) / total


fig, ax = plt.subplots(figsize=(16, 9), dpi=100)  # 1920x1080 px

# Cores variadas para facilitar visualização
colors = plt.cm.viridis(np.linspace(0, 1, len(metodos)))

bars = ax.bar(metodos, proporcoes_vitorias, color=colors)

ax.set_xlabel("Métodos", fontsize=16, labelpad=12)
ax.set_ylabel("Proporção de Vitórias", fontsize=16, labelpad=12)
ax.set_title("Proporção de Vitórias por Método", fontsize=20, pad=15)

ax.grid(True, linestyle='--', alpha=0.5, axis='y')

ax.set_ylim(0, 1)

plt.xticks(rotation=45, fontsize=12)
plt.yticks(fontsize=12)

plt.tight_layout(pad=3)
plt.savefig("porcentagem_vitorias_fullhd.png")
plt.show()
