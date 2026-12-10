# Encapsulo algumas coisas para evitar passar vários parâmetros...
mutable struct Problema # Usado no Dijk
    heap::HeapMinimoMapeado
    predecessores::Vector{Int}
    distancias::Vector{Float64} # Guarda as distâncias (acumuladas reais)
    visitados::Vector{Bool}
    destino::Int
    partida::Int
end

function Problema(n::Int, partida::Int, destino::Int)
    # Inicializa um heap de mínimo customizado
    heap_ = HeapMinimoMapeado(n)
    inserir_elemento!(heap_, partida, 0.0) # Adiciona a origem no heap...
    return Problema(heap_, fill(-1, n), fill(0.0, n), fill(false, n), destino, partida)
end

# Daqui para baixo é usado na construção do grafo
mutable struct Vertices
    vertices::Vector{Tuple{Float64, Float64}}
    hash::Dict{Tuple{Float64, Float64}, Int}
end

function Vertices(centro::Tuple{Float64, Float64})
    vertices_ = [centro]
    hash_ = Dict{Tuple{Float64, Float64}, Int}()
    hash_[centro] = 1  # índice no vetor vertices_
    return Vertices(vertices_, hash_)
end

mutable struct Arestas
    arestas::Vector{Tuple{Int, Int}}
    hash::Set{Tuple{Int, Int}}
end

function Arestas()
    arestas_ = Tuple{Int, Int}[]  # Vetor vazio
    hash_ = Set{Tuple{Int, Int}}()
    return Arestas(arestas_, hash_)
end

mutable struct GrafoCustomizado
    coordenadas::Vector{Tuple{Float64, Float64}}
    arestas::Dict{Int, Vector{Tuple{Int, Float64}}}  # vertice_u: [(vizinho_1, peso_1), ... (vizinho_n, peso_n)]
    direcional::Bool
end

function GrafoCustomizado(vertices::Vertices, arestas::Arestas, direcional::Bool)
    # Monta um grafo com base em estruturas preenchidas
    coordenadas_ = vertices.vertices
    arestas_ = Dict{Int, Vector{Tuple{Int, Float64}}}()
    
    # Inicializa o dicionário de arestas para todos os vértices
    for i in 1:length(coordenadas_)
        arestas_[i] = Tuple{Int, Float64}[]
    end
    
    # Percorre todas as arestas
    for i in 1:length(arestas.arestas)
        u_idx = arestas.arestas[i][1]  # Índice do vértice u
        v_idx = arestas.arestas[i][2]  # Índice do vértice v
        # Coleta as coordenadas de cada vértice
        coord_u = vertices.vertices[u_idx]  # Coordenada (x,y) do vértice u
        coord_v = vertices.vertices[v_idx]  # Coordenada (x,y) do vértice v
        # Calcula a distância euclidiana
        distancia = sqrt((coord_u[1] - coord_v[1])^2 + (coord_u[2] - coord_v[2])^2)
        # Adiciona arestas de ida
        push!(arestas_[u_idx], (v_idx, distancia))
        if !direcional
            # Adiciona arestas de volta
            push!(arestas_[v_idx], (u_idx, distancia))
        end
    end
    return GrafoCustomizado(coordenadas_, arestas_, direcional)
end
