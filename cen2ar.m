% Coordinate Transformation: EN ==> AR
%
% Syntax:
%   varargout = cen2ar(xEast, yNorth, options)
%
% Input:
%   [xEast, yNorth]         Target's ENU horizontal coordinates in [m, m]
%   options.angleUnitOut    Output's angle unit in 'degrees' (default) or 'radians'
% Output:
%   varargout               Target's azimuth and horizontal range in [deg, m]
% Attention:
%   Azimuth is measured clockwise from true north (the y-axis).
%

function varargout = cen2ar(xEast, yNorth, options)

    arguments
        xEast {mustBeReal}
        yNorth {mustBeReal}
        options.angleUnitOut (1, 1) string = 'degrees'
    end

    % horizontal range
    rng = hypot(xEast, yNorth);
    % azimuth, true north is the y-axis, clockwise, wrapped to [0, 2*pi)
    az = mod(atan2(xEast, yNorth), 2 * pi);

    switch options.angleUnitOut
        case 'degrees'
            az = rad2deg(az);
        case 'radians'
        otherwise , error('Incorrect Output Angle Unit!');
    end

    if nargout == 1
        varargout{1} = [az, rng];
    elseif nargout == 2
        varargout{1} = az;
        varargout{2} = rng;
    else
        error('Invalid Number of Output Arguments');
    end

end
