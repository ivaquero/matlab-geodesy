function varargout = packOutputs(nout, combined, a, b, c)
%PACKOUTPUTS  Pack the toolbox-standard 1-or-3 output convention.
%   [VARARGOUT{1:NOUT}] = PACKOUTPUTS(NOUT, COMBINED, A, B, C) returns the
%   combined row vector COMBINED when NOUT==1, or the three components A, B, C
%   when NOUT==3. Any other output count raises the toolbox-standard error.
%
%   This helper removes the duplicated nargout boilerplate from the 40
%   conversion functions whose result is a 3-component tuple. Callers must
%   forward NARGOUT explicitly:
%       [varargout{1:nargout}] = internal.packOutputs(nargout, [x, y, z], x, y, z);
%
%   See also ANGLEUNITAPPLY.

    switch nout
        case 1
            varargout{1} = combined;
        case 3
            varargout{1} = a;
            varargout{2} = b;
            varargout{3} = c;
        otherwise
            error('Invalid Number of Output Arguments');
    end

end
