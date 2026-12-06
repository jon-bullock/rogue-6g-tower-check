function step = progressStep(step, total, message)
% Advance the trial popup by one scored row.
% A script that never opened a popup keeps this silent.
step = step + 1;
if isempty(total) || ~isscalar(total) || ~isfinite(total) || total < 1
    fraction = [];
    total = step;
else
    fraction = step / total;
end
towercheck.progressNote(string(message) + " " + step + " of " + total + ".", fraction);
end
