% ============================================
% explicacao.pl
% Predicados explicativos do sistema
% ============================================

% IMPORTANTE:
% Este arquivo assume que os fatos de entrada.txt
% já foram carregados (via principal.pl ou consult/1).

% Usa:
%   - ocorrencia/5
%   - equipe/4
%   - veiculo/3
%   - tipo_requerido/2
%   - recurso_necessario/2
%   - veiculo_tipo_compativel/2
%   - alocacao_valida/4
%   - melhor_alocacao/4


% ============================================
% MOTIVO_FALHA/2
% ============================================
% Retorna um átomo explicando por que uma
% ocorrência não pôde ser alocada.
%
% IMPORTANTE:
% - Se EXISTE alguma alocação válida, retorna 'nenhum'.
% - Só entra nos outros motivos se NÃO existir
%   nenhuma alocação possível.
% ============================================

% Caso 0: já existe alocação válida -> nenhuma falha
motivo_falha(Ocorrencia, nenhum) :-
    alocacao_valida(Ocorrencia, _, _, _), !.

% 1) Não existe nenhuma equipe compatível com o tipo da ocorrência
motivo_falha(Ocorrencia, sem_equipe_compativel) :-
    ocorrencia(Ocorrencia, TipoOc, _, _, _),
    tipo_requerido(TipoOc, TipoEq),
    \+ equipe(_, TipoEq, _, _), !.

% 2) Existe equipe do tipo certo, mas nenhuma tem os recursos necessários
motivo_falha(Ocorrencia, recursos_insuficientes) :-
    ocorrencia(Ocorrencia, TipoOc, _, _, _),
    tipo_requerido(TipoOc, TipoEq),
    recurso_necessario(TipoOc, RecursoNec),
    equipe(_, TipoEq, _, _),        % existe equipe do tipo correto
    \+ (
        equipe(_, TipoEq, _, Recursos),
        member(RecursoNec, Recursos)
    ), !.

% 3) Não há nenhum veículo com tipo compatível para esse tipo de ocorrência
motivo_falha(Ocorrencia, sem_veiculo_compativel) :-
    ocorrencia(Ocorrencia, TipoOc, _, _, _),
    \+ (
        veiculo(_, TipoV, _),
        veiculo_tipo_compativel(TipoOc, TipoV)
    ), !.

% 4) Há veículos compatíveis em tipo, mas nenhum tem alcance suficiente
motivo_falha(Ocorrencia, fora_de_alcance) :-
    ocorrencia(Ocorrencia, TipoOc, _, _, Dist),
    % existe pelo menos um tipo de veiculo compatível
    veiculo(_, TipoV, _),
    veiculo_tipo_compativel(TipoOc, TipoV),
    % mas nenhum deles tem autonomia >= Dist
    \+ (
        veiculo(_, TipoV2, Autonomia),
        veiculo_tipo_compativel(TipoOc, TipoV2),
        Autonomia >= Dist
    ), !.

% 5) Todas as demais falhas: conflito de turno / ocupação
motivo_falha(_Ocorrencia, conflito_turno).


% ============================================
% JUSTIFICA_ALOCACAO/5
% ============================================
% justifica_alocacao(Ocorrencia, Equipe, Veiculo, Turno, Justificativa)
%
% Gera uma lista estruturada com todos os
% motivos que tornaram a alocação válida.
% Falha se a alocação NÃO for válida.
% ============================================

justifica_alocacao(Ocorrencia, Equipe, Veiculo, Turno, Justificativa) :-
    alocacao_valida(Ocorrencia, Equipe, Veiculo, Turno),
    equipe(Equipe, TipoEquipe, RegiaoEq, Recursos),
    veiculo(Veiculo, TipoVeiculo, Alcance),
    ocorrencia(Ocorrencia, TipoOc, RegiaoOc, Prioridade, Distancia),
    Justificativa = [
        equipe_compativel(TipoEquipe, TipoOc),
        recursos_adequados(Recursos, TipoOc),
        veiculo_compativel(TipoVeiculo, TipoOc),
        veiculo_alcance(Alcance, Distancia),
        regiao_proxima(RegiaoEq, RegiaoOc),
        prioridade(Prioridade),
        disponivel(Equipe, Turno),
        disponivel(Veiculo, Turno)
    ].


% ============================================
% EXPLICACAO_SOLUCAO/2
% ============================================
% explicacao_solucao(Ocorrencia, Explicacao)
%
% - Se houver melhor alocação:
%     Explicacao = solucao(Equipe, Veiculo, Turno, Justificativa)
% - Se NÃO houver NENHUMA alocação:
%     Explicacao = falha(Motivo)
% ============================================

explicacao_solucao(Ocorrencia, solucao(Equipe, Veiculo, Turno, Justificativa)) :-
    melhor_alocacao(Ocorrencia, Equipe, Veiculo, Turno),
    justifica_alocacao(Ocorrencia, Equipe, Veiculo, Turno, Justificativa),
    !.

explicacao_solucao(Ocorrencia, falha(Motivo)) :-
    \+ alocacao_valida(Ocorrencia, _, _, _),
    motivo_falha(Ocorrencia, Motivo).


% ============================================
% explicacao_completa/2
% ============================================
% explicacao_completa(Ocorrencia, Explicacao)
%
% Caso 1: existe melhor alocação
%   Explicacao = sucesso(Equipe, Veiculo, Turno, ListaDeRegras)
%
% Caso 2: NÃO existe nenhuma alocação
%   Explicacao = falha(MotivoGeral, ListaDeRegrasComStatus)
%
% Onde ListaDeRegras é algo do tipo:
%   [
%     regra(equipe_compativel, ok, detalhes(TipoEq, TipoOc)),
%     regra(recursos_adequados, ok, detalhes(Recursos, TipoOc)),
%     regra(veiculo_compativel, ok, detalhes(TipoVeic, TipoOc)),
%     ...
%   ]
% ============================================

% ----- Caso de SUCESSO -----
explicacao_completa(Ocorrencia,
                    sucesso(Equipe, Veiculo, Turno, Validacoes)) :-
    melhor_alocacao(Ocorrencia, Equipe, Veiculo, Turno),
    ocorrencia(Ocorrencia, TipoOc, RegiaoOc, Prioridade, Distancia),
    equipe(Equipe, TipoEq, RegiaoEq, Recursos),
    veiculo(Veiculo, TipoVeic, Alcance),

    Validacoes = [
        regra(equipe_compativel, ok,
              detalhes(TipoEq, TipoOc)),
        regra(recursos_adequados, ok,
              detalhes(Recursos, TipoOc)),
        regra(veiculo_compativel, ok,
              detalhes(TipoVeic, TipoOc)),
        regra(veiculo_alcance, ok,
              detalhes(Alcance, Distancia)),
        regra(proximidade, ok,
              detalhes(RegiaoEq, RegiaoOc)),
        regra(disponibilidade_equipe, ok,
              detalhes(Equipe, Turno)),
        regra(disponibilidade_veiculo, ok,
              detalhes(Veiculo, Turno)),
        regra(prioridade_permitida, ok,
              detalhes(Prioridade, Turno))
    ], !.

% ----- Caso de FALHA -----
explicacao_completa(Ocorrencia,
                    falha(MotivoGeral, Validacoes)) :-
    \+ alocacao_valida(Ocorrencia, _E, _V, _T),
    motivo_falha(Ocorrencia, MotivoGeral),
    status_por_motivo(MotivoGeral, Validacoes).



% ============================================
% status_por_motivo/2
% ============================================
% Mapeia o MotivoGeral de falha (motivo_falha/2)
% para uma lista de status por regra.
%
% Convenção de status:
%   - ok
%   - falha
%   - nao_avaliado
% ============================================

status_por_motivo(sem_equipe_compativel, [
    regra(equipe_compativel,        falha,       detalhes(sem_equipe_adequada)),
    regra(recursos_adequados,       nao_avaliado,detalhes(sem_equipe)),
    regra(veiculo_compativel,       nao_avaliado,detalhes(depende_equipe)),
    regra(veiculo_alcance,          nao_avaliado,detalhes(depende_veiculo)),
    regra(proximidade,              nao_avaliado,detalhes(depende_equipe)),
    regra(disponibilidade_equipe,   nao_avaliado,detalhes(sem_equipe)),
    regra(disponibilidade_veiculo,  nao_avaliado,detalhes(depende_veiculo)),
    regra(prioridade_permitida,     nao_avaliado,detalhes(nao_testado))
]).

status_por_motivo(recursos_insuficientes, [
    regra(equipe_compativel,        ok,          detalhes(equipe_tipo_correto)),
    regra(recursos_adequados,       falha,       detalhes(equipe_sem_recurso_necessario)),
    regra(veiculo_compativel,       nao_avaliado,detalhes(depende_veiculo)),
    regra(veiculo_alcance,          nao_avaliado,detalhes(depende_veiculo)),
    regra(proximidade,              nao_avaliado,detalhes(depende_equipe)),
    regra(disponibilidade_equipe,   nao_avaliado,detalhes(nao_testado)),
    regra(disponibilidade_veiculo,  nao_avaliado,detalhes(nao_testado)),
    regra(prioridade_permitida,     nao_avaliado,detalhes(nao_testado))
]).

status_por_motivo(sem_veiculo_compativel, [
    regra(equipe_compativel,        ok,          detalhes(equipe_tipo_correto)),
    regra(recursos_adequados,       ok,          detalhes(equipe_tem_recurso)),
    regra(veiculo_compativel,       falha,       detalhes(sem_tipo_de_veiculo_adequado)),
    regra(veiculo_alcance,          nao_avaliado,detalhes(sem_veiculo_para_testar)),
    regra(proximidade,              nao_avaliado,detalhes(depende_equipe_veiculo)),
    regra(disponibilidade_equipe,   nao_avaliado,detalhes(nao_testado)),
    regra(disponibilidade_veiculo,  nao_avaliado,detalhes(nao_testado)),
    regra(prioridade_permitida,     nao_avaliado,detalhes(nao_testado))
]).

status_por_motivo(fora_de_alcance, [
    regra(equipe_compativel,        ok,          detalhes(equipe_tipo_correto)),
    regra(recursos_adequados,       ok,          detalhes(equipe_tem_recurso)),
    regra(veiculo_compativel,       ok,          detalhes(ha_veiculo_adequado_em_tipo)),
    regra(veiculo_alcance,          falha,       detalhes(sem_alcance_suficiente)),
    regra(proximidade,              nao_avaliado,detalhes(nao_testado)),
    regra(disponibilidade_equipe,   nao_avaliado,detalhes(nao_testado)),
    regra(disponibilidade_veiculo,  nao_avaliado,detalhes(nao_testado)),
    regra(prioridade_permitida,     nao_avaliado,detalhes(nao_testado))
]).

status_por_motivo(conflito_turno, [
    regra(equipe_compativel,        ok,          detalhes(existe_equipe_adequada)),
    regra(recursos_adequados,       ok,          detalhes(recursos_ok)),
    regra(veiculo_compativel,       ok,          detalhes(veiculo_tipo_ok)),
    regra(veiculo_alcance,          ok,          detalhes(veiculo_alcance_ok)),
    regra(proximidade,              ok,          detalhes(regioes_proximas_ou_atingiveis)),
    regra(disponibilidade_equipe,   falha,       detalhes(equipes_ocupadas_ou_em_conflito)),
    regra(disponibilidade_veiculo,  falha,       detalhes(veiculos_ocupados_ou_em_conflito)),
    regra(prioridade_permitida,     ok,          detalhes(prioridade_compativel_com_turnos))
]).
