function calcular_densidade(grafo::GrafoCustomizado)

    n = length(grafo.coordenadas)  # Número de vértices

    # Conta o número total de arestas
    num_arestas = 0
    for adjacencias in values(grafo.arestas)
        num_arestas += length(adjacencias)
    end

    # Para grafo não-direcional, cada aresta foi contada duas vezes
    if !grafo.direcional
        num_arestas = num_arestas ÷ 2
    end

    # Calcula o número máximo possível de arestas
    if grafo.direcional
        max_arestas = n * (n - 1)  # Para grafo direcionado
    else
        max_arestas = n * (n - 1) ÷ 2  # Para grafo não-direcionado
    end

    # Evita divisão por zero
    if max_arestas == 0
        return 0.0
    end

    return num_arestas / max_arestas
end

function calcular_grau_medio(grafo::GrafoCustomizado)

    n = length(grafo.coordenadas)  # Número de vértices
    
    # Se não há vértices, retorna 0
    if n == 0
        return 0.0
    end
    
    # Soma todos os graus
    soma_graus = 0
    for adjacencias in values(grafo.arestas)
        soma_graus += length(adjacencias)
    end

    return soma_graus / n
end

function calcular_grau_clusterizacao_global(grafo::GrafoCustomizado)
    
    n = length(grafo.coordenadas)  # Número de vértices

    # Inicializa contadores
    num_tríades = 0
    num_triangulos = 0

    # Para cada vértice, conta triângulos e tríades
    for u in 1:n
        vizinhos_u = grafo.arestas[u]

        # Se possui menos de 2 vizinhos, não forma tríades
        if length(vizinhos_u) < 2
            continue
        end

        # Percorre todos os pares ordenados de vizinhos
        for i in 1:length(vizinhos_u)
            v = vizinhos_u[i][1]  # pega apenas o vértice

            for j in (i+1):length(vizinhos_u)
                w = vizinhos_u[j][1]

                # Verifica se v e w estão conectados
                vizinhos_v = grafo.arestas[v]
                # checa se w está nos vizinhos de v
                if any(x[1] == w for x in vizinhos_v)
                    num_triangulos += 1
                end

                num_tríades += 1
            end
        end
    end

    # Retorna a transitividade (evita divisão por zero)
    if num_tríades == 0
        return 0.0
    end

    return num_triangulos / num_tríades
end


function calcular_excentricidade_diametro_dijkstra_completo(grafo::GrafoCustomizado)

    n = length(grafo.coordenadas)  # Número de vértices
    
    if n == 0
        return 0.0, 0.0, (-1, -1)  # Excentricidade média 0, diâmetro 0, vertices mais distantes vazio
    end
    
    excentricidade_media = 0.0
    diametro = 0.0
    vertices_mais_distantes = (-1, -1)
    
    soma_excentricidades = 0.0
    
    # Para cada vértice, calcular sua excentricidade
    for i in 1:n
        # Armazena os items mais distantes
        vertice_mais_distante = -1
        max_distancia = 0.0
        
        # Encontra a maior distância entre i e todos os outros vértices
        distancias, _ = dijkstra_sem_earlystop(grafo, i, false)

        for j in 1:n
            if i != j  # Não calcular distância para si mesmo       
                custo = distancias[j]

                # Se a distância for uma distância válida
                if custo > max_distancia && custo != Inf
                    vertice_mais_distante = j
                    max_distancia = custo
                end
            end
        end
        
        # Adiciona a excentricidade deste vértice ao total
        if max_distancia > 0.0 || n == 1
            soma_excentricidades += max_distancia
            
            # Verifica se esta é a maior excentricidade (diâmetro)
            if max_distancia > diametro
                diametro = max_distancia
                vertices_mais_distantes = (i, vertice_mais_distante)
            end
        end
    end
    
    # Calcula a excentricidade média
    excentricidade_media = soma_excentricidades / n
    
    return excentricidade_media, diametro, vertices_mais_distantes
end