function varargout = test(res1, res2)
%TEST  Compare toolbox output against a reference and report relative error.
%   TEST(RES1, RES2) displays the relative error RES1./RES2 - 1, with entries
%   whose magnitude is below TOL zeroed for readability. Unlike the previous
%   implementation, the check is element-wise and uses ABS(), so a negative
%   error is never silently cleared as a "pass".
%
%   TF = TEST(RES1, RES2) additionally returns true only when every entry is
%   within TOL, so the helper can be used in automated assertions.
%
%   See also TEST_ANGLE.

    tol = 1e-6;    % relative tolerance (dimensionless)

    res = res1 ./ res2 - 1;
    res = res .* (abs(res) >= tol);

    disp(res)

    if nargout == 1
        varargout{1} = all(abs(res(:)) < tol);
    end

end
