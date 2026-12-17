% This function defines the winding layout for conventional
% distributed windings (both single layer (SL) and Double Layer (DL).
%
% Author:       Fabio Venturini
% Date:         05/11/2026

function [layout] = DistrWdg(Qs, p, wdg)

    m                = 3;                             % Number of phases (fixed to 3)     
    q                = Qs / (3 * p * 2);              % Number of slot pole phase
    t                = gcd(Qs,p);                     % Machine periodicity
    npitch           = wdg.npitch;                    % Reduced pitch as number of slots 

    U1               = zeros(1,Qs/t);                 % Phase vector initialization
    U1(1:q)          = 0.5;                           % Assign the positive phase-U belt: q consecutive slots.
    U1(m*q+1:m*q+q)  = -0.5;                          % Assign the negative phase-U belt, 180 electrical degrees apart.
                                                      % This expression assumes m = 3 phases.

    U1               = repmat(U1,[1 t]);              % Repeat the section to cover the complete stator circumference.
    U2               = circshift(U1,npitch);          % Generate the second layer by shifting the first-layer distribution.
                                                      % npitch is the coil-pitch reduction expressed in slot pitches.
    
    U                = U1 + U2;                       % Combine the two layers to obtain the phase-U slot distribution.                         
    layout.U         = U;                             
    layout.V         = circshift(U,2*q);              % Obtain phase V by shifting phase U by 120 electrical degrees.
    layout.W         = circshift(U,4*q);              % Obtain phase W by shifting phase U by 240 electrical degrees.
    
end