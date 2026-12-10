function grid_layout_proprio(u::Float64, v::Float64, raio::Int)
    vizinhos = Set{Tuple{Float64, Float64}}()
    for i in u - raio : u + raio
        for j in v - raio : v + raio
            if (i != u) || (j != v)
                push!(vizinhos, (Float64(i), Float64(j)))
            end
        end
    end
    return vizinhos
end

function gerar_vertices(num_vertices::Int, rng::AbstractRNG)
    """
      Gera `num_vertices` vértices (x,y) únicos.
      Começa de um centro aleatório e expande para vizinhos de raio 1 até atingir o tamanho desejado.
      Retorna: Vertices (com .vertices = vetor de tuplas e .hash = Dict tupla→índice)
    """
    # Cria a coordenada central
    centro = (Float64(rand(rng, 1:num_vertices)), Float64(rand(rng, 1:num_vertices)))

    # Lista de vértices: Vetor para marcar visitas e dicionário para consultas rápidas
    vertices = Vertices(centro)

    # Controlador
    i = 1
    j = 2  # Próximo índice disponível

    while length(vertices.vertices) < num_vertices
        # Escolhe aleatoriamente um vértice u no intervalo [i, tamanho do vetor]
        u = rand(rng, i:length(vertices.vertices))
        vertice = vertices.vertices[u]

        # Coleta vizinhos com raio 1
        vizinhos = grid_layout_proprio(vertice[1], vertice[2], 1)

        # Adiciona somente os vértices novos
        for vizinho in vizinhos
            if !haskey(vertices.hash, vizinho) && length(vertices.vertices) < num_vertices
                push!(vertices.vertices, vizinho)
                vertices.hash[vizinho] = j
                j += 1
            end
        end

        # Marca um vértice como processado movendo-o para posição i e atualiza a tabela de hash
        if i != u
            vertices.vertices[i], vertices.vertices[u] = vertices.vertices[u], vertices.vertices[i]
            # Atualiza hash com os índices corretos após o swap
            vertices.hash[vertices.vertices[i]] = i
            vertices.hash[vertices.vertices[u]] = u
        end
        i += 1
    end

    return vertices
end

function gerar_arestas_vizinhos_imediatos(num_vertices::Int, rng::AbstractRNG)

    # Gera os vértices quadriculados
    vertices = gerar_vertices(num_vertices, rng)

    for i in 1:length(vertices.vertices)

    end
end

function gerar_uma_arvore(num_vertices::Int, rng::AbstractRNG)
    """
      Gera uma árvore a partir de `num_vertices` vértices.

      A árvore usa apenas as arestas de vizinhança do grid e conecta todos os vértices
      sem formar ciclos (árvore gerada via DFS).

      Retorna: (Vertices, Arestas, Densidade)
    """

    # Gera os vértices quadriculados
    vertices = gerar_vertices(num_vertices, rng)

    # Preparação para DFS
    visitado = falses(num_vertices)
    arestas_arvore = Arestas()

    # Escolhe um vértice inicial aleatório
    pilha = [rand(rng, 1:num_vertices)]
    visitado[pilha[end]] = true

    while !isempty(pilha)
        u = pop!(pilha)
        vertice = vertices.vertices[u]

        # Coleta vizinhos com raio 1
        vizinhos = grid_layout_proprio(vertice[1], vertice[2], 1)

        for vizinho in vizinhos
            if haskey(vertices.hash, vizinho)
                v = vertices.hash[vizinho]
                if !visitado[v]
                    # Adiciona a aresta à árvore
                    aresta = u < v ? (u, v) : (v, u)
                    push!(arestas_arvore.arestas, aresta)
                    push!(arestas_arvore.hash, aresta)
                    visitado[v] = true
                    push!(pilha, v)
                end
            end
        end
    end

    return vertices, arestas_arvore
end

function criar_grafo_nao_dirigido(num_vertices::Int, num_arestas::Int, probabilidade::Float64, rng::AbstractRNG)
    """
      Gera um grafo com `num_vertices` vértices e `num_vertices` arestas.

      Começa com um grafo em forma de árvore e adiciona arestas aleatórias até atingir
      uma densidade alvo, conectando vértices a vizinhos com probabilidade `probabilidade`.

      Retorna: (Vertices, Arestas, densidade)
        - Vertices: .vertices = vetor de tuplas (x,y), .hash = Dict tupla→índice
        - Arestas: .arestas = vetor de (i,j), .hash = Set para busca rápida
        - densidade: densidade final do grafo
    """

    # Cria conjunto inicial de arestas
    vertices, arestas = gerar_uma_arvore(num_vertices, rng)

    # Contador de visitas por vértice
    num_visitas = fill(0, length(vertices.vertices))

    while length(arestas.arestas) < num_arestas

        # Escolhe vértice aleatório
        u = rand(rng, 1:length(vertices.vertices))
        vertice = vertices.vertices[u]

        # Expande raio de busca baseado no número de visitas
        num_visitas[u] += 1
        raio = num_visitas[u]

        # Busca vizinhos no raio atual
        vizinhos = grid_layout_proprio(vertice[1], vertice[2], raio)

        # Tenta conectar com vizinhos
        for vizinho in vizinhos
            if length(arestas.arestas) >= num_arestas
                densidade = length(arestas.arestas) / (num_vertices * (num_vertices - 1))
                return vertices, arestas, densidade
            end

            if haskey(vertices.hash, vizinho) && rand(rng) < probabilidade
                v = vertices.hash[vizinho]

                # Cria aresta ordenada (grafo não-direcionado)
                aresta = u < v ? (u, v) : (v, u)

                if !(aresta in arestas.hash)
                    push!(arestas.arestas, aresta)
                    push!(arestas.hash, aresta)
                end
            end
        end
    end

    return vertices, arestas
end

function aleatorizar_posicao_das_coordenadas(vertices::Vertices, rng::AbstractRNG)
    """
    Move os vértices aleatoriamente dentro de um raio da posição original.
    Cada vértice é movido para uma nova posição dentro de um quadrado
    centrado na posição original com lado 2*raio.
    """
    # Raio de movimentação
    raio = 0.35
    
    # Percorre todos os vértices 
    for i in 1:length(vertices.vertices)
        # Obtém a coordenada original do vértice
        x_original, y_original = vertices.vertices[i]
        
        # Define os limites de movimento baseados na posição original
        x_min = x_original - raio
        x_max = x_original + raio
        y_min = y_original - raio
        y_max = y_original + raio
        
        # Gera novas coordenadas aleatórias dentro dos limites
        x_novo = x_min + rand(rng) * (x_max - x_min)
        y_novo = y_min + rand(rng) * (y_max - y_min)
        
        # Atualiza a posição do vértice
        vertices.vertices[i] = (x_novo, y_novo)
        
        # Atualiza o hash para manter a consistência
        # Remove a entrada antiga e adiciona a nova
        old_pos = vertices.vertices[i]
        delete!(vertices.hash, old_pos)
        vertices.hash[(x_novo, y_novo)] = i
    end
end

function gerar_uma_instancia(num_vertices::Int, num_arestas::Int, probabilidade::Float64, rng::AbstractRNG)
    # Gera os vertices e arestas de um grafo usando coordenadas do R2
    vertices, arestas = criar_grafo_nao_dirigido(num_vertices, num_arestas, probabilidade, rng)
    aleatorizar_posicao_das_coordenadas(vertices, rng)
    return GrafoCustomizado(vertices, arestas, false)
end