%% =========================================================================
% SEQUÊNCIA DE ESTRELAS - Estrutura Estelar Newtoniana + EoS de Chandrasekhar
% -------------------------------------------------------------------------
% Autor: Jonathan Joas Zapata Campos
% Manuscrito: RBEF-2026-0244
%
% Descrição:
% Este é o programa CENTRAL do trabalho. Resolve numericamente as equações
% de estrutura estelar (equilíbrio hidrostático + conservação de massa) no
% regime newtoniano, acopladas à equação de estado (EoS) de Chandrasekhar
% para um gás de elétrons degenerado a T=0.
%
% Integra as equações via Runge-Kutta de 4ª ordem (RK4), tomando a densidade
% central rho_c como parâmetro livre. Para cada rho_c obtém-se uma estrela
% (M, R). Repetindo para uma família de rho_c, constrói-se a sequência.
%
% Equações resolvidas:
%   dm/dr = 4*pi*r^2*rho
%   dP/dr = -G*m*rho/r^2
%   fechadas por P = P(rho) [EoS de Chandrasekhar tabulada]
%
% Entrada:
%   - eos_table.mat  (gerado pelo código da EoS / Fig. 1)
%
% Saídas:
%   - sequencia_estrelas.mat  [M(M_sun), R(km), rho_c(g/cm^3)]
%   - sequencia_estrelas.csv
% =========================================================================

clear; clc; close all;
format shortG;

disp('=========================================================');
disp('Sequência de estrelas: estrutura newtoniana + EoS Chandrasekhar');
disp('=========================================================');

%% ------------------------ 1. Parâmetros da sequência ----------------------
rho_c_min = 1e4;      % Densidade central mínima (g/cm^3)
rho_c_max = 2e10;     % Densidade central máxima (g/cm^3)
Nstars    = 400;      % Número de estrelas na sequência

%% ------------------------ 2. Constantes físicas (cgs) ---------------------
G    = 6.673e-8;          % cm^3 g^-1 s^-2 (constante gravitacional)
Msun = 1.9891e33;         % g (massa solar)
Rsun_km = 6.957e5;        % km (não usado aqui, referência)

%% ------------------------ 3. Carregar EoS tabulada ------------------------
% A EoS é gerada previamente pelo código da Figura 1 (eos_table.mat)
load('eos_table.mat','eos');

% Garantir monotonicidade e valores únicos para interpolação
[u_rho, i_rho] = unique(eos.rho);
u_P   = eos.P(i_rho);
[u_P2, i_P2]   = unique(eos.P);
u_rho2 = eos.rho(i_P2);

% Interpoladores rápidos (objetos griddedInterpolant)
P_of_rho = griddedInterpolant(u_rho,  u_P,   'pchip', 'nearest');  % P(rho)
rho_of_P = griddedInterpolant(u_P2,   u_rho2,'pchip', 'nearest');  % rho(P)

%% ------------------------ 4. Parâmetros numéricos -------------------------
dr    = 1e4;    % passo radial (cm) = 100 m
Psurf = 1e6;    % pressão de corte na superfície (dyn/cm^2)
r0    = 1e4;    % raio inicial pequeno (evita singularidade central)

%% ------------------------ 5. Grade de densidades centrais -----------------
rho_c = logspace(log10(rho_c_min), log10(rho_c_max), Nstars);
M = zeros(Nstars,1);   % massa final de cada estrela (g)
R = zeros(Nstars,1);   % raio final de cada estrela (cm)

%% ========================= 6. Loop principal =============================
tic;
disp('Integrando as equações de estrutura estelar (RK4)...');

for j = 1:Nstars
    % --- Condições iniciais no centro ---
    rho = rho_c(j);
    P   = P_of_rho(rho);
    r   = r0;
    m   = (4/3)*pi*r^3*rho;   % massa central aproximada

    % --- Integração radial até a superfície (P <= Psurf) ---
    while P > Psurf && isfinite(P)
        % ----- RK4 passo a passo -----
        % k1
        k1m = 4*pi*r^2*rho;
        k1P = -G*m*rho/r^2;

        % k2
        rho2 = rho_of_P( max(P + 0.5*dr*k1P, 0) );
        m2   = m + 0.5*dr*k1m;
        r2   = r + 0.5*dr;
        k2m  = 4*pi*r2^2*rho2;
        k2P  = -G*m2*rho2/r2^2;

        % k3
        rho3 = rho_of_P( max(P + 0.5*dr*k2P, 0) );
        m3   = m + 0.5*dr*k2m;
        k3m  = 4*pi*r2^2*rho3;
        k3P  = -G*m3*rho3/r2^2;

        % k4
        rho4 = rho_of_P( max(P + dr*k3P, 0) );
        m4   = m + dr*k3m;
        r4   = r + dr;
        k4m  = 4*pi*r4^2*rho4;
        k4P  = -G*m4*rho4/r4^2;

        % --- Atualização das variáveis ---
        m = m + (dr/6)*(k1m + 2*k2m + 2*k3m + k4m);
        P = P + (dr/6)*(k1P + 2*k2P + 2*k3P + k4P);
        r = r + dr;

        rho = rho_of_P( max(P, 0) );   % densidade para o próximo passo
    end

    M(j) = m;   % massa total (g)
    R(j) = r;   % raio total (cm)
end
tempo = toc;
fprintf('Integração concluída em %.2f s (%d estrelas).\n', tempo, Nstars);

%% ------------------------ 7. Converter unidades ---------------------------
Msol = M / Msun;    % massa em M_sun
Rkm  = R / 1e5;     % raio em km

%% ------------------------ 8. Salvar tabela --------------------------------
% Colunas: [ Massa(M_sun), Raio(km), Densidade central(g/cm^3) ]
seq_estrelas = [Msol, Rkm, rho_c.'];
save('sequencia_estrelas.mat','seq_estrelas');
writematrix(seq_estrelas,'sequencia_estrelas.csv');

fprintf('\nArquivos salvos:\n');
fprintf('  - sequencia_estrelas.mat\n');
fprintf('  - sequencia_estrelas.csv\n');

%% ------------------------ 9. Diagnóstico ----------------------------------
[Mmax, imax] = max(Msol);
fprintf('\nMassa máxima atingida: M = %.4f M_sun em rho_c = %.2e g/cm^3\n', ...
        Mmax, rho_c(imax));
fprintf('Limite teórico de Chandrasekhar (mu_e=2): ~1.44 M_sun\n');