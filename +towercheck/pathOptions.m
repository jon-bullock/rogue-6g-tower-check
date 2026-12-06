function paths = pathOptions(arg)
% The Sionna path search used by the next link.
% No argument returns the search last chosen in this session, or the built-in one.
% A struct replaces that search. "reset" returns to the built-in search.
persistent chosen
if nargin >= 1
    if (isstring(arg) || ischar(arg)) && string(arg) == "reset"
        chosen = [];
    elseif isstruct(arg)
        chosen = towercheck.defaultPaths(arg);
    else
        error("towercheck:paths", "Path options take a struct or ""reset"".");
    end
end
if isempty(chosen)
    paths = towercheck.defaultPaths();
else
    paths = chosen;
end
end
