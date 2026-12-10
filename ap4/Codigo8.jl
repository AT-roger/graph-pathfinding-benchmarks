mutable struct Landmarks
    landmarks::Dict{Tuple{Float64, Float64}, Vector{Float64}}
end

function Landmarks(grafo::GrafoCustomizado, usar_kmeans::Bool, k::Int, rng::Int)
    # Dicionário para armazenar: coordenada do landmark => vetor de distâncias
    landmark_map = Dict{Tuple{Float64, Float64}, Vector{Float64}}()

    # Clusteriza as coordenadas dos vértices
    clusters = usar_kmeans ? clusterizar_kmeans(grafo.coordenadas, k, rng) : clusterizar_distancia_maxima(grafo.coordenadas, k)
                          
    # Para cada índice de centroide, roda Dijkstra sem early stop
    for indice in clusters
        partida = grafo.coordenadas[indice]  # Coordenada do vértice
        distancias, _ = dijkstra_sem_earlystop(grafo, indice, false)
        landmark_map[partida] = distancias
    end

    return Landmarks(landmark_map)
end

function distancia_euclidiana(coord1::Tuple{Float64, Float64}, coord2::Tuple{Float64, Float64})::Float64
    return sqrt((coord1[1] - coord2[1])^2 + (coord1[2] - coord2[2])^2)
end

function encontrar_landmarks_proximos(coord::Tuple{Float64, Float64}, landmarks::Landmarks, k::Int)::Vector{Tuple{Float64, Float64}}
    distancias_landmarks = Tuple{Float64, Tuple{Float64, Float64}}[]
    
    for (coord_landmark, _) in landmarks.landmarks
        dist = distancia_euclidiana(coord, coord_landmark)
        push!(distancias_landmarks, (dist, coord_landmark))
    end
    
    sort!(distancias_landmarks, by = x -> x[1])
    return [landmark for (_, landmark) in distancias_landmarks[1:min(k, length(distancias_landmarks))]]
end

function calcular_heuristica_todos_landmarks(v::Int, destino::Int, landmarks::Landmarks)::Float64
    heuristicas = Float64[]
    for (_, distancias) in landmarks.landmarks
        d_L_v = distancias[v]
        d_L_t = distancias[destino]
        push!(heuristicas, abs(d_L_t - d_L_v))
    end
    return isempty(heuristicas) ? 0.0 : maximum(heuristicas)
end

function calcular_heuristica_proximos_u(u::Int, v::Int, destino::Int, grafo::GrafoCustomizado, landmarks::Landmarks)::Float64
    coord_u = grafo.coordenadas[u]
    landmarks_proximos = encontrar_landmarks_proximos(coord_u, landmarks, 3)
    
    heuristicas = Float64[]
    for coord_landmark in landmarks_proximos
        distancias = landmarks.landmarks[coord_landmark]
        d_L_v = distancias[v]
        d_L_t = distancias[destino]
        push!(heuristicas, abs(d_L_t - d_L_v))
    end
    return isempty(heuristicas) ? 0.0 : maximum(heuristicas)
end

function calcular_heuristica_proximos_u_destino(u::Int, v::Int, destino::Int, grafo::GrafoCustomizado, landmarks::Landmarks)::Float64
    coord_u = grafo.coordenadas[u]
    coord_destino = grafo.coordenadas[destino]
    
    # Encontra landmarks próximos de u e do destino
    landmarks_u = encontrar_landmarks_proximos(coord_u, landmarks, 3)
    landmarks_destino = encontrar_landmarks_proximos(coord_destino, landmarks, 3)
    
    # União dos landmarks (sem duplicatas)
    landmarks_unidos = unique(vcat(landmarks_u, landmarks_destino))
    
    heuristicas = Float64[]
    for coord_landmark in landmarks_unidos
        distancias = landmarks.landmarks[coord_landmark]
        d_L_v = distancias[v]
        d_L_t = distancias[destino]
        push!(heuristicas, abs(d_L_t - d_L_v))
    end
    return isempty(heuristicas) ? 0.0 : maximum(heuristicas)
end

function processar_vizinhos_landmark_metodo(grafo::GrafoCustomizado, problema::Problema, landmarks::Landmarks, metodo::Int)::Tuple{Bool, Int, Float64}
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
        # Verifica se já foi visitado
        if !problema.visitados[v]
            custo_provisorio = custo + peso
            if !esta_no_heap(problema.heap, v) || custo_provisorio < problema.distancias[v]
                # Atualiza distancia real (g)
                problema.distancias[v] = custo_provisorio
                problema.predecessores[v] = u

                # Calcula heurística baseada no método escolhido
                heuristica = if metodo == 1
                    calcular_heuristica_todos_landmarks(v, problema.destino, landmarks)
                elseif metodo == 2
                    calcular_heuristica_proximos_u(u, v, problema.destino, grafo, landmarks)
                elseif metodo == 3
                    calcular_heuristica_proximos_u_destino(u, v, problema.destino, grafo, landmarks)
                else
                    error("Método inválido. Use 1, 2 ou 3.")
                end

                f_valor = custo_provisorio + heuristica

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

function dijkstra_landmarks_metodo(grafo::GrafoCustomizado, partida::Int, destino::Int, landmarks::Landmarks, metodo::Int, display::Bool)::Tuple{Int, Int, Float64, Vector{Int}}
    
    if !(metodo in [1, 2, 3])
        error("Método deve ser 1, 2 ou 3")
    end
    
    metodo_nome = if metodo == 1
        "todos os landmarks"
    elseif metodo == 2
        "3 landmarks mais próximos de u"
    else
        "3 landmarks mais próximos de u e destino"
    end
    
    if display
        println("Executando A* com landmarks usando: $metodo_nome")
    end

    problema = Problema(length(grafo.coordenadas), partida, destino)
    processados = 0

    while !esta_vazio(problema.heap)
        finalizar_programa, vertice, custo = processar_vizinhos_landmark_metodo(grafo, problema, landmarks, metodo)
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

function dijkstra_landmarks_todos(grafo::GrafoCustomizado, partida::Int, destino::Int, landmarks::Landmarks, display::Bool)
    return dijkstra_landmarks_metodo(grafo, partida, destino, landmarks, 1, display)
end

function dijkstra_landmarks_proximos_u(grafo::GrafoCustomizado, partida::Int, destino::Int, landmarks::Landmarks, display::Bool)
    return dijkstra_landmarks_metodo(grafo, partida, destino, landmarks, 2, display)
end

function dijkstra_landmarks_proximos_u_destino(grafo::GrafoCustomizado, partida::Int, destino::Int, landmarks::Landmarks, display::Bool)
    return dijkstra_landmarks_metodo(grafo, partida, destino, landmarks, 3, display)
end