% ============================================
% equipes.pl
% Predicados relacionados a equipes
% ============================================

% Usa:
%   - equipe/4
%   - ocorrencia/5
%   - tipo_requerido/2
%   - recurso_necessario/2
%
% Esses fatos vêm de entrada.txt

% --------------------------------------------
% EQUIPE_COMPATIVEL/2
% --------------------------------------------
% Verdadeiro se a equipe tem o tipo adequado
% para o tipo de ocorrência.
%
% incendio  -> bombeiro
% acidente  -> medico
% enchente  -> defesa_civil
% desabamento -> bombeiro
%
% Ex:
%   ?- equipe_compativel(eq1, o1).
%   true.
% --------------------------------------------
equipe_compativel(Equipe, Ocorrencia) :-
    equipe(Equipe, TipoEquipe, _, _),
    ocorrencia(Ocorrencia, TipoOcorr, _, _, _),
    tipo_requerido(TipoOcorr, TipoEquipe).

% --------------------------------------------
% RECURSOS_ADEQUADOS/2
% --------------------------------------------
% Verdadeiro se a equipe possui o recurso
% necessário para aquele tipo de ocorrência.
%
% incendio  -> caminhao
% acidente  -> ambulancia
% enchente  -> barco
% desabamento -> caminhao
%
% Ex:
%   ?- recursos_adequados(eq1, o1).
%   true.
% --------------------------------------------
recursos_adequados(Equipe, Ocorrencia) :-
    equipe(Equipe, _, _, Recursos),
    ocorrencia(Ocorrencia, TipoOcorr, _, _, _),
    recurso_necessario(TipoOcorr, RecursoNec),
    member(RecursoNec, Recursos).
