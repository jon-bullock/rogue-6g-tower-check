function word = checkCall(dz, dp, aeLimit, pathLimit, earlyFail, branch)
% Name the check that failed. Accepted when the autoencoder, the path, and the early bound pass.
if nargin < 5
    earlyFail = false;
end
if nargin < 6
    branch = "direct";
end
if branch == "missing"
    word = "Bearing network missing";
    if isfinite(dz) && dz > aeLimit
        word = word + " and autoencoder failed";
    end
    return
end
if ~isfinite(dz) || ~isfinite(dp)
    word = "Not scored";
    return
end
aeFail = dz > aeLimit;
pathFail = dp > pathLimit;
if earlyFail && aeFail && pathFail
    word = "Early arrival, autoencoder, and path failed";
elseif earlyFail && aeFail
    word = "Early arrival and autoencoder failed";
elseif earlyFail && pathFail
    word = "Early arrival and path failed";
elseif earlyFail
    word = "Early arrival";
elseif aeFail && pathFail
    word = "Autoencoder and path failed";
elseif aeFail
    word = "Autoencoder failed";
elseif pathFail
    word = "Path failed";
else
    word = "Accepted";
end
end
