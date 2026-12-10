function reconstruir_caminho(predecessores::Vector{Int}, origem::Int, destino::Int)
    if predecessores[destino] == -1 && origem != destino
        return Int[]  # Sem caminho disponível
    end

    caminho = Int[]
    atual = destino
    while atual != -1
        pushfirst!(caminho, atual) # Adiciona no início
        atual = predecessores[atual]
    end
    return caminho
end

function processar_vizinhos(grafo::GrafoCustomizado, problema::Problema, estrela::Bool)::Tuple{Bool, Int, Float64}
    # Extrai o valor mínimo do heap
    local u, _ = extrair_minimo!(problema.heap)
    local custo = problema.distancias[u]

    # Se já visitado, não faz nada
    if problema.visitados[u]
        return (false, u, custo)
    end

    # Marca o vertice u como visitado
    problema.visitados[u] = true

    # Checa se chegou no destino
    if u == problema.destino
        return (true, u, custo)
    end

    # Iterar sobre os vizinhos do vértice u
    vizinhos_u = grafo.arestas[u]
    for (v, peso) in vizinhos_u
        # Verifica se ja foi visitado
        if !problema.visitados[v]
             custo_provisorio = custo + peso
            if !esta_no_heap(problema.heap, v) || custo_provisorio < problema.distancias[v]
                # Atualiza distancia real (g)
                problema.distancias[v] = custo_provisorio
                problema.predecessores[v] = u

                # Calcula f
                if estrela
                    heuristica = sqrt((grafo.coordenadas[v][1] - grafo.coordenadas[problema.destino][1])^2 + (grafo.coordenadas[v][2] - grafo.coordenadas[problema.destino][2])^2)
                    f_valor = custo_provisorio + heuristica
                else
                    f_valor = custo_provisorio
                end

                # Atualiza no heap
                if esta_no_heap(problema.heap, v)
                    diminuir_valor!(problema.heap, v, f_valor)
                else
                    inserir_elemento!(problema.heap, v, f_valor)
                end
            end
        end
    end

    return (false, u, custo)
end

# Implementação básico do algoritmo de Dijkstra..
function dijkstra(grafo::GrafoCustomizado, partida::Int, destino::Int, estrela::Bool, display::Bool)::Tuple{Int, Int, Float64, Vector{Int}}

    problema = Problema(length(grafo.coordenadas), partida, destino)
    processados = 0

    while !esta_vazio(problema.heap)
        finalizar_programa, vertice, custo = processar_vizinhos(grafo, problema, estrela)
        processados += 1
        if finalizar_programa
            if display
                println("Destino encontrado após processar $processados vértices, com custo: $custo.")
            end
            caminho = reconstruir_caminho(problema.predecessores, partida, destino)
            return (0, processados, custo, caminho)
        end
    end

    if display
        s, t = partida, destino
        println("Não existe caminho de $s para $t")
    end

    return (-1, processados, -1.0, Int[])
end