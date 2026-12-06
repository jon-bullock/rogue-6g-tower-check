function tf = hasPlaces(places)
% True when the caller passed a location table.
tf = istable(places) || isstruct(places);
end
