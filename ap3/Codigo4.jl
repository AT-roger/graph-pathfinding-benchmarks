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

function processar_solucao_bidirecional(grafo::GrafoCustomizado, problema1::Problema, problema2::Problema, vertice::Int)::Tuple{Vector{Int}, Int, Float64}
    local conexao = [vertice, vertice]
    local menor_custo = problema1.distancias[vertice] + problema2.distancias[vertice]
    local processados = 0
    for i in 1:length(grafo.coordenadas)
        if problema1.visitados[i]
            # Itera sobre os vertices visitados da busca adiante
            vizinhos_i = grafo.arestas[i]
            for (v, peso) in vizinhos_i
                # Verifica se ja foi visitado...
                if problema2.visitados[v]
                    custo = problema1.distancias[i] + problema2.distancias[v] + peso
                    if custo < menor_custo
                        menor_custo = custo
                        conexao = [i, v]
                    end
                end
            end
            processados += 1
        end
    end
    return (conexao, processados, menor_custo)
end


# Implementação básica do algoritmo de Dijkstra Bidirecional + mudanças..
function dijkstra_bidirecional(grafo::GrafoCustomizado, partida::Int, destino::Int, display::Bool)::Tuple{Int, Int, Float64, Vector{Int}}

    problema1 = Problema(length(grafo.coordenadas), partida, destino)
    problema2 = Problema(length(grafo.coordenadas), destino, partida)
    processados = -1
    vertice = -1

    while !esta_vazio(problema1.heap) && !esta_vazio(problema2.heap)

        processados += 1

        # Busca adiante
        finalizar_programa_criterio1, vertice1, custo1 = processar_vizinhos(grafo, problema1, false)

        if finalizar_programa_criterio1
            if display
                println("Destino encontrado após processar $processados vértices, com custo: $custo1.")
            end
            caminho = reconstruir_caminho(problema1.predecessores, partida, destino)
            return (0, processados, custo1, caminho)
        end

        # Verifica se encontrou alguma interseção
        if problema2.visitados[vertice1]
            vertice = vertice1
            break
        end

        # Busca reversa
        finalizar_programa_criterio2, vertice2, custo2 = processar_vizinhos(grafo, problema2, false)

        if finalizar_programa_criterio2
            if display
                println("Destino encontrado após processar $processados vértices, com custo: $custo2.")
            end
            caminho = reconstruir_caminho(problema2.predecessores, destino, partida)
            return (0, processados, custo2, caminho)
        end

        # Verifica se encontrou alguma interseção
        if problema1.visitados[vertice2]
            vertice = vertice2
            break
        end
    end

    if vertice != -1
        # "Verificador" de otimalidade...
        conexao, processados_, menor_custo = processar_solucao_bidirecional(grafo, problema1, problema2, vertice)
        processados += processados_
        if display
            println("Destino encontrado após processar $processados vértices, com custo: $menor_custo.")
        end
        caminho_adiante = reconstruir_caminho(problema1.predecessores, partida, conexao[1])
        caminho_reverso = reconstruir_caminho(problema2.predecessores, destino, conexao[2])
        # O óbivo: junta os dois caminhos...
        caminho = union(caminho_adiante, reverse(caminho_reverso))
        return (0, processados, menor_custo, caminho)
    end

    if display
        s, t = partida, destino
        println("Não existe caminho de $s para $t")
    end
    return (-1, processados, -1.0, Int[])
end