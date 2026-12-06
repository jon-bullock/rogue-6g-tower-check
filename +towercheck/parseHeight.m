function meters = parseHeight(meters)
% A height above the ground, in meters. Zero keeps the current ground-level link.
if nargin < 1 || isempty(meters)
    meters = 0;
end
meters = double(meters);
if ~isscalar(meters) || ~isfinite(meters) || meters < 0
    error("Height must be a nonnegative number of meters.");
end
end
