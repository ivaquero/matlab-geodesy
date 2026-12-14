% Coordinate Transformation: ENU ==> AER
%
% Syntax:
%   varargout = cenu2aer(xEast, yNorth, zUp, options)
%
% Input:
%   [xEast, yNorth, zUp]    Target's ENU coordinates in [m, m, m]
%   options.angleUnitOut    Output's angle unit in 'degrees' (default) or 'radians'
% Output:
%   varargout               Target's spherical coordinates in [deg, deg, m]
% Attention:
%

function varargout = cenu2aer(xEast, yNorth, zUp, options)

    arguments
        xEast {mustBeReal}
        yNorth {mustBeReal}
        zUp {mustBeReal}
        options.angleUnitOut (1, 1) string = 'degrees'
    end

    % 1 mm precision
    if abs(xEast) < 1e-3, xEast = 0.; end
    if abs(yNorth) < 1e-3, yNorth = 0.; end
    if abs(zUp) < 1e-3, zUp = 0.; end

    r = hypot(xEast, yNorth);
    % slant range
    rslant = hypot(r, zUp);
    % elevation
    elev = atan2(zUp, r);
    % azimuth
    az = mod(atan2(xEast, yNorth), 2 * pi);

        az = internal.angleUnitApply(options.angleUnitOut, az, 'out');
        elev = internal.angleUnitApply(options.angleUnitOut, elev, 'out');

    [varargout{1:nargout}] = internal.packOutputs(nargout, [az, elev, rslant], az, elev, rslant);

end
