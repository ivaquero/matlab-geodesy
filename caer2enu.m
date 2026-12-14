% Coordinate Transformation: AER ==> ENU
%
% Syntax:
%   varargout = caer2enu(az, elev, rslant, options)
%
% Input:
%   [az, elev, rslant]      Target's spherical coordinates in [deg, deg, m]
%   options.angleUnit       Input's angle unit in 'degrees' (default) or 'radians'
% Output:
%   varargout               Target's ENU coordinates in [m, m, m]
% Attention:
%

function varargout = caer2enu(az, elev, rslant, options)

    arguments
        az {mustBeReal}
        elev {mustBeReal}
        rslant {mustBeReal, mustBeNonnegative}
        options.angleUnit (1, 1) string = 'degrees'
    end

        az = internal.angleUnitApply(options.angleUnit, az, 'in');
        elev = internal.angleUnitApply(options.angleUnit, elev, 'in');

    zUp = rslant .* sin(elev);
    r = rslant .* cos(elev);
    xEast = r .* sin(az);
    yNorth = r .* cos(az);

    [varargout{1:nargout}] = internal.packOutputs(nargout, [xEast, yNorth, zUp], xEast, yNorth, zUp);

end
