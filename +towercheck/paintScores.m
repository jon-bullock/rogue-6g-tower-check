function paintScores(uit, resultTable)
% Color each scored check. Green passed. Red failed. A missing arrival stays plain.
removeStyle(uit);
if isempty(resultTable) || ~istable(resultTable) || height(resultTable) == 0
    return
end
if ~ismember("Check", resultTable.Properties.VariableNames)
    return
end
passStyle = uistyle(BackgroundColor=[0.70 0.86 0.70], FontColor=[0 0 0]);
failStyle = uistyle(BackgroundColor=[0.94 0.73 0.73], FontColor=[0 0 0]);
check = string(resultTable.Check);
scored = check ~= "Not scored";
aeFail = contains(lower(check), "autoencoder");
pathFail = contains(lower(check), "path") | contains(check, "Bearing network");
paintCells(uit, passStyle, find(scored & ~aeFail), 2);
paintCells(uit, failStyle, find(aeFail), 2);
paintCells(uit, passStyle, find(scored & ~pathFail), 3);
paintCells(uit, failStyle, find(pathFail), 3);
paintCells(uit, passStyle, find(check == "Accepted"), 4);
paintCells(uit, failStyle, find(scored & check ~= "Accepted"), 4);
end

function paintCells(uit, style, rows, column)
if isempty(rows)
    return
end
target = [rows(:), repmat(column, numel(rows), 1)];
addStyle(uit, style, "cell", target);
end
