% Coordinate Transformation: ECI ==> ECEF
%
% Syntax:
%   varargout = ceci2ecef(utc, x_eci, y_eci, z_eci)
%
% In:
%   utc                         UTC time in 'yyyy-mm-dd HH:MM:SS'
%   eci                         Target's inertial coordinates in [m, m, m]
% Out:
%   varargout                   Target's ECEF coordinates in [m, m, m]
% Attention:
%

function varargout = ceci2ecef(utc, x_eci, y_eci, z_eci)

    arguments
        utc datetime
        x_eci {mustBeReal}
        y_eci {mustBeReal, internal.mustBeEqualSize(x_eci, y_eci)}
        z_eci {mustBeReal, internal.mustBeEqualSize(x_eci, z_eci)}
    end

    % Greenwich hour angles (radians)
    gst = siderealTime(juliandate(utc));

    ecef = rotate_z(gst, 'angleUnit', 'radians') * [x_eci, y_eci, z_eci].';

    [varargout{1:nargout}] = internal.packOutputs(nargout, ecef, ecef(1, :), ecef(2, :), ecef(3, :));

end
