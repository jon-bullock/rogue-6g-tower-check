function phones = drawPhones(n, legitPos)
% Draw n phones inside the map window, each at least 80 m from the tower.
% The caller chooses the random seed before this function runs.
phones = zeros(n, 2);
for k = 1:n
    placed = false;
    while ~placed
        candidate = round([-700 + 1500 * rand, -600 + 1500 * rand]);
        if norm(candidate - legitPos) >= 80
            phones(k, :) = candidate;
            placed = true;
        end
    end
end
end
