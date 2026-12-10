using Plots
gr()

function plot_clusters(centroides, grafo::GrafoCustomizado)
    p = plot(aspect_ratio=:equal)
    
    xs = [coord[1] for coord in grafo.coordenadas]
    ys = [coord[2] for coord in grafo.coordenadas]
    scatter!(p, xs, ys, color=:lightblue, markersize=4, label="Vértices")
    
    for centroide_idx in centroides
        x, y = grafo.coordenadas[centroide_idx]
        scatter!(p, [x], [y], color=:red, markershape=:star5, markersize=10, label="Centroide")
    end
    
    display(p)
end

function plot_centroides_duplos(centroides_kmeans, centroides_gmm, grafo::GrafoCustomizado)
    p = plot(aspect_ratio=:equal, legend=:topright)
    
    xs = [coord[1] for coord in grafo.coordenadas]
    ys = [coord[2] for coord in grafo.coordenadas]
    scatter!(p, xs, ys, color=:lightgray, markersize=4, label="Vértices")
    
    for idx in centroides_kmeans
        x, y = grafo.coordenadas[idx]
        scatter!(p, [x], [y], color=:blue, markershape=:diamond, markersize=6)
    end
    
    for idx in centroides_gmm
        x, y = grafo.coordenadas[idx]
        scatter!(p, [x], [y], color=:red, markershape=:star5, markersize=6)
    end

    display(p)
end

function plot_evolucao_grafo(num_vertices::Int, num_arestas::Int, probabilidade::Float64, rng_base::AbstractRNG)
    rng = copy(rng_base)
    vertices1 = gerar_vertices(num_vertices, rng)
    
    rng = copy(rng_base)
    vertices2, arestas2 = gerar_uma_arvore(num_vertices, rng)
    
    rng = copy(rng_base)
    vertices3 = vertices2
    arestas3 = conectar_vizinhos_da_arvore(vertices2, arestas2)
    #vertices3, arestas3 = criar_grafo_nao_dirigido(num_vertices, num_arestas, probabilidade, rng)
    
    vertices4 = deepcopy(vertices3)
    aleatorizar_posicao_das_coordenadas(vertices4, rng)
    
    # Função auxiliar para calcular graus e gerar vetor de cores discretas
    function graus_e_cores(vertices, arestas)
        n = length(vertices.vertices)
        graus = zeros(Int, n)
        for (u,v) in arestas.arestas
            graus[u] += 1
            graus[v] += 1
        end
        graus_unicos = sort(unique(graus))
        cores = palette(:plasma, length(graus_unicos))
        mapa = Dict{Int,Any}()
        for (i, g) in enumerate(graus_unicos)
            mapa[g] = cores[i]
        end
        cores_graus = [mapa[g] for g in graus]
        return graus, cores_graus
    end
    
    # Para cada grafo: graus e cores
    graus1 = zeros(Int, length(vertices1.vertices))  # Não tem arestas, grau zero para todos
    cores1 = fill(:blue, length(vertices1.vertices))
    
    graus2, cores2 = graus_e_cores(vertices2, arestas2)
    graus3, cores3 = graus_e_cores(vertices3, arestas3)
    graus4, cores4 = graus3, cores3  # p4 é só reposição de p3, mesmos graus e cores
    
    # --- p1 ---
    p1 = plot(title="Vértices", legend=false)
    scatter!(p1, [v[1] for v in vertices1.vertices], [v[2] for v in vertices1.vertices], 
             color=cores1, ms=5)
    
    # --- p2 ---
    p2 = plot(title="Árvore", legend=false)
    for (u,v) in arestas2.arestas
        plot!(p2, [vertices2.vertices[u][1], vertices2.vertices[v][1]], 
                  [vertices2.vertices[u][2], vertices2.vertices[v][2]], color=:gray, alpha=0.5, lw=1, label="")
    end
    scatter!(p2, [v[1] for v in vertices2.vertices], [v[2] for v in vertices2.vertices],
             color=cores2, ms=5)
    
    # --- p3 ---
    p3 = plot(title="Grafo", legend=false)
    for (u,v) in arestas3.arestas
        plot!(p3, [vertices3.vertices[u][1], vertices3.vertices[v][1]], 
                  [vertices3.vertices[u][2], vertices3.vertices[v][2]], color=:gray, alpha=0.3, lw=1, label="")
    end
    scatter!(p3, [v[1] for v in vertices3.vertices], [v[2] for v in vertices3.vertices],
             color=cores3, ms=5)
    
    # --- p4 ---
    p4 = plot(title="Reposicionado", legend=false)
    for (u,v) in arestas3.arestas
        plot!(p4, [vertices4.vertices[u][1], vertices4.vertices[v][1]], 
                  [vertices4.vertices[u][2], vertices4.vertices[v][2]], color=:gray, alpha=0.3, lw=1, label="")
    end
    scatter!(p4, [v[1] for v in vertices4.vertices], [v[2] for v in vertices4.vertices],
             color=cores4, ms=5)
    
    p = plot(p1, p2, p3, p4, layout=(1,4), size=(1200,300))
    display(p)  # no REPL ou Jupyter
    savefig(p, "grafo.png")  # salva para garantir
end

function plot_evolucao_grafo_densidade_relativa(num_vertices::Int, probabilidade::Float64, densidade_relativa::Float64, rng_base::AbstractRNG)
    
    rng = copy(rng_base)
    vertices2, arestas2 = gerar_uma_arvore(num_vertices, rng)
    
    rng = copy(rng_base)
    vertices3 = vertices2
    arestas3 = conectar_vizinhos_da_arvore(vertices2, arestas2)
    
    # Definindo min e max de arestas
    arestas_minimas = arestas2
    arestas_maximas = arestas3
    
    min_arestas = length(arestas_minimas.arestas)
    max_arestas = length(arestas_maximas.arestas)
    
    num_arestas = round(Int, min_arestas + densidade_relativa * (max_arestas - min_arestas))
    
    rng = copy(rng_base)
    vertices4, arestas4 = criar_grafo_nao_dirigido(num_vertices, num_arestas, probabilidade, rng)
    
    # Função auxiliar graus e cores (mesma sua)
    function graus_e_cores(vertices, arestas)
        n = length(vertices.vertices)
        graus = zeros(Int, n)
        for (u,v) in arestas.arestas
            graus[u] += 1
            graus[v] += 1
        end
        graus_unicos = sort(unique(graus))
        cores = palette(:plasma, length(graus_unicos))
        mapa = Dict{Int,Any}()
        for (i, g) in enumerate(graus_unicos)
            mapa[g] = cores[i]
        end
        cores_graus = [mapa[g] for g in graus]
        return graus, cores_graus
    end
    
    graus2, cores2 = graus_e_cores(vertices2, arestas2)
    graus3, cores3 = graus_e_cores(vertices3, arestas3)
    graus4, cores4 = graus_e_cores(vertices4, arestas4)  # Aqui você devia calcular de arestas4
    
    # --- p2 ---
    p2 = plot(title="Árvore", legend=false)
    for (u,v) in arestas2.arestas
        plot!(p2, [vertices2.vertices[u][1], vertices2.vertices[v][1]], 
                  [vertices2.vertices[u][2], vertices2.vertices[v][2]], color=:gray, alpha=0.5, lw=1, label="")
    end
    scatter!(p2, [v[1] for v in vertices2.vertices], [v[2] for v in vertices2.vertices],
             color=cores2, ms=5)
    
    # --- p3 ---
    p3 = plot(title="Grafo Conectado", legend=false)
    for (u,v) in arestas3.arestas
        plot!(p3, [vertices3.vertices[u][1], vertices3.vertices[v][1]], 
                  [vertices3.vertices[u][2], vertices3.vertices[v][2]], color=:gray, alpha=0.3, lw=1, label="")
    end
    scatter!(p3, [v[1] for v in vertices3.vertices], [v[2] for v in vertices3.vertices],
             color=cores3, ms=5)
    
    # --- p4 ---
    p4 = plot(title="Grafo Gerado", legend=false)
    for (u,v) in arestas4.arestas
        plot!(p4, [vertices4.vertices[u][1], vertices4.vertices[v][1]], 
                  [vertices4.vertices[u][2], vertices4.vertices[v][2]], color=:gray, alpha=0.3, lw=1, label="")
    end
    scatter!(p4, [v[1] for v in vertices4.vertices], [v[2] for v in vertices4.vertices],
             color=cores4, ms=5)
    
    p = plot(p2, p3, p4, layout=(1,3), size=(900,300))
    display(p)
    savefig(p, "grafo_densidade_relativa.png")
end
