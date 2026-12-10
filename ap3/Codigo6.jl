# Processamento do Dijkstra sem earlystop
include("Codigo2.jl")


function processar_vizinhos_mod(grafo::GrafoCustomizado, problema::Problema)::Tuple{Bool, Int}
    # Extrai o valor mínimo do heap
    local u, _ = extrair_minimo!(problema.heap)
    local custo = problema.distancias[u]

    # Se já visitado, não faz nada
    if problema.visitados[u]
        return (false, u) # Já era mínimo, não alterar iteração
    end

    # Marca o vertice u como visitado
    problema.visitados[u] = true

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

                f_valor = custo_provisorio
            
                # Atualiza no heap
                if esta_no_heap(problema.heap, v)
                    diminuir_valor!(problema.heap, v, f_valor)
                else
                    inserir_elemento!(problema.heap, v, f_valor)
                end
            end
        end
    end

    return (true, u) # É um mínimo verdadeiro
end

# Implementação básico do algoritmo de Dijkstra, porém retorna o caminho minimo de i, para todos os outros vertices
function dijkstra_sem_earlystop(grafo::GrafoCustomizado, partida::Int, display::Bool)::Tuple{Vector{Float64}, Vector{Int}}

    num_vertices = length(grafo.coordenadas)
    problema = Problema(num_vertices, partida, partida)
    
    processados = 0
    iter_min = fill(num_vertices, num_vertices)
    iter_min[partida] = processados
    

    while !esta_vazio(problema.heap)
        marcar, vertice = processar_vizinhos_mod(grafo, problema)
        processados += 1
        if marcar
            iter_min[vertice] = processados
        end
    end

    if display
        println("Todos os vertices foram processados")
    end

    return (problema.distancias, iter_min)
end