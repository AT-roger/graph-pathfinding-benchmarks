using Clustering
using Distances
using Random

function clusterizar_kmeans(coordenadas::Vector{Tuple{Float64, Float64}}, k::Int, seed::Int)
    # Matriz 2 x N: cada coluna é um vértice
    X = reduce(hcat, [[coord[1], coord[2]] for coord in coordenadas])
    resultado = kmeans(X, k; rng=MersenneTwister(seed))
    
    centroides_reais = Int[]  # índices dos vértices reais mais próximos

    for i in 1:k
        centroide_geom = resultado.centers[:, i]  # coluna i do centroide
        # Calcula distâncias de todos os vértices ao centroide
        dists = [euclidean(centroide_geom, X[:, j]) for j in 1:size(X, 2)]
        idx_mais_prox = argmin(dists)  # índice do vértice mais próximo
        push!(centroides_reais, idx_mais_prox)
    end

    return centroides_reais
end

function clusterizar_distancia_maxima(coordenadas::Vector{Tuple{Float64, Float64}}, k::Int)
    """
    Algoritmo simples: seleciona k pontos maximizando a distância entre eles.
    """
    n = length(coordenadas)
    if k >= n
        return collect(1:n)
    end
    
    selecionados = [1]  # Começa com o primeiro ponto
    
    for _ in 2:k
        melhor_idx = -1
        maior_dist_minima = 0.0
        
        for i in 1:n
            if i in selecionados
                continue
            end
            
            # Calcula menor distância deste ponto aos já selecionados
            menor_dist = Inf
            for j in selecionados
                dist = euclidean([coordenadas[i][1], coordenadas[i][2]], 
                               [coordenadas[j][1], coordenadas[j][2]])
                menor_dist = min(menor_dist, dist)
            end
            
            # Escolhe o ponto com maior distância mínima
            if menor_dist > maior_dist_minima
                melhor_idx = i
                maior_dist_minima = menor_dist
            end
        end
        
        if melhor_idx != -1
            push!(selecionados, melhor_idx)
        end
    end
    
    return selecionados
end