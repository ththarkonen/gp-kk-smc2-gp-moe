function [ indexRealPart] = sskk( omegaStar, omega, indexImagPart, omegaAnchor, indexAnchor, tolerance)
    
    omegaStar = omegaStar(:);
    omega = omega(:);
    indexImagPart = indexImagPart(:);

    nOmegaStar = length( omegaStar );
    indexRealPart = NaN( nOmegaStar, 1);

    omegaKappa = omega .* indexImagPart;
    
    for ii = 1:nOmegaStar
        
        omegaStar_ii = omegaStar(ii);
        
        if abs( omegaStar_ii - omegaAnchor ) < tolerance
            continue
        end

        validInds = omega ~= omegaStar_ii & omega ~= omegaAnchor;

        omega_ii = omega( validInds );
        omegaKappa_ii = omegaKappa( validInds );
        
        divisor_ii = ( omega_ii.^2 - omegaStar_ii.^2 ) .* ( omega_ii.^2 - omegaAnchor.^2 );
        
        integrand = omegaKappa_ii ./ divisor_ii;
        realPart_ii = trapz( omega_ii, integrand);
        realPart_ii = ( omegaStar_ii.^2 - omegaAnchor.^2 ) .* realPart_ii;
        realPart_ii = 2 * realPart_ii / pi;
        
        indexRealPart(ii) = realPart_ii;
    end
    
    indexRealPart = indexRealPart + indexAnchor;
end