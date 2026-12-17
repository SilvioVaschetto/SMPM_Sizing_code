% This function defines the winding layout for FSCW (both single layer (SL)
% and Double Layer (DL).
%
% Author:       Fabio Venturini
% Date:         04/11/2026
% 
% Reference:
%       N. Bianchi, M. Dai Prè, "Use of the star of slots in designing
%       fractional-slot single-layer synchronous motors", IEE Proc.-Electr.
%       Power Appl., Vol.153, No.3, pp.459-466, May 2006.

function [layout] = StarOfSlots(Qs, p, wdg)

    m           = 3;                                                       % Number of stator phases (FIXED=3)
    slot        = 1:Qs;                                                    % Definition of the slot array
                               
    t           = gcd(Qs,p);                                               % Machine periodicity (number of ripetitions)
    n_spokes    = Qs / t;                                                  % Number of spokes
    
    % Winding feasability (the winding is feasable when there is an equal number
    % of spokes per phase

    if rem(Qs,m*t) == 1                                                    % If the remainder after division is == 1                
        % The winding is NOT feasable
        h=errordlg('Unbalanced winding. The winding is NOT feasable!');
    else
        % The winding is  feasable
    end

    alpha_s     = 2 * pi / Qs * p;                                         % Slot angle (electrical radians)
    alpha_ph    = 2 * pi / (Qs / t);                                       % Angle between the spokes of two consecutive slots

    sector_ang  = pi / m;                                                  % Angular sector for the identification of spokes belonging to the same phase (rad)

    slot_shift  = 0;                                                       % Rotational shift of the first spoke   
        
    spoke_angles = wrapTo2Pi(alpha_s.*slot - alpha_s - slot_shift);        % Spoke angles wrapped to 2Pi

%--------------------------------------------------------------------------
% WINDING LAYOUT CALCULATION (U, V, W)
%--------------------------------------------------------------------------
phase_shifts = [0, 2*pi/3, -2*pi/3];                                       % Phase shits for U, V, W
phase_names  = {'U', 'V', 'W'};                                            % Phase names 

    for k = 1:3
        % Identificaton of the positive and negative spokes within the
        % angular sector (sector_ang) -> positive and negative spokes 
        % belonging to the same phase 

        [pos, neg] = PhaseSpokes(phase_shifts(k), spoke_angles, sector_ang);
    
        % Phase array initialization 
        phase_array = zeros(1, Qs+1); 
    
        switch wdg.Layers
            case 'DL'
                phase_array(pos)   = phase_array(pos) + 0.5;               % Positive conductors per slots               (p.u.)      
                phase_array(pos+1) = phase_array(pos+1) - 0.5;             % Return of the positive conductors per slots (p.u.) 
                phase_array(neg)   = phase_array(neg) - 0.5;               % Negative conductors per slots               (p.u.)                  
                phase_array(neg+1) = phase_array(neg+1) + 0.5;             % Return of the negative conductors per slots (p.u.)  
    
            case 'SL'
                pos(mod(pos,2)==0) = [];                                   % Removal of the even phasor
                neg(mod(neg,2)==0) = [];                                   % Removal of the even phasor
                                                                           
                phase_array(pos) = 1;                                      % Positive conductors per slots               (p.u.)   
                phase_array(pos+1) = -1;                                   % Return of the positive conductors per slots (p.u.) 
                phase_array(neg) = -1;                                     % Negative conductors per slots               (p.u.)   
                phase_array(neg+1) = 1;                                    % Return of the negative conductors per slots (p.u.) 
        end
    
        % If last element in slot > Qs shift it to the first slot and
        % resize the phase vector to Qs
        if length(phase_array) > Qs       
            phase_array(1) = phase_array(1) + phase_array(Qs+1);
            phase_array = phase_array(1:Qs);
        end
        if length(phase_array) < Qs       
            phase_array(end+1:Qs) = 0;
        end
    
        % Saving the layout structure
        layout.(phase_names{k}) = phase_array;
    end


end

function [pos,neg]=PhaseSpokes(phase_shift,spoke_angles,sector_ang)
        % This function identifies which phasors are within the sector angle (both
        % positive and negative)
        pos = find(-sector_ang/2+phase_shift <= wrapToPi(spoke_angles) &  wrapToPi(spoke_angles) <= sector_ang/2+phase_shift);          % Positive phasor spokes  
        neg = find(-sector_ang/2+pi+phase_shift <= spoke_angles & spoke_angles <= sector_ang/2+pi+phase_shift);                         % Negative phasor spokes  
end