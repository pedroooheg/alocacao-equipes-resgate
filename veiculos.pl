% ============================================
% veiculos.pl
% Predicados relacionados a veículos
% ============================================

% Usa:
%   - veiculo/3
%   - ocorrencia/5
%   - veiculo_tipo_compativel/2

% --------------------------------------------
% VEICULO_ALCANCE/2
% --------------------------------------------
% Verdadeiro se a autonomia do veículo é
% suficiente para a distância da ocorrência.
%
% Ex:
%   ?- veiculo_alcance(v1, o1).
%   true.
% --------------------------------------------
veiculo_alcance(Veiculo, Ocorrencia) :-
    veiculo(Veiculo, _Tipo, AutonomiaKm),
    ocorrencia(Ocorrencia, _TipoOc, _Regiao, _Prio, DistanciaKm),
    AutonomiaKm >= DistanciaKm.

% --------------------------------------------
% VEICULO_COMPATIVEL/2
% --------------------------------------------
% Verdadeiro se o tipo do veículo é compatível
% com o tipo da ocorrência.
%
% Usa veiculo_tipo_compativel/2 da base.
%
% Ex:
%   ?- veiculo_compativel(v2, o2).
%   true.
% --------------------------------------------
veiculo_compativel(Veiculo, Ocorrencia) :-
    veiculo(Veiculo, TipoVeiculo, _),
    ocorrencia(Ocorrencia, TipoOcorr, _Regiao, _Prio, _Dist),
    veiculo_tipo_compativel(TipoOcorr, TipoVeiculo).
