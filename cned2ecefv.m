% Coordinate Transformation: NED ==> ECEF (Translation only)
%
% Syntax:
%   varargout = cned2ecefv(uNorth, vEast, wDown, lat0, lon0, options)
%
% Input:
%   [uNorth, vEast, wDown]      Target's NED coordinates in [m, m, m]
%   [lat0, lon0]                Reference's geodetic coordinates in [deg, deg]
%   options.angleUnit           Input's angle unit in 'degrees' (default) or 'radians'
% Output:
%   varargout                   Target's ECEF coordinates in [m, m, m]
% Attention:
%

function varargout = cned2ecefv(uNorth, vEast, wDown, lat0, lon0, options)

    arguments
        uNorth {mustBeReal}
        vEast {mustBeReal}
        wDown {mustBeReal}
        lat0 {mustBeReal}
        lon0 {mustBeReal}
        options.angleUnit (1, 1) string = 'degrees'
    end

    [x, y, z] = cenu2ecefv(vEast, uNorth, -wDown, lat0, lon0, 'angleUnit', options.angleUnit);

    [varargout{1:nargout}] = internal.packOutputs(nargout, [x, y, z], x, y, z);

end
