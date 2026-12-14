% Coordinate Transformation: ECEF ==> ENU (Translation only)
%
% Syntax:
%   varargout = cecef2enuv(u, v, w, lat0, lon0, options)
%
% Input:
%   [u, v, w]                   Target's ECEF coordinates in [m, m, m]
%   [lat0, lon0]                Reference's geodetic coordinates in [deg, deg]
%   options.angleUnit           Input's angle unit in 'degrees' (default) or 'radians'
% Output:
%   varargout                   Target's ENU coordinates in [m, m, m]
% Attention:
%

function varargout = cecef2enuv(u, v, w, lat0, lon0, options)

    arguments
        u {mustBeReal}
        v {mustBeReal}
        w {mustBeReal}
        lat0 {mustBeReal}
        lon0 {mustBeReal}
        options.angleUnit (1, 1) string = 'degrees'
    end

        lat0 = internal.angleUnitApply(options.angleUnit, lat0, 'in');
        lon0 = internal.angleUnitApply(options.angleUnit, lon0, 'in');

    cosPhi = cos(lat0);
    sinPhi = sin(lat0);
    cosLambda = cos(lon0);
    sinLambda = sin(lon0);

    t = cosLambda .* u + sinLambda .* v;
    uEast = -sinLambda .* u + cosLambda .* v;
    wUp = cosPhi .* t + sinPhi .* w;
    vNorth = -sinPhi .* t + cosPhi .* w;

    [varargout{1:nargout}] = internal.packOutputs(nargout, [uEast, vNorth, wUp], uEast, vNorth, wUp);

end
