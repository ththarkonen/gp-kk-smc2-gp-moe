function [ eta ] = sampleRealPart( x, kappa, xAnchor, yAnchor, tolerance)

    n = length( x );
    eta = zeros( 1, n);

    for ii = 1:n
            
        x_ii = x(ii);
        eta_ii = sskk( x_ii, x, kappa, xAnchor, yAnchor, tolerance);
        eta( ii ) = eta_ii;
    end
end