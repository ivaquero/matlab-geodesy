function out = angleUnitApply(unit, value, direction)
%ANGLEUNITAPPLY  Validate an angle unit and apply the corresponding conversion.
%   OUT = ANGLEUNITAPPLY(UNIT, VALUE, DIRECTION) validates UNIT is 'degrees' or
%   'radians' and returns VALUE unchanged for 'radians'. For 'degrees' it
%   applies DEG2RAD when DIRECTION is 'in' (input angle -> internal radians) or
%   RAD2DEG when DIRECTION is 'out' (internal radians -> output angle).
%
%   The helper works element-wise on numeric arrays and preserves the
%   toolbox-standard error message on an invalid unit.
%
%   See also PACKOUTPUTS.

    arguments
        unit (1, 1) string
        value {mustBeNumeric}
        direction (1, 1) string {mustBeMember(direction, ["in", "out"])}
    end

    switch unit
        case 'degrees'
            if direction == "in"
                out = deg2rad(value);
            else
                out = rad2deg(value);
            end
        case 'radians'
            out = value;
        otherwise
            if direction == "in"
                error('Incorrect Input Angle Unit!');
            else
                error('Incorrect Output Angle Unit!');
            end
    end

end
