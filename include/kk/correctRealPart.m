function [ eta ] = correctRealPart( x, eta, xAnchor, yAnchor)

    nanInds = isnan( eta );

    xNan = x( nanInds );
    xNonNan = x( ~nanInds );
    etaNonNan = eta( ~nanInds );

    etaShift = interp1( xNonNan, etaNonNan, xAnchor) - yAnchor;

    eta( nanInds ) = interp1( xNonNan, etaNonNan, xNan);
    eta = eta - etaShift;
end