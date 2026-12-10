import glob
import re
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

folder = "."
files = glob.glob(f"{folder}/metricas_*.csv")

metodos = []
tempos_medios = []

for f in files:
    df = pd.read_csv(f, usecols=["tempo_medio_metodo1"])
    # Calcular a média do tempo para o arquivo atual
    tempo_medio = df["tempo_medio_metodo1"].mean()
    tempos_medios.append(tempo_medio)
    
    metodo = re.search(r"metricas_(.*)\.csv", f).group(1)
    metodos.append(metodo)

plt.style.use('default')

fig, ax = plt.subplots(figsize=(16, 9), dpi=100)

colors = plt.cm.tab10(np.linspace(0, 1, len(metodos)))

bars = ax.bar(metodos, tempos_medios, color=colors)

ax.set_xlabel("Métodos", fontsize=16, labelpad=12)
ax.set_ylabel("Tempo Médio (s)", fontsize=16, labelpad=12)
ax.set_title("Tempo Médio por Método", fontsize=20, pad=15)

ax.grid(True, linestyle='--', alpha=0.7, axis='y')

plt.xticks(rotation=45, fontsize=12)
plt.yticks(fontsize=12)

plt.tight_layout(pad=3)
plt.savefig("tempo_medio_por_metodo.png")
plt.show()
