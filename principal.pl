% ============================================
% principal.pl
% Arquivo principal do sistema
% ============================================

% Carrega regras
:- [equipes].
:- [veiculos].
:- [alocacao].
:- [explicacao].

% Ponto de entrada ao iniciar o Prolog com este arquivo
:- initialization(main).

main :-
    % Carrega fatos de entrada
    consult('entrada.txt'),

    % Abre arquivo de saída
    open('saida.txt', write, Out),
    set_output(Out),

    gerar_relatorio,

    close(Out),
    halt.

% --------------------------------------------
% GERA_RELATORIO/0
% --------------------------------------------
% Gera um relatório com:
%   - melhor alocação para cada ocorrência (via explicacao_solucao/2)
%   - justificativa ou motivo de falha
%   - explicações completas (via explicacao_completa/2)
% --------------------------------------------
gerar_relatorio :-
    write('=== SISTEMA DE ALOCACAO DE EQUIPES DE RESGATE ==='), nl, nl,
    listar_alocacoes,
    nl,
    write('=== EXPLICACOES COMPLETAS POR OCORRENCIA ==='), nl, nl,
    listar_explicacoes_completas,
    nl,
    write('=== FIM DA EXECUCAO ==='), nl.

% --------------------------------------------
% LISTAR_ALOCACOES/0
% --------------------------------------------
% Lista todas as ocorrencias e tenta alocar
% usando explicacao_solucao/2 (sucesso/falha)
% --------------------------------------------
listar_alocacoes :-
    findall(O, ocorrencia(O, _, _, _, _), Ocorrencias),
    listar_alocacoes(Ocorrencias, 1).

listar_alocacoes([], _).
listar_alocacoes([O|Outros], N) :-
    format('=== OCORRENCIA ~w ===~n', [N]),
    ocorrencia(O, Tipo, Regiao, Prioridade, Dist),
    format('Ocorrencia: ~w (~w, ~w, ~w, ~w km)~n',
           [O, Tipo, Regiao, Prioridade, Dist]),
    (   explicacao_solucao(O, solucao(Eq, Ve, T, Just))
    ->  write('Status: ALOCADO COM SUCESSO'), nl,
        format('Equipe: ~w~n', [Eq]),
        format('Veiculo: ~w~n', [Ve]),
        format('Turno: ~w~n', [T]),
        write('Justificativa: '), nl,
        imprimir_justificativa(Just), nl
    ;   explicacao_solucao(O, falha(Motivo)),
        write('Status: IMPOSSIVEL ALOCAR'), nl,
        format('Motivo: ~w~n~n', [Motivo])
    ),
    nl,
    N1 is N + 1,
    listar_alocacoes(Outros, N1).

% Imprime cada item da lista de justificativa em uma linha
imprimir_justificativa([]).
imprimir_justificativa([J|Js]) :-
    format('  - ~w~n', [J]),
    imprimir_justificativa(Js).

% --------------------------------------------
% LISTAR_EXPLICACOES_COMPLETAS/0
% --------------------------------------------
% Para cada ocorrencia na base, chama
% explicacao_completa/2 e imprime o termo
% estruturado (sucesso/4 ou falha/2)
% --------------------------------------------
listar_explicacoes_completas :-
    findall(O, ocorrencia(O, _, _, _, _), Ocorrencias),
    listar_explicacoes_completas(Ocorrencias).

listar_explicacoes_completas([]).
listar_explicacoes_completas([O|Outros]) :-
    format('[OCORRENCIA ~w]~n', [O]),
    explicacao_completa(O, Exp),
    format('~w~n~n', [Exp]),
    listar_explicacoes_completas(Outros).
