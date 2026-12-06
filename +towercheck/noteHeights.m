function noteHeights(towerHeight, phoneHeight)
% One line when either end is above the ground.
if towerHeight == 0 && phoneHeight == 0
    return
end
fprintf("Heights: tower %.4g m, phone %.4g m.\n", towerHeight, phoneHeight);
end
