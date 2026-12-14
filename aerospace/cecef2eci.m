% Coordinate Transformation: ECEF ==> ECI
%
% Syntax:
%   varargout = cecef2eci(utc, x, y, z)
% Input:
%   utc                         UTC time in 'yyyy-mm-dd HH:MM:SS'
%   [x, y, z]                   Target's ECEF coordinates in [m, m, m]
%   options.angleUnit           Input's angle unit in 'degrees' (default) or 'radians'
% Output:
%   varargout                   Target's inertial coordinates in [m, m, m]
% Attention:
%   Didn't consider the planetary rotation, the error is usually > 1%; for higher accuracy, please use the official function 'ecef2eci()' in aerospace toolbox.

function varargout = cecef2eci(utc, x, y, z)

    arguments
        utc datetime
        x {mustBeReal}
        y {mustBeReal, internal.mustBeEqualSize(x, y)}
        z {mustBeReal, internal.mustBeEqualSize(x, z)}
    end

    % Greenwich hour angles (radians)
    gst = siderealTime(juliandate(utc));

    % Convert into ECI
    eci = rotate_z(gst, 'angleUnit', 'radians').' * [x, y, z].';

    [varargout{1:nargout}] = internal.packOutputs(nargout, eci, eci(1, :), eci(2, :), eci(3, :));

end
