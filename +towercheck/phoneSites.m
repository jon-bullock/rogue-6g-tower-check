function [phones, legitSites, P] = phoneSites(S, places, legitWhat)
% Phones and legitimate sites from the location table.
% With no table, the legitimate site stays the enrolled tower and phones is empty.
if ~towercheck.hasPlaces(places)
    phones = zeros(0, 2);
    legitSites = S.legitPos;
    P = struct();
    return
end
P = towercheck.resolvePlaces(places);
if isempty(P.legit)
    error("towercheck:places", "Add a %s before running this trial.", legitWhat);
end
legitSites = P.legit;
phones = P.phones;
end
