function pos = estimatePositionTDOA(observerPos, tau, c)
% Time differences from the first observer fix the horizontal position.
% Three observers are the saved case. More observers add more differences.
if size(observerPos, 1) < 3
    error("towercheck:places", "Enrollment needs at least three observers.");
end
ref = observerPos(1, :);
tdoa = tau(2:end) - tau(1);
others = observerPos(2:end, :);
cost = @(p) sum((tdoa(:) - (vecnorm(p - others, 2, 2) - norm(p - ref)) / c).^2);
pos = fminsearch(cost, mean(observerPos, 1), optimset("Display", "off"));
end
