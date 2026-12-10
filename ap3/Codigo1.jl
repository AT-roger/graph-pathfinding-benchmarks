"""
Heap mínimo mapeado para buscas rápidas em O(1)
"""
mutable struct HeapMinimoMapeado
    tamanho::Int
    valores_heap::Vector{Float64}
    posicao_no_heap::Vector{Int}     # posicao_no_heap[vertice] = posição do vértice no heap
    vertice_na_posicao::Vector{Int}  # vertice_na_posicao[pos] = vértice que está na posição `pos` do heap

    function HeapMinimoMapeado(max_elementos::Int)
        new(0, fill(Inf, max_elementos), fill(-1, max_elementos), fill(-1, max_elementos))
    end
end

function trocar_elementos!(heap::HeapMinimoMapeado, i::Int, j::Int)
    """
    Troca dois elementos de posição no heap e atualiza os mapeamentos.
    """
    heap.valores_heap[i], heap.valores_heap[j] = heap.valores_heap[j], heap.valores_heap[i]

    vertice_i = heap.vertice_na_posicao[i]
    vertice_j = heap.vertice_na_posicao[j]

    heap.vertice_na_posicao[i], heap.vertice_na_posicao[j] = vertice_j, vertice_i

    heap.posicao_no_heap[vertice_i] = j
    heap.posicao_no_heap[vertice_j] = i
end

function subir_na_arvore!(heap::HeapMinimoMapeado, posicao::Int)
    """
    Move o elemento para cima no heap até restaurar a propriedade de mínimo.
    """
    pos = posicao
    while pos > 1
        pai = pos >> 1  # divisão por 2
        if heap.valores_heap[pos] < heap.valores_heap[pai]
            trocar_elementos!(heap, pos, pai)
            pos = pai
        else
            return
        end
    end
end

function inserir_elemento!(heap::HeapMinimoMapeado, vertice::Int, valor::Float64)
    """
    Insere novo vértice no heap com determinado valor.
    """
    heap.tamanho += 1
    pos = heap.tamanho

    heap.valores_heap[pos] = valor
    heap.vertice_na_posicao[pos] = vertice
    heap.posicao_no_heap[vertice] = pos

    subir_na_arvore!(heap, pos)
end

function descer_na_arvore!(heap::HeapMinimoMapeado, posicao::Int)
    """
    Move o elemento para baixo no heap até restaurar a propriedade de mínimo.
    """
    pos = posicao
    while true
        filho_esquerdo = pos << 1
        filho_direito = filho_esquerdo + 1
        menor_posicao = pos

        if filho_esquerdo <= heap.tamanho && heap.valores_heap[filho_esquerdo] < heap.valores_heap[menor_posicao]
            menor_posicao = filho_esquerdo
        end

        if filho_direito <= heap.tamanho && heap.valores_heap[filho_direito] < heap.valores_heap[menor_posicao]
            menor_posicao = filho_direito
        end

        menor_posicao == pos && return

        trocar_elementos!(heap, pos, menor_posicao)
        pos = menor_posicao
    end
end

function extrair_minimo!(heap::HeapMinimoMapeado)
    """
    Remove e retorna o vértice de menor valor do heap.
    """
    vertice_minimo = heap.vertice_na_posicao[1]
    valor_minimo = heap.valores_heap[1]

    heap.valores_heap[1] = heap.valores_heap[heap.tamanho]
    heap.vertice_na_posicao[1] = heap.vertice_na_posicao[heap.tamanho]
    heap.posicao_no_heap[heap.vertice_na_posicao[1]] = 1

    heap.posicao_no_heap[vertice_minimo] = -1
    heap.tamanho -= 1

    heap.tamanho > 0 && descer_na_arvore!(heap, 1)

    return vertice_minimo, valor_minimo
end

function diminuir_valor!(heap::HeapMinimoMapeado, vertice::Int, novo_valor::Float64)
    """
    Atualiza o valor de um vértice específico no heap para um valor menor.
    """
    pos = heap.posicao_no_heap[vertice]
    heap.valores_heap[pos] = novo_valor
    subir_na_arvore!(heap, pos)
end

function esta_no_heap(heap::HeapMinimoMapeado, vertice::Int)
    """
    Verifica se um vértice está atualmente no heap.
    """
    return heap.posicao_no_heap[vertice] != -1
end

function obter_valor(heap::HeapMinimoMapeado, vertice::Int)
    """
    Retorna o valor atual associado ao vértice no heap.
    """
    return heap.valores_heap[heap.posicao_no_heap[vertice]]
end

esta_vazio(heap::HeapMinimoMapeado) = heap.tamanho == 0