function [R] = computeInnerProductMatrix( x )
    
    n = size( x, 1);
    R = zeros( n, n);
    
    for ii = 1:n
        for jj = 1:n
            
            x_ii = x(ii);
            x_jj = x(jj);
            
            R( ii, jj) = x_ii * x_jj;
        end
    end
end