function h = columnHeight(P, fieldName, n, fallback)
% Height column for n sites. Without a table column, every site uses fallback.
if isstruct(P) && isfield(P, fieldName) && ~isempty(P.(fieldName))
    h = P.(fieldName)(:);
    if numel(h) ~= n
        error("towercheck:places", "The location table has %d heights for %d sites.", numel(h), n);
    end
    return
end
h = repmat(towercheck.parseHeight(fallback), n, 1);
end
