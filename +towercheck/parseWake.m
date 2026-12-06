function wake = parseWake(wake)
% "fixed" starts the recording at subframe 0. "random" starts it later.
if nargin < 1 || strlength(string(wake)) == 0
    wake = "fixed";
end
wake = lower(strtrim(string(wake)));
if wake ~= "fixed" && wake ~= "random"
    error("Wake-up must be ""fixed"" or ""random"".");
end
end
