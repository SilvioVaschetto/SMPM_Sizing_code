% =========================================================================
% This function defines the winding layout (wdglayout) using
% the StarOfSlots function in case of FSCW or using the DistrWdg function
%  in case of distributed windings. Given the winding layout it computes
%  the winding factor
%
% Author:       Fabio Venturini
% Date:         04/11/2026
%
% Reference:
% S. Vaschetto, "Design and development of permanent magnet synchronous
% machines shaft-line embedded in aeronautic engines," Ph.D. dissertation,
% Politecnico di Torino, Turin, Italy, 2011.
% =========================================================================

function [wdg] = Winding_factor(Qs ,p, wdg)

    if wdg.type == "Conc"
        % Fractional slot concentrated windings
        wdg.layout = StarOfSlots(Qs, p, wdg);
    else
        % Distributed winding
        wdg.layout = DistrWdg(Qs, p, wdg);
    end

    U = wdg.layout.U;                                                      % Extraction of phase U from the structure wdg
    h = 1:max(40, p);                                                      % Number of harmonic orders ( at least equal to the pole pairs )  
    theta = 2*pi*(0:Qs-1)/Qs;                                              % Mechanical angular position of each slot
    kwdg_h = abs(U*exp(1i*theta(:)*h))/sum(abs(U(:)));                     % Winding factor computation 
                   
    wdg.kwdg   = kwdg_h(p);                                                % Extraction of the fundamental winding factor 
end