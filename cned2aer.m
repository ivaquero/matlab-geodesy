% Coordinate Transformation: NED ==> AER
%
% Syntax:
%   varargout = cned2aer(xNorth, yEast, zDown, options)
%
% Input:
%   [xNorth, yEast, zDown]      Target's NED coordinates in [m, m, m]
%   options.angleUnitOut        Output's angle unit in 'degrees' (default) or 'radians'
% Output:
%   varargout                   Target's spherical coordinates in [deg, deg, m]
% Attention:
%

function varargout = cned2aer(xNorth, yEast, zDown, options)

    arguments
        xNorth {mustBeReal}
        yEast {mustBeReal}
        zDown {mustBeReal}
        options.angleUnitOut (1, 1) string = 'degrees'
    end

    [az, elev, rslant] = cenu2aer(yEast, xNorth, -zDown, 'angleUnitOut', options.angleUnitOut);

    if nargout == 1
        varargout{1} = [az, elev, rslant];
    elseif nargout == 3
        varargout{1} = az;
        varargout{2} = elev;
        varargout{3} = rslant;
    else
        error('Invalid Number of Output Arguments');
    end

end
