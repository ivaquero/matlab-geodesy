function varargout = test_angle(res1, res2)
%TEST_ANGLE  Compare az/elev/range triples against a reference.
%   TEST_ANGLE(RES1, RES2) displays the element-wise relative error
%   (RES1 - RES2) ./ [180, 180, RES2(3)], with entries whose magnitude is
%   below TOL zeroed. The check is element-wise and uses ABS(), so a negative
%   error is never silently cleared as a "pass".
%
%   TF = TEST_ANGLE(RES1, RES2) additionally returns true only when every
%   entry is within TOL, so the helper can be used in automated assertions.
%
%   See also TEST.

    tol = 1e-6;    % relative tolerance (dimensionless)

    res = (res1 - res2) ./ [180, 180, res2(3)];
    res = res .* (abs(res) >= tol);

    disp(res)

    if nargout == 1
        varargout{1} = all(abs(res(:)) < tol);
    end

end
