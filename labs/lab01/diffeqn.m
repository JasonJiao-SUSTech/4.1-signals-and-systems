function y = diffeqn(a,x,yn1)

N = length(x);
y = zeros(1,N);

for n = 1:N
    if n == 1
        y(n) = a*yn1 + x(n);
    else
        y(n) = a*y(n-1) + x(n);
    end
end

end
