function [out,diag]=uw_flatfield(I)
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
% 两个高斯低通之差提取中尺度轮廓。高频颗粒不直接参与放大。
scale=min(size(L))/914;
freq2=u.^2+v.^2;
mid=exp(-2*pi^2*(2.6*scale)^2*freq2)-exp(-2*pi^2*(25*scale)^2*freq2);
band=real(ifft2(ifftshift(F.*mid)));
band=band(1:size(L,1),1:size(L,2));
% 蓝色且结构偏弱的区域优先增强。权重是图像线索，并非物理距离。
blue=min(1,max(0,(-lab(:,:,3)-2)/12));
energy=sqrt(imboxfilt(band.^2,2*max(2,round(14*scale))+1));
weak=(energy.^2./(energy.^2+0.021^2))./(1+(energy/0.085).^2);
w=imgaussfilt(weak.*(0.32+0.68*blue),max(1,4*scale));
% 强边界和极暗极亮位置降低增益，抑制光晕。
gate=min(1,min(L/0.19,(1-L)/0.18));
boost=(0.12+1.15*w).*0.11.*tanh(band/0.11).*gate;
Lc=exp(Z+max(-0.17,min(0.24,delta))+boost)-0.08;
% 观察层 · 图 3-4 两个低通结果之差，中灰为零，亮为正，暗为负
diag.midband=min(1,max(0,0.5+2*band));
% 观察层 · 图 3-4 轮廓增强权重，亮处附加增强较强
diag.structure_weight=w;
lab(:,:,1)=100*min(1,max(0,Lc));
out=min(1,max(0,lab2rgb(lab)));
% 观察层 · 图 3-3 低频分量经指数变换还原的光照估计
diag.illumination=exp(B)-0.08;
% 观察层 · 图 3-1 镜像扩展后中心化的对数幅度谱，滤波保留复数频谱
diag.spectrum=mat2gray(log1p(abs(F)));
% 观察层 · 图 3-2 高斯低通滤波器中心窗口，越亮表示通过比例越高
diag.lowpass=H(m/2-24:m/2+24,n/2-24:n/2+24);
end
