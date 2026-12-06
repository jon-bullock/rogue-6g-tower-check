function sample = geomTrainSample(count, rogues)
% The training sample for the geometric tower network.
% count is the number of open-air phones. rogues is the number of street masts trained.
% One same-height neighbor is added to that fit. One more rogue is drawn and left out.
if ~isscalar(count) || ~isfinite(count) || count < 5 || count ~= round(count)
    error("towercheck:geom", "UE count needs to be a whole number of at least 5.");
end
if ~isscalar(rogues) || ~isfinite(rogues) || rogues < 16 || rogues ~= round(rogues)
    error("towercheck:geom", "Rogue towers need to be a whole number of at least 16. One more tower is left out of the fit.");
end
sample.count = round(count);
sample.rogues = round(rogues);
sample.phoneH = 1.5;
sample.phoneSeed = 22;
sample.rogueSeed = 97;
end
