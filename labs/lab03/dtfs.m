function a = dtfs(x,n_init)
N=length(x);
a=zeros(1,N);

if n_init==0
    x=x;
elseif n_init>0
    x=[x(N-n_init+1:N) x(1:N-n_init)];
elseif n_init<0
    n_init=-n_init;
    x=[x(n_init+1:N) x(1:n_init)];
end
for k=1:N
    a(1)=a(1)+x(k);
end
a(1)=a(1)/N;
 
for k=2:N
    for n=1:N
        a(k)=a(k)+x(n)*exp(-j*(k-1)*(n-1)*(2*pi/N));
    end
    a(k)=a(k)/N;
end
