function noteSiteHeights(name, sites, heights)
% Print a transmitter height when that row is above the ground.
if isempty(heights)
    return
end
for k = 1:numel(heights)
    if heights(k) ~= 0
        fprintf("%s [%g,%g], height %.4g m.\n", name, sites(k, 1), sites(k, 2), heights(k));
    end
end
end