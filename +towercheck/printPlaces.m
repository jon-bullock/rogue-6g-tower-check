function printPlaces(kind, phones, originalFirst, heights)
% Print the coordinate that belongs to each UE or Loc name.
% heights is optional. A zero height stays off the line.
if nargin < 4
    heights = [];
end
for u = 1:size(phones, 1)
    label = towercheck.placeLabel(kind, u, originalFirst && u == 1);
    if ~isempty(heights) && heights(u) ~= 0
        fprintf("  %s [%g,%g], height %.4g m\n", label, phones(u, 1), phones(u, 2), heights(u));
    else
        fprintf("  %s [%g,%g]\n", label, phones(u, 1), phones(u, 2));
    end
end
end
