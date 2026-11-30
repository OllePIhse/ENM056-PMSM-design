%% ENM056 : Machine Design Assignment - PMSM for automotive traction (Group 10)
% **************************************************************************
% This is a template file to help the students start with machine design 
% assignment in ENM 056.
% Uncomment the code one section at a time and fill in the relevant details.
% In order to run the code section by section, use "Run Section" option in
% MATLAB or press Ctrl + Enter.
% How to enable code folding to work with long piece of code
% Home -> Preference -> Editor/Debugger -> Code Folding -> Enable if/else blocks and Sections
% How to enable Datatips to view the variable values directly on code
% instead of workspace
% Home -> Preference -> Editor/Debugger -> Display -> Enable datatips in edit mode
% Note: Please be careful when changing variable names in the template
% file. Also, the students may still need to write some sections by
% themselves.
% **************************************************************************

clear
close all
clc

%% Parameters of the reference machine
% Please fill the parameters of the machine below in SI units

mm = 1e-3;                      % mm to SI unit
OD_stator = 184 * mm;           % Outer diameter of stator 
ID_stator = 130 * mm;           % Inner diameter of stator
OD_rotor = 128 * mm;            % Outer diameter of rotor
ID_rotor = 60 * mm;             % Inner diameter of rotor
Hs0 = 0.5 * mm;                 % Slot opening height
Hs1 = 0.5 * mm;                 % Slot wedge height
Hs2 = 14 * mm;                  % Slot body height
w_tooth = 4.4 * mm;             % Tooth width
Rs = 0.5 * mm;                  % Slot bottom radius fillet
Bs0 = 2 * mm;                   % Slot opening
N_pole = 8 ;                    % Number of poles
N_slot = 48 ;                   % Number of slots
N_parallel = 1;                 % Number of parallel branch
r = 2 ;                         % Number of winding layers
y = 5 ;                         % Coil pitch
d_strand = 0.813 * mm;          % Wire diameter
f_Cu_max = 0.45 ;               % Maximum Cu-fill factor
mu_0 = 4 * pi * 1e-7;           % Magnetic permeability of vacuum [H/m]
rho_Cu = 1.72e-8;               % Resistivity of Cu [ohm/m]
t_mag = (((pi^2*OD_rotor)/24)- (40 * mm))/2 ;               % Thickness of magnet, With help of appendix 2 and formula (4.28, Page 59) we can assume a value for t_mag
w_mag = 17 * mm;                % Width of magnet, uncomment when necessary. Assumed value
L_stack = 100 * mm;             % Stack length
V_DC = 650;                     % DC link voltage [V]
omega = 6000;                   % Rotor Speed [RPM]


%% Load line

% Start by assuming an air-gap flux density [T]
 B_gap = 0.01: 0.001: 1;

% The effective air-gap cross section perpendicular to flux crossing the air-gap [sq.m]
 A_gap = pi*(ID_stator+OD_rotor)*L_stack/32;   % Page.59 in course book, Formula: (4.26)

% Flux in the air-gap [Wb] 
 Phi_gap = B_gap.*A_gap;                        % Page.59 in course book, Formula: (4.30)

% Cross-section of flux path in stator tooth. Assuming that the flux passes through 2.5 stator teeth [sq.m]

 A_tooth = 2.5*w_tooth*L_stack;                 % Page.57 in course book, Formula: (4.19)

% Cross-section of stator yoke perpendicular to flux [sq.m]

d_sy1 = ID_stator+2*(Hs0+Hs1+Hs2+Rs);           % Page.57 in course book, Formula: (4.21)
d_sy2 = OD_stator;                              % Page.57 in course book, Formula: (4.22)
d_sym = (d_sy1 + d_sy2)/2;                      % Page.58 in course book, Formula: (4:24)
A_yoke = ((d_sy2-d_sy1)*L_stack)/2;             % Page.58 in course book, Formula: (4.23)
 
% Cross section of flux path in rotor assuming that the flux is concentrated in a tube with width equal to magnet width [sq.m]

A_rotor = w_mag*L_stack;                        % Page.59 in course book, Formula: (4.27)
                                                % Since Appendix 2 in the assignment mentions the total cross sectional of flux path in rotor yoke is around 2000 mm^2 we assume w_mag to be around 20mm as we have L_stack as 1000mm

% Output cross sections of different parts
disp('Cross-section of different parts')
fprintf('Air-gap cross-section = % .2f [mm^2] \n',A_gap * 1e6)
fprintf('Stator tooth cross-section = % .2f [mm^2] \n',A_tooth * 1e6)
fprintf('Stator yoke cross-section = % .2f [mm^2] \n',A_yoke * 1e6)
fprintf('Rotor cross-section = % .2f [mm^2] \n \n',A_rotor * 1e6)
 
% Flux densities in different parts of the machine [T], Page.59 in the course book, formulas (4.31)-(4.33)
B_tooth = Phi_gap./A_tooth;         % Flux density in stator tooth
B_yoke =  Phi_gap./A_yoke;          % Flux density in stator yoke 
B_rotor = Phi_gap./A_rotor;         % Flux density in rotor 
 
index = B_gap == 0.7;
 
% Output corresponding flux densities when air gap flux density is 0.7 [T]
fprintf('Flux densities in the different part of the machine when air-gap flux density is % .2f [T]\n', B_gap(index))
fprintf('Stator tooth flux density = % .2f [T] \n',B_tooth(index))
fprintf('Stator yoke flux density = % .2f [T] \n',B_yoke(index))
fprintf('Rotor yoke flux density = % .2f [T] \n \n',B_rotor(index))

% Import the B-H curve of the M235-50A steel from a TAB file
BH_data = importdata('SURA M250-35A - BH Curve @ 50 Hz.tab'); % import data
H_data = BH_data(:,1);           % copy (Row All , Column One) as H
B_data = BH_data(:,2);           % copy (Row All , Column Two) as B

% Calculated magnetic field intensity [A/m]
%Interpolation. Page 59, Formula: (4.34)
method   = 'linear';                                            % 'linear' or 'spline' can be selected as interpolation method
H_stator_tooth = interp1(B_data,H_data,B_tooth,method);         % Interpolate stator tooth flux density, B_tooth to calculate corresponding H_tooth
H_stator_yoke = interp1(B_data,H_data,B_yoke,method);           % Interpolate stator yoke flux density, B_yoke to calculate corresponding H_yoke
H_rotor = interp1(B_data,H_data,B_rotor,method);                % Interpolate rotor flux density, B_rotor to calculate corresponding H_rotor
H_gap = B_gap./mu_0;                                            % Calculate magnetic field intensity in the air-gap. Note: Air-gap does not contain iron. Page 59, Formula (4.34)

% Output magnetic field intensities when the air gap flux density is 0.7 T
fprintf('Magnetic field intensities in the different part of the machine when air-gap flux density is % .2f [T] \n', B_gap(index))
fprintf('Stator tooth Magnetic field intensity = % .2f [A/m] \n',H_stator_tooth(index))
fprintf('Stator yoke Magnetic field intensity = % .2f [A/m] \n',H_stator_yoke(index))
fprintf('Rotor Magnetic field intensity = % .2f [A/m] \n ',H_rotor(index))
fprintf('Air-gap Magnetic field intensity = % .2f [A/m] \n \n',H_gap(index))

% Length of flux path [m]
l_stator_tooth = Hs0 + Hs1 + Hs2 + Rs;                  % Length of flux path in stator tooth. Page 57, Formula: (4.20)
l_stator_yoke = ((pi.*d_sym)./12)+((d_sy2-d_sy1)./2);   % Length of flux path in stator yoke. Page 58, Formula: (4.25)
l_rotor = ((pi.^2.*OD_rotor)./24) - 2.*t_mag;           % Length of flux path in rotor. Page 59, Formula: (4.28)
l_gap = (ID_stator-OD_rotor)./2;                        % Length of flux path in air-gap. Per the assignment 
 
% Output length of flux path in different parts of the machine
disp('Length of flux path in different parts of the machine')
fprintf('Length of flux path in stator tooth = % .2f [mm] \n',l_stator_tooth * 1e3)
fprintf('Length of flux path in stator yoke = % .2f [mm] \n',l_stator_yoke * 1e3)
fprintf('Length of flux path in rotor = % .2f [mm] \n',l_rotor * 1e3)
fprintf('Length of flux path in air-gap = % .2f [mm] \n \n',l_gap * 1e3)
 
% MMF drop in different parts [Aturn] 
MMF_stator_tooth = H_stator_tooth*l_stator_tooth;       % MMF drop in stator tooth
MMF_stator_yoke = H_stator_yoke*l_stator_yoke;          % MMF drop in stator yoke
MMF_rotor = H_rotor*l_rotor;                            % MMF drop in rotor
MMF_gap = H_gap*l_gap;                                  % MMF drop in air-gap
 
% MMF drop in different parts when the air gap flux density is 0.7T 
fprintf('MMF drop in different parts of the machine when air-gap flux density is % .2f [T] \n', B_gap(index))
fprintf('MMF drop in stator tooth = % .2f [A-turn] \n',MMF_stator_tooth(index))
fprintf('MMF drop in stator yoke = % .2f [A-turn] \n',MMF_stator_yoke(index))
fprintf('MMF drop in rotor = % .2f [A-turn] \n',MMF_rotor(index))
fprintf('MMF drop in air-gap = % .2f [A-turn] \n\n',MMF_gap(index))
 
% Total MMF drop    
MMF_total = 2*MMF_gap(index) + MMF_rotor(index) + MMF_stator_yoke(index) + 2*MMF_stator_tooth(index);
    
% MMF drop in iron and air-part
MMF_iron = MMF_rotor(index) + MMF_stator_yoke(index) + 2*MMF_stator_tooth(index);           % MMF drop in the iron parts
MMF_air = 2*MMF_gap(index);                                                                 % MMF drop in air-gap
 
MMF_total_vec = MMF_gap + MMF_rotor + MMF_stator_yoke + MMF_stator_tooth;  % vektor
MMF_air_vec   = MMF_gap;                                                   % vektor
MMF_iron_vec  = MMF_stator_yoke + MMF_stator_tooth + MMF_rotor;            % vektor

% Plot load line
figure(1); clf;

subplot(1,2,1);
plot(MMF_total_vec, Phi_gap*1e3, 'LineWidth', 2);
xlabel('Total MMF drop [A-turn]');
ylabel('Flux in air-gap [mWb]');
legend('Load line');
grid on;

subplot(1,2,2);
hold on;
plot(MMF_iron_vec, Phi_gap*1e3, 'LineWidth', 2);
plot(MMF_air_vec,  Phi_gap*1e3, 'LineWidth', 2);
xlabel('MMF drop [A-turn]');
ylabel('Flux in air-gap [mWb]');
legend('MMF drop in iron','MMF drop in air');
grid on;

%% Source Line
 
B_mag = [0; 0.5912; 1.1824];        % [T]   Appendix 1 NdFeB table
H_mag = [-902285; -451142; 0]; 
 
MMF_mag = 2*H_mag * t_mag;       %
Phi_mag = B_mag * A_rotor;  
 
%Magnet characteristic
figure(2)
clf
plot(MMF_mag,Phi_mag * 1e3, 'LineWidth', 2)
xlim([min(MMF_mag) 0])
xlabel('MMF produced by magnet [A-turn]')
ylabel('Flux due to magnet [mWb]')
legend('Demagnetization characteristic')
grid on
 
%Plot load line and sorce line together
figure(3)
clf
plot(MMF_mag,Phi_mag * 1e3, 'LineWidth', 2)
hold on
plot(-MMF_total_vec,Phi_gap * 1e3, 'LineWidth', 2)
hold off
xlim([min(MMF_mag) 0])
xlabel('MMF [A-turn]')
ylabel('Flux [mWb]')
legend('Demagnetization characteristic' , 'Load line')
grid on
 
% Plot the B-H curve of the core material
% figure(4)
figure(4); clf; hold on
plot(B_data, H_data, 'LineWidth', 2)                          % core BH
plot(B_tooth, H_stator_tooth, 'o', 'MarkerSize', 8, 'LineWidth', 2)  % tooth point
plot(B_yoke , H_stator_yoke , 's', 'MarkerSize', 8, 'LineWidth', 2)  % yoke point
% Optional “saturation” marker at ~B=2.0 T, H=0.5*1e5 
plot(2.0, 0.5e5, 'x', 'MarkerSize', 10, 'LineWidth', 2)       % reference mark
xlabel('B [T]'); ylabel('H [A/m]');
legend('Core BH', 'Tooth @ no-load', 'Yoke @ no-load', 'Sat. ref.', 'Location','northwest');
grid on; title('Figure 3: B–H curve with no-load points')
%% Find the intersection
% To avoid extrapolation of data, we can limit the x-axis of the load line to maximum MMF that can be produced by magnet
index = MMF_total_vec < max(abs(MMF_mag));
MMF_total_con = MMF_total_vec(index);
Phi_gap_con   = Phi_gap(index);

% Interpolate PM flux on the same |F| axis (no extra plotting)
Phi_mag_interp = interp1(abs(MMF_mag), Phi_mag, MMF_total_con, method);

[value, index] = min(abs(Phi_mag_interp - Phi_gap_con)); % Find where |Phi_mag - Phi_load| is minimized
 
Phi_gap_no_load = Phi_gap_con(index);          % Flux at the noload operating point
 % Corresponding flux densities
B_gap_no_load = Phi_gap_no_load / A_gap;       % Flux density in airgap
B_tooth_no_load = Phi_gap_no_load / A_tooth;     % Flux density in stator tooth
B_yoke_no_load = Phi_gap_no_load / A_yoke;      % Flux density in stator yoke
B_rotor_no_load =  Phi_gap_no_load / A_rotor % Flux density in rotor
 
fprintf('Open cicruit MMF = % .2f [A] \n',min(MMF_mag))
fprintf('Short circuit flux = % .2f [mWb] \n',max(Phi_mag)*1e3)
fprintf('Magnet thickness = % .2f [mm] \n',t_mag * 1e3)
fprintf('Magnet width = % .2f [mm] \n',w_mag * 1e3)
fprintf('No load flux in the air-gap = % .5f [Wb] \n',Phi_gap_no_load)
fprintf('No load flux density in the air-gap = % .2f [T] \n',B_gap_no_load)
fprintf('No load flux density in stator tooth = % .2f [T] \n',B_tooth_no_load)
fprintf('No load flux density in stator yoke = % .2f [T] \n\n',B_yoke_no_load)
fprintf('No load flux density in rotor = % .2f [T] \n\n',B_rotor_no_load)

%% Perform sensitivity analysis
%  analysis 0: Do nothing
%  analysis 1: Change in magnet thickness
%  analysis 2: Change in magnet width

analysis = 1;   % 0=nothing, 1=thickness (Fig.5), 2=width (Fig.6)

switch analysis
    case 0
        % DO NOTHING

    case 1
        % Change in magnet thickness (±10%)
        t_mag_1 = t_mag * 1.10;                 % +10%
        t_mag_2 = t_mag * 0.90;                 % -10%
        MMF_mag_1 = 2 * H_mag * t_mag_1;        % F_PM = 2*H*t
        MMF_mag_2 = 2 * H_mag * t_mag_2;

        figure(5); clf; hold on
        plot(MMF_mag,   Phi_mag * 1e3, 'LineWidth', 2)      % nominal
        plot(MMF_mag_1, Phi_mag * 1e3, 'LineWidth', 2)      % same Phi, different F
        plot(MMF_mag_2, Phi_mag * 1e3, 'LineWidth', 2)
        plot(-MMF_total_vec, Phi_gap * 1e3, 'LineWidth', 2) % <-- fix: 
        hold off; grid on
        xlim([min([MMF_mag_1; MMF_mag_2]) 0])
        xlabel('MMF [A-turn]'); ylabel('Flux [mWb]');
        legend({sprintf('Magnet thickness %.1f mm', t_mag*1e3), ...
                sprintf('+10%% thickness %.1f mm', t_mag_1*1e3), ...
                sprintf('-10%% thickness %.1f mm', t_mag_2*1e3), ...
                'Load line'}, 'Location','best')

    case 2
        % Change in magnet width (±10%)
        w_mag_1 = w_mag * 1.10;                 % +10%
        w_mag_2 = w_mag * 0.90;                 % -10%

        % Phi_PM = B_mag * (w_mag' * L_stack)  (Phi = B*A)
        Phi_mag_1 = B_mag * (w_mag_1 * L_stack);
        Phi_mag_2 = B_mag * (w_mag_2 * L_stack);

        figure(6); clf; hold on
        plot(MMF_mag, Phi_mag   * 1e3, 'LineWidth', 2)      % nominal
        plot(MMF_mag, Phi_mag_1 * 1e3, 'LineWidth', 2)      % vertical scaling
        plot(MMF_mag, Phi_mag_2 * 1e3, 'LineWidth', 2)
        plot(-MMF_total_vec, Phi_gap * 1e3, 'LineWidth', 2)
        hold off; grid on
        xlim([min(MMF_mag) 0])
        xlabel('MMF [A-turn]'); ylabel('Flux [mWb]');
        legend({sprintf('Nominal width %.1f mm', w_mag*1e3), 
                sprintf('+10%% width %.1f mm', w_mag_1*1e3), 
                sprintf('-10%% width %.1f mm', w_mag_2*1e3), 
                'Load line'}, 'Location','best')
end


%% Stator winding design 

m = 3;                              %Number of phases
p = N_pole/2;                       %Pole Pair

% Number of coils per phase under each pole pair
q = N_slot/(2*p*m);                 %Equation from Tutorial 3, Question 2.1

disp('The number of coils per phase under each pole pair is') 
disp(q); 

% Slot angle in mechanical and electrical degrees
alpha_electrical = 360/(2*m*q);     %Degrees    Equation(3.15) in textbook
alpha_mechanical = 360/N_slot;      %Degrees    Equation from Tutorial 3, Question 2.1

disp('The electrical angle is') 
disp(alpha_electrical); 
disp('The mechanical angle is') 
disp(alpha_mechanical); 

%Winding Factor
k_w = sind(q*alpha_electrical/2)/(q*sind(alpha_electrical/2));    %Tutorial 3, Question 1.2
%Rotor speed in radians per second
omega_r = omega*(2*pi/60);
% Number of turns per coil. Use floor to get integer value.
N_turn = floor(V_DC./((sqrt(3)*p*omega_r)*(Phi_gap_no_load*q*k_w*(r*p./N_parallel))));
  
% Slot area
Bs1 = (pi*(ID_stator+(2*(Hs0+Hs1)))/N_slot) - w_tooth;            %Equation from Tutorial 3, Question 2.5
Bs2 = (pi*(ID_stator+(2*(Hs0+Hs1+Hs2)))/N_slot) - w_tooth;        %Equation from Tutorial 3, Question 2.5
    
A_slot = (((Bs1+Bs2)/2)*Hs2) + ((Bs2-2*Rs)*Rs) + ((pi/2)*Rs^2);   %meter^s  Slot area equation (4.43)

% Number of strands per turn. Use floor to get integer value.
k_fill = 0.39;
N_strand = floor(((A_slot*k_fill)./(r*N_turn))/((pi/4)*d_strand^2)); 
 
% Tooth area
w_tooth_remainder = (Bs1-Bs0)/2;                                        %This is the width of the thicker part of the tooth
remainder_area = 2*Hs0*w_tooth_remainder + (2*Hs1*w_tooth_remainder)/2; %This is the area of the thicker part of the tooth
A_tooth_axial = Hs2*w_tooth + remainder_area;                           %Total tooth area         

% Fill factor
f_Cu = (((pi/4)*d_strand^2).*N_strand.*N_turn*r)/A_slot;

% Induced voltage 
syms E
E_phase = 2*E*(1+cosd(alpha_electrical));        % From course book page 37, Eq (3.33)

fprintf('Induced voltage per phase under one pole pair = %.3f*E [V]\n', double(E_phase/E));
fprintf('Tooth area = % .1f [mm^2] \n',A_tooth_axial * 1e6)
fprintf('Slot area = % .1f [mm^2] \n',A_slot * 1e6)
fprintf('Number of turns per coil = % .0f \n',N_turn)
fprintf('Number of strands per turn = % .0f \n',N_strand)
fprintf('Fill factor = % .2f \n\n',f_Cu)

%% Resistance and inductance calculation
 
% Resistance per phase [ohm]
L_coil = 2*L_stack + pi*(((Bs1+Bs2)/2)+w_tooth)*y;
Rs = ((4*rho_Cu)/(pi*d_strand^2))*((N_turn*q*r*p*L_coil)/(N_strand*N_parallel^2));      %Textbook Equation 4.42
 
% % Permeability of magnet
slope = polyfit(H_mag,B_mag,1);                                                         %Textbook Equation 2.9
mu_mag = slope(1);               
 
% % Relative permeability of magnet
mu_r_mag = mu_mag/mu_0; 
 
% Magnet reluctance                                         
Re_mag = (max(abs(H_mag))*t_mag)/(max(abs(B_mag))*w_mag*L_stack);                       % Equation Tutorial 1.2

% d- and q- axis reluctance
Rq = (MMF_total_con(index))/Phi_gap_no_load;
Rd = Rq + 2*Re_mag;

% d- and q- axis inductance
Nd = N_turn*k_w*q*r;
Nq = Nd;
Ld = (Nd^2/Rd)*(p/N_parallel^2);
Lq = (Nq^2/Rq)*(p/N_parallel^2);
 
fprintf('Resistance per phase = % .1f [mOhm] \n',Rs*1e3)
fprintf('Relative permeability of magnet = % .3f \n',mu_r_mag)
fprintf('Reluctance of q-flux path = % .1f [H^-1] \n',Rq)
fprintf('Reluctance of d-flux path = % .1f [H^-1] \n',Rd)
fprintf('d-axis inductance = % .1f [mH] \n',Ld*1e3)
fprintf('q-axis inductance = % .1f [mH] \n',Lq*1e3)

%% Load calculation
 
% Maximum current calculation
J_max = 20/(mm^2);   % Maximum current density [A/m^2]
Irms = J_max*pi*(d_strand^2/4)*N_strand*N_parallel;
Isamp = sqrt(2)*Irms;   % Maximum current of the machine [A]  Tutorial 6.1
 
% d- and q- currents calculation
Id = Isamp*cosd(90) ;      % d-axis current [A] Tutorial 6.1
Iq = Isamp*sind(90);       % q-axis current [A] Tutorial 6.1
 
% d- and q- flux linkage calculation
Psid = Phi_gap_no_load*N_turn*q*k_w*r*p/N_parallel;    % d-axis flux linkage [Wb] Tutorial 4.3, Tutorial 4.5
Psiq = Lq*Iq;                                          % q-axis flux linkage [Wb] Tutorial 4.5
 
% Electromagnetic torque calculation
Te = (3/2)*p*(Psid*Iq - Psiq*Id);             % Electromagnetic torque [Nm]
 
% Terminal voltage calculation
Ud = Rs*Id - (omega/2)*(2*pi/60)*p*Psiq;      % d-axis voltage [V] Tutorial 6.4
Uq = Rs*Iq + (omega/2)*(2*pi/60)*p*Psid;      % q-axis voltage [V] Tutorial 6.4
Uamp = sqrt(Ud^2 + Uq^2);                     % Voltage amplitude [V]
 
% Electrical frequency calculation
f = ((omega/2)/60)*p;                         % Electrical frequency [Hz]
 
% Cu losses calculation
Pcu = 3*((Isamp/sqrt(2))^2)*Rs;               % CU losses [W] Tutorial 6.6
 
% Iron losses calculation
Kh = 219.3 ;      % Hysteresis coefficient [W/m^3]
Kc = 0.3446;      % Eddy current coefficient [W/m^3]
Pfe_teeth = (Kh*(B_tooth_no_load^2)*f + Kc*(B_tooth_no_load^2)*f^2)*48*A_tooth_axial*L_stack;
A_yoke_axial = pi*(OD_stator^2 - ID_stator^2)/4;
Pfe_yoke = (Kh*(B_yoke_no_load^2)*f + Kc*(B_yoke_no_load^2)*f^2)*L_stack*A_yoke_axial;
Pfe = Pfe_teeth + Pfe_yoke;     % Iron losses [W] Tutorial 6.7
 
% Electromagnetic power is same as shaft power by nelecting mechanical losses
Pe = Te*omega_r/2;      % Shaft power [W] Power = Torque * Angular frequnecy

% Input power calculation
Pi = Pe + Pcu + Pfe;      % Input power [W] Tutorial 6.8
 
% Efficiency calculation 
eff = Pe/Pi;     % Efficiency Tutorial 6.8
 
% Power factor calculation
S = 3*(Uamp./sqrt(2))*Irms;       % Apparent power [W] Tutorial 6.8
PF = Pi/S;                       % Power factor Tutorial 6.8
 
% Output values
fprintf('Maximum current % .2f [A] \n', Isamp)
fprintf('D-axis current % .2f [A] \n', Id)
fprintf('Q-axis current % .2f [A] \n', Iq)
fprintf('D-axis flux linkage % .2f [Wb] \n', Psid)
fprintf('Q-axis flux linkage % .2f [Wb] \n', Psiq)
fprintf('Electromagnetic torque % .2f [Nm] \n', Te)
fprintf('Amplitude of terminal voltage % .2f [V] \n', Uamp)
fprintf('Electrical frequency % .2f [Hz] \n', f)
fprintf('Cu loss % .2f [W] \n', Pcu)
fprintf('Iron loss % .2f [W] \n', Pfe)
fprintf('Shaft power % .2f [W] \n', Pe)
fprintf('Input power % .2f [W] \n', Pi)
fprintf('Efficiency % .4f \n', eff )
fprintf('Power factor % .2f \n\n', PF)

%% Current angle sweep
Angle_deg = 0:10:180;   % Sweep from 0 to 180 degrees
Te_array = zeros(size(Angle_deg));
Uamp_array = zeros(size(Angle_deg));

for i = 1:length(Angle_deg)
    theta = deg2rad(Angle_deg(i));
    Id = Isamp * cos(theta);   % D-axis current
    Iq = Isamp * sin(theta);   % Q-axis current

    % Flux linkage
    Psid = Phi_gap_no_load * N_turn * q * k_w * r * p / N_parallel;
    Psiq = Lq * Iq;

    % Electromagnetic torque
    Te_array(i) = (3/2)*p*(Psid*Iq - Psiq*Id);

    % Terminal voltages
    Ud = Rs * Id - omega_r * p / 2 * Psiq;
    Uq = Rs * Iq + omega_r * p / 2 * Psid;
    Uamp_array(i) = sqrt(Ud^2 + Uq^2);   % Voltage magnitude
end

% Plot Torque vs Current Angle
figure;
yyaxis left
plot(Angle_deg, Te_array, 'b-', 'LineWidth', 2);
ylabel('Torque [Nm]');
ylim([0 max(Te_array)*1.1]);

yyaxis right
plot(Angle_deg, Uamp_array, 'r-', 'LineWidth', 2);
ylabel('Terminal Voltage [V]');
ylim([0 max(Uamp_array)*1.1]);

xlabel('Current Angle [deg]');
title('Torque and Terminal Voltage vs Current Angle');
legend('Torque', 'Terminal Voltage', 'Location', 'best');
grid on;

% Find optimal angle under MTPA and voltage constraint
voltage_limit = V_DC;  % Use DC link voltage as limit
valid_idx = find(Uamp_array <= voltage_limit);
[max_torque, opt_idx] = max(Te_array(valid_idx));
opt_angle = Angle_deg(valid_idx(opt_idx));

fprintf('Optimal current angle from MTPA strategy = %.1f deg\n', opt_angle);
fprintf('Corresponding torque = %.2f Nm\n', max_torque);
fprintf('Corresponding terminal voltage = %.2f V\n', Uamp_array(valid_idx(opt_idx)));

% Recalculate Q2–Q8 using optimal current angle 

theta_opt = deg2rad(opt_angle);

% Id and Iq at optimal angle
Id_opt = Isamp * cos(theta_opt);
Iq_opt = Isamp * sin(theta_opt);

% Flux linkages at optimal load
Psid_opt = Phi_gap_no_load * N_turn * q * k_w * r * p / N_parallel;
Psiq_opt = Lq * Iq_opt;

% Electromagnetic torque
Te_opt = (3/2)*p*(Psid_opt*Iq_opt - Psiq_opt*Id_opt);

% Terminal voltages
Ud_opt = Rs * Id_opt - omega_r * p / 2 * Psiq_opt;
Uq_opt = Rs * Iq_opt + omega_r * p / 2 * Psid_opt;
Uamp_opt = sqrt(Ud_opt^2 + Uq_opt^2);

% Electrical frequency
f_opt = ((omega/2)/60)*p;

% Copper losses
Pcu_opt = 3*((Isamp/sqrt(2))^2)*Rs;

% Iron losses using no-load flux density
Pfe_teeth_opt = (Kh*(B_tooth_no_load^2)*f_opt + Kc*(B_tooth_no_load^2)*f_opt^2)*48*A_tooth_axial*L_stack;
A_yoke_axial = pi*(OD_stator^2 - ID_stator^2)/4;
Pfe_yoke_opt = (Kh*(B_yoke_no_load^2)*f_opt + Kc*(B_yoke_no_load^2)*f_opt^2)*L_stack*A_yoke_axial;
Pfe_opt = Pfe_teeth_opt + Pfe_yoke_opt;

% Shaft power
Pe_opt = Te_opt * omega_r / 2;

% Input power
Pi_opt = Pe_opt + Pcu_opt + Pfe_opt;

% Efficiency
eff_opt = Pe_opt / Pi_opt;

% Power factor
S_opt = 3*(Uamp_opt / sqrt(2)) * Irms;
PF_opt = Pi_opt / S_opt;

% --- Output ---
fprintf('\n--- MTPA Optimal Angle Results (%.1f deg) ---\n', opt_angle);
fprintf('D-axis current = %.2f [A]\n', Id_opt);
fprintf('Q-axis current = %.2f [A]\n', Iq_opt);
fprintf('D-axis flux linkage = %.4f [Wb]\n', Psid_opt);
fprintf('Q-axis flux linkage = %.4f [Wb]\n', Psiq_opt);
fprintf('Electromagnetic torque = %.2f [Nm]\n', Te_opt);
fprintf('Terminal voltage magnitude = %.2f [V]\n', Uamp_opt);
fprintf('Electrical frequency = %.2f [Hz]\n', f_opt);
fprintf('Copper loss = %.2f [W]\n', Pcu_opt);
fprintf('Iron loss = %.2f [W]\n', Pfe_opt);
fprintf('Shaft power = %.2f [W]\n', Pe_opt);
fprintf('Input power = %.2f [W]\n', Pi_opt);
fprintf('Efficiency = %.4f\n', eff_opt);
fprintf('Power factor = %.2f\n\n', PF_opt);

fprintf('--- Comparison Summary ---\n');
fprintf('Torque (90°): %.2f Nm, Torque (Optimal): %.2f Nm\n', Te, Te_opt);
fprintf('Voltage (90°): %.2f V, Voltage (Optimal): %.2f V\n', Uamp, Uamp_opt);
fprintf('Efficiency (90°): %.4f, Efficiency (Optimal): %.4f\n', eff, eff_opt);
fprintf('Power Factor (90°): %.2f, Power Factor (Optimal): %.2f\n', PF, PF_opt);