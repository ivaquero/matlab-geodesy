% Rotation Matrix: Rotate Around Z-Axis
%
% Syntax:
%   Rz = rotate_z(gamma, options)
%
% Input:
%   gamma                       Rotation angle in deg
% Output:
%   Rz                          Rotation matrix
% Attention:
%

function Rz = rotate_z(gamma, options)

    arguments
        gamma {mustBeReal}
        options.angleUnit (1, 1) string = 'degrees'
    end

        gamma = internal.angleUnitApply(options.angleUnit, gamma, 'in');

    Rz = [ ...
              cos(gamma), sin(gamma), 0; ...
              -sin(gamma), cos(gamma), 0; ...
              0, 0, 1];
end
