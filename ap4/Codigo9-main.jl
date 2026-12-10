using ProgressMeter
using Random
using CSV
using Printf
using DataFrames

include("Codigo1.jl")
include("Codigo2.jl")
include("Codigo3.jl")
include("Codigo4.jl")
include("Codigo5.jl")
include("Codigo6.jl")
include("Codigo7.jl")
include("Codigo8.jl")
include("CodigosChatGPT.jl")

mutable struct Metricas # Guarda informações do grafo
    densidade::Float64
    diametro::Float64
    excentricidade_media::Float64
    iteracoes_metodo1::Int
    grau_clusterizacao::Float64
    grau_medio::Float64
    num_vertices::Int64
    seed::MersenneTwister
    tempo_medio_metodo1::Float64
    # vertices_mais_distantes
    partida::Int
    destino::Int
end

function Metricas(grafo::GrafoCustomizado, num_vertices::Int, densidade_relativa::Float64, max_iteracoes::Int, seed::MersenneTwister)
    # Calcula as métricas principais do trabalho
    # densidade = calcular_densidade(grafo)
    densidade = densidade_relativa
    excentricidade_media, diametro, vertices_mais_distantes = calcular_excentricidade_diametro_dijkstra_completo(grafo)
    grau_clusterizacao = calcular_grau_clusterizacao_global(grafo)
    grau_medio = calcular_grau_medio(grafo)

    # Captura os pontos de partida e destino
    partida = vertices_mais_distantes[1]
    destino = vertices_mais_distantes[2]

    # Incializa o contador do métodos
    iteracoes_metodo1 = -1
    tempo_medio_metodo1 = 0

    # Calcula o tempo médio de execução dos dois algoritmos do trabalho
    usar_kmeans = true
    #num_centroides = ceil(Int, 0.015 * num_vertices)
    num_centroides = ceil(Int, log2(num_vertices))
    landmarks = Landmarks(grafo, usar_kmeans, num_centroides, 42) #  Gera os landmarks
    for _ in 1:max_iteracoes
        # Executando alguma coisa
        tempo_a_estrela = @elapsed begin
            # A estrela
            #_, processados1, _, _ = dijkstra(grafo, partida, destino, true, false)
            # ALTs
            _, processados1, _, _ = dijkstra_landmarks_todos(grafo, partida, destino, landmarks, false)
            #_, processados1, _, _ = dijkstra_landmarks_proximos_u_destino(grafo, partida, destino, landmarks, false)
            #_, processados1, _, _ = dijkstra_landmarks_proximos_u(grafo, partida, destino, landmarks, false)
        end
        # Atualização de valores
        tempo_medio_metodo1 += tempo_a_estrela
        iteracoes_metodo1 = processados1
    end
    # Ajusta os valores de tempo
    tempo_medio_metodo1 /= max_iteracoes

    return Metricas(densidade, diametro, excentricidade_media, iteracoes_metodo1, grau_clusterizacao, grau_medio, num_vertices, seed, tempo_medio_metodo1, partida, destino)
end


function formatar_tempo_decorrido(tempo_ns)
    # Converte para milissegundos
    tempo_ms = div(tempo_ns, 1000000)

    # Cálculo de cada unidade de tempo
    horas    = div(tempo_ms, 3600000)
    minutos  = div(mod(tempo_ms, 3600000), 60000)
    segundos = div(mod(tempo_ms, 60000), 1000)
    milissegundos = mod(tempo_ms, 1000)
    nanosegundos_restantes = mod(tempo_ns, 1000000)

    # Formata como HH:MM:SS:MMM:UUUUUU
    return @sprintf("%02d:%02d:%02d:%03d:%06d", horas, minutos, segundos, milissegundos, nanosegundos_restantes)
end

# Debug
function debug()
    
    # Configuração dos parâmetros do benchmark
    rng_base = MersenneTwister(5432)
    max_iteracoes = 3 # Máximo de iterações para o cálculo da média de tempo

    # Inicializa um vetor de métricas
    metricas = []

    println("Inicializando benchmark")
    tempo_execucao = @elapsed begin
        @showprogress for num_vertices in [2048, 1024, 512, 256, 128, 64]
            for densidade_relativa in [0.377, 0.477, 0.577, 0.677, 0.777]
                # Gerar 5 grafos com seeds diferentes para diversificar vertices e densidades
                for _ in 1:10
                    # Gera uma seed única para este grafo
                    seed_usada = rand(rng_base, UInt)
                    rng = MersenneTwister(seed_usada)
                    # Calcula o número de aresta para o grafo não direcionado
                    rng_teste = copy(rng)
                    vertices, arestas = gerar_uma_arvore(num_vertices, rng_teste)
                    # Definindo min e max de arestas
                    min_arestas = length(arestas.arestas)
                    arestas = conectar_vizinhos_da_arvore(vertices, arestas)
                    max_arestas = length(arestas.arestas)
                    num_arestas = ceil(Int, min_arestas + densidade_relativa * (max_arestas - min_arestas))
                    grafo = gerar_uma_instancia(num_vertices, num_arestas, 0.42, rng)
                    # Coleta a métricas do grafo
                    metrica = Metricas(grafo, num_vertices, densidade_relativa, max_iteracoes, rng)
                    # Adiciona as métricas calculadas ao vetor de métricas
                    push!(metricas, metrica)
                end
            end
        end
    end

    tempo_execucao = formatar_tempo_decorrido(Int(round(tempo_execucao * 1e9)))
    println("Todas as instâncias foram geradas em: $tempo_execucao")
    
    # Converte para DataFrame
    df = DataFrame(
        densidade = [m.densidade for m in metricas],
        diametro = [m.diametro for m in metricas],
        excentricidade_media = [m.excentricidade_media for m in metricas],
        iteracoes_metodo1 = [m.iteracoes_metodo1 for m in metricas],
        # Removido iteracoes_metodo2
        grau_clusterizacao = [m.grau_clusterizacao for m in metricas],
        grau_medio = [m.grau_medio for m in metricas],
        num_vertices = [m.num_vertices for m in metricas],
        tempo_medio_metodo1 = [m.tempo_medio_metodo1 for m in metricas],
        # Removido tempo_medio_metodo2
        partida = [m.partida for m in metricas],
        destino = [m.destino for m in metricas]
    )


    # Salva o CSV
    CSV.write("metricas_ALTTK2M1.csv", df)
    println("CSV salvo como metricas.csv")

end

#executar_benchmark()
debug()