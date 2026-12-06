function xy = needSite(xy, what)
% Stop with a short message when a required transmitter row is missing.
if isempty(xy)
    error("towercheck:places", "Add a %s before running this trial.", what);
end
end
