function [out,diag]=uw_flatfield_v2(I)
% 仅对 L* 处理。镜像扩展消除 FFT 循环边界处的接缝。
lab=rgb2lab(I); L=lab(:,:,1)/100;
Z=log(L+0.08);
P=[Z fliplr(Z)]; P=[P;flipud(P)];
[m,n]=size(P);
u=single(-n/2:n/2-1)/n;
v=single((-m/2:m/2-1)')/m;
sigma=0.075*min(size(L));
H=exp(-2*pi^2*sigma^2*(u.^2+v.^2));
F=fftshift(fft2(P));
B=real(ifft2(ifftshift(H.*F)));
B=B(1:size(L,1),1:size(L,2));
% 仅减去部分低频起伏，保持水体原有的亮暗层次。
delta=0.26*(mean(B,'all')-B);
Lc=exp(Z+max(-0.17,min(0.24,delta)))-0.08;
lab(:,:,1)=100*min(1,max(0,Lc));
out=min(1,max(0,lab2rgb(lab)));
diag.illumination=exp(B)-0.08;
diag.spectrum=mat2gray(log1p(abs(F)));
diag.lowpass=H(m/2-24:m/2+24,n/2-24:n/2+24);
end

