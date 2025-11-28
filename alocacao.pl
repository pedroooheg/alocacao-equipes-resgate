% ============================================
% alocacao.pl
% Predicados principais de alocação
% ============================================

% Este arquivo depende de:
%   - equipes.pl
%   - veiculos.pl
%   - fatos de entrada.txt
%
% Turnos considerados: manha, tarde, noite.

turno(manha).
turno(tarde).
turno(noite).

% --------------------------------------------
% DISPONIVEL/2
% --------------------------------------------
% Uma entidade (equipe ou veiculo) está
% disponível se NÃO estiver ocupada no turno.
%
% Mundo fechado: se não há fato ocupada/2,
% consideramos disponível.
% --------------------------------------------
disponivel(Entidade, Turno) :-
    \+ ocupada(Entidade, Turno).

% --------------------------------------------
% PRIORIDADE_PERMITIDA/2
% --------------------------------------------
% Aqui poderíamos restringir urgentes a
% determinado turno. Para manter compatível
% com o exemplo de saida.txt (urgentes em
% manhã e tarde), NÃO restringimos.
% --------------------------------------------
prioridade_permitida(_Prioridade, _Turno).

% --------------------------------------------
% ALOCACAO_VALIDA/4
% --------------------------------------------
% Agrega TODAS as restrições:
%   - equipe compatível
%   - recursos adequados
%   - veículo compatível
%   - alcance suficiente
%   - proximidade geográfica
%   - disponibilidade de equipe e veículo
%   - regra de prioridade (aqui neutra)
%
% Pode gerar múltiplas soluções por backtracking.
%
% Ex:
%   ?- alocacao_valida(o2, E, V, T).
% --------------------------------------------
alocacao_valida(Ocorrencia, Equipe, Veiculo, Turno) :-
    ocorrencia(Ocorrencia, _TipoOc, RegiaoOc, Prioridade, _Dist),
    equipe_compativel(Equipe, Ocorrencia),
    recursos_adequados(Equipe, Ocorrencia),
    veiculo_compativel(Veiculo, Ocorrencia),
    veiculo_alcance(Veiculo, Ocorrencia),
    equipe(Equipe, _TipoEq, RegiaoEq, _Recursos),
    proxima(RegiaoEq, RegiaoOc),
    turno(Turno),
    disponivel(Equipe, Turno),
    disponivel(Veiculo, Turno),
    prioridade_permitida(Prioridade, Turno).

% --------------------------------------------
% EXTENSÃO: OTIMIZAÇÃO
% MELHOR_ALOCACAO/4
% --------------------------------------------
% Escolhe a alocação válida com MENOR
% distância para uma ocorrência.
%
% Ex:
%   ?- melhor_alocacao(o4, E, V, T).
% --------------------------------------------
melhor_alocacao(Ocorrencia, Equipe, Veiculo, Turno) :-
    findall(Dist-Equi-Veic-Tu,
            ( alocacao_valida(Ocorrencia, Equi, Veic, Tu),
              ocorrencia(Ocorrencia, _, _, _, Dist)
            ),
            Lista),
    Lista \= [],
    sort(Lista, [ _Dist-Equipe-Veiculo-Turno | _ ]).
