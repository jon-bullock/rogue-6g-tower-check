function gap = phaseGap(measured, predicted)
% A half-wavelength baseline gives the same voltage at sine +1 and sine -1.
gap = abs(angle(exp(1j * pi * (measured - predicted))) / pi);
end
