function reason = outsideScene(scene, pos, height, who)
% A sentence when this radio sits outside the scene box. Inside is an empty string.
% who is "Transmitter" or "Phone". The empty scene has no box.
reason = "";
bounds = towercheck.sceneBounds(scene);
if isempty(bounds)
    return
end
tol = 1e-3;
x = pos(1);
y = pos(2);
z = height;
inside = x >= bounds(1) - tol && x <= bounds(4) + tol ...
    && y >= bounds(2) - tol && y <= bounds(5) + tol ...
    && z >= bounds(3) - tol && z <= bounds(6) + tol;
if inside
    return
end
reason = sprintf("%s [%.4g, %.4g, %.4g] is outside the scene box x [%.4g, %.4g], y [%.4g, %.4g], z [%.4g, %.4g] m.", ...
    who, x, y, z, bounds(1), bounds(4), bounds(2), bounds(5), bounds(3), bounds(6));
end
