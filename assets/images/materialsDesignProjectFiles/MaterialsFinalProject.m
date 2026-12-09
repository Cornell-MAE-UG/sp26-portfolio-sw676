
clear;
clc;

%% DESIGN REQUIREMENTS

T = 600;             % Max torque (in-lbf)
a = 0.04;            % Assumed crack depth (in)

minXo = 2.0;         % Static strength SF
minXk = 2.0;         % Crack growth SF
minXs = 1.5;         % Fatigue SF
minDef = 1.0;        % Min deflection (in)

%% INPUT

% dimensions
L = 20;              % Length from drive to load (in)
h = 0.4;            % Width (in)
b = 1.4;             % Thickness (in)

I = b*h^3/12;        % Moment of inertia (in^4)

% material
material_name = '7050-T7451 aluminum';

rho = 0.101;        % Density (lb/in^3)
E = 10.5e6;         % Young's modulus (psi)
Sy = 57e3;          % Yield strength (psi)
Su = 70e3;          % Tensile strength (psi)
KIC = 21e3;         % Fracture toughness (psi*sqrt(in))
Sfatigue = 27e3;    % Fatigue strength at 10^5 cycles (psi)

cost_per_vol = 515/12^3;     % Material cost ($/in^3)

nu = 0.33;          % Poisson's ratio
recyclable = 'yes';
fresh_water_resistance = 'excellent';
machinability = 'good';

%% CALCULATIONS

% Applied force
F = T/L;
M = T;

% Load point deflection
def = F*L^3/(3*E*I);

% Maximum bending stress
sigma_max = M*(h/2)/I;

% Yield safety factor (ductile material)
SF_y = Sy/sigma_max;

% Fracture safety factor
f = 1.12;
KI = f*sigma_max*sqrt(pi*a);
SF_K = KIC/KI;

% Fatigue safety factor (fully reversed loading)
SF_f = Sfatigue/sigma_max;

% Handle volume, weight and material cost
V = L*b*h;
weight = rho*V;
material_cost = V*cost_per_vol;

% Torque wrench sensitivity
sensitivity = def/T;

%% ALLOWABLE STRESSES

sigma_allow_y = Sy/minXo;

sigma_allow_K = KIC/(minXk*f*sqrt(pi*a));

sigma_allow_f = Sfatigue/minXs;

sigma_allow = min([sigma_allow_y, ...
                   sigma_allow_K, ...
                   sigma_allow_f]);

%% DISPLAY RESULTS

fprintf('Material: %s\n', material_name);

fprintf('\n--- GEOMETRY ---\n');
fprintf('Length: %.3f in\n', L);
fprintf('Width: %.3f in\n', h);
fprintf('Thickness: %.3f in\n', b);
fprintf('Moment of inertia: %.6f in^4\n', I);

fprintf('\n--- STRESS AND DEFLECTION ---\n');
fprintf('Applied force: %.2f lbf\n', F);
fprintf('Maximum stress: %.2f ksi\n', sigma_max/1000);

fprintf('\n--- DEFLECTION ---\n');
fprintf('Minimum deflection: %.2f in\n', minDef);
fprintf('Load point deflection: %.4f in\n', def);
if def >= minDef
    fprintf('Deflection: PASS\n'); 
else
    fprintf('Deflection: FAIL\n'); 
end

fprintf('\n--- ALLOWABLE STRESSES ---\n');
fprintf('Yield allowable: %.2f ksi\n', sigma_allow_y/1000);
fprintf('Fracture allowable: %.2f ksi\n', sigma_allow_K/1000);
fprintf('Fatigue allowable: %.2f ksi\n', sigma_allow_f/1000);
fprintf('Governing allowable: %.2f ksi\n', sigma_allow/1000);

fprintf('\n--- SAFETY FACTORS ---\n');
fprintf('Yield SF: %.3f\n', SF_y);
fprintf('Fracture SF: %.3f\n', SF_K);
fprintf('Fatigue SF: %.3f\n', SF_f);

fprintf('\n--- WEIGHT ---\n');
fprintf('Weight: %.3f lb\n', weight);

fprintf('\n--- COST ---\n');
fprintf('Material cost: $%.2f\n', material_cost);

fprintf('\n--- ENVIRONMENT ---\n');
fprintf('Recyclable: %s\n', recyclable);
fprintf('Fresh water resistance: %s\n', fresh_water_resistance);
fprintf('Machinability: %s\n', machinability);

%% REQUIREMENT CHECK

fprintf('\n--- REQUIREMENT CHECK ---\n');

requirements = [minDef, minXo, minXk, minXs];
results = [def, SF_y, SF_K, SF_f];

names = {'Deflection (in)', 'Yield SF', ...
    'Fracture SF', 'Fatigue SF'};

fprintf('%-20s %10s %10s %10s\n', ...
    'Parameter', 'Actual', 'Required', 'Status');

for i = 1:length(requirements)

    if results(i) >= requirements(i)
        status = 'PASS';
    else
        status = 'FAIL';
    end

    fprintf('%-20s %10.3f %10.3f %10s\n', ...
        names{i}, results(i), requirements(i), status);

end
%% OVERALL DESIGN CHECK

if all(results >= requirements)

    fprintf('\nDESIGN MEETS ALL ANALYTICAL REQUIREMENTS.\n');

else

    fprintf('\nDESIGN DOES NOT MEET ALL REQUIREMENTS.\n');

end