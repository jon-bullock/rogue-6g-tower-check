function [pos, height] = enrollmentObservers(observers)
% East-north sites and heights for enrollment.
% An empty argument keeps the three saved observers on the ground.
% A location table uses the rows marked Observer.
if nargin < 1 || isempty(observers)
    C = towercheck.constants();
    pos = C.observerPos;
    height = zeros(size(pos, 1), 1);
    return
end
if isnumeric(observers)
    pos = double(observers(:, 1:2));
    if size(observers, 2) >= 3
        height = double(observers(:, 3));
    else
        height = zeros(size(pos, 1), 1);
    end
else
    T = towercheck.normalizePlaces(observers);
    keep = string(T.Role) == "Observer";
    if ~any(keep)
        error("towercheck:places", "Add an observer before rebuilding the autoencoder.");
    end
    pos = [double(T.East(keep)), double(T.North(keep))];
    height = double(T.Height(keep));
end
if size(pos, 1) < 3
    error("towercheck:places", "Enrollment needs at least three observers.");
end
if any(~isfinite(pos(:)))
    error("towercheck:places", "Each observer needs a finite east and north.");
end
if any(~isfinite(height) | height < 0)
    error("towercheck:places", "Each observer height must be zero or greater.");
end
height = height(:);
end
