function [out,diag]=uw_balance(I)
% I 为 [0,1] 的 RGB。弱通道先借用绿色的明暗信息，减少直接放大暗部红噪声。
A=I;
valid=max(I,[],3)>0.055;
if nnz(valid)<100, valid=true(size(valid)); end
rgb=reshape(I,[],3); mu=mean(rgb(valid(:),:),1);
for c=[1 3]
    loss=max(0,(mu(2)-mu(c))/max(mu(2),0.01));
    A(:,:,c)=I(:,:,c)+0.45*loss.*I(:,:,2).*(1-I(:,:,c));
end
% 观察层 · 图 1-3 弱通道补偿后的 RGB 图
diag.compensated=A;
% 每通道用稳健分位数确定黑白点。限制最小跨度，防止在纯水区过度拉伸。
B=A;
for c=1:3
    p=A(:,:,c);
    t=sort(p(valid)); n=numel(t);
    lo=t(max(1,round(.004*n))); hi=t(round(.998*n));
    span=max(hi-lo,0.075);
    if hi-lo<0.025, B(:,:,c)=p; continue; end
    B(:,:,c)=min(1,max(0,(p-lo)/span));
end
% 观察层 · 图 1-3 各通道分位数拉伸结果
diag.stretch=B;
% 留少量原始水色，按主体亮度调节幂律，压制高光溢出。
mix=0.86*B+0.14*A;
g=mean(im2gray(mix),'all');
gamma=min(1.14,max(.74,log(.48)/log(max(.03,min(.95,g)))));
base=mix.^gamma;
% 偏色越严重、原始红通道越弱，越不能把拉伸后的色差当作可靠信息。
cast=min(1,max(0,(1-mu(1)/max(.01,max(mu(2:3)))-.12)/.58));
if cast==0
    out=base; diag.chroma_corrected=out; return
end
lab=rgb2lab(base);
a=lab(:,:,2); b=lab(:,:,3);
% 估计全图色轴偏移。水体常占据画面的大部分，限制整体平移量。
da=min(7,max(-7,median(a(valid))));
db=min(9,max(-9,median(b(valid))));
% 尽量不移动原本已接近中性的灰阶，避免给灰白物体染色。
neutralGate=min(1,hypot(a,b)/17);
aa=a-0.78*da.*neutralGate;
bb=b-0.65*db.*neutralGate;
% 暖色有红色实测支持时保留较多色度。缺红蓝水中限制绿-洋红轴的摆动。
red=imgaussfilt(I(:,:,1),1.6);
trust=red./(red+0.09);
cold=min(1,max(0,(-bb-5)/14));
warm=min(1,max(0,(bb-1)/13));
strength=(0.38+0.44*trust).*(1-0.65*cold);
ac=strength.*aa;
% 蓝色水体保持蓝青色调，减少由独立拉伸导致的紫色。暖部避免黄绿色偏移。
ac=ac+cold.*(-5-0.13*abs(bb))+warm.*max(0,-ac)*0.52;
bc=bb.*(0.54+0.24*min(1,abs(bb)/20)+0.12*trust);
% 在有较强局部颜色变化的区域，保留部分色度差，防止彩色小目标变灰。
devA=a-imgaussfilt(a,6); devB=b-imgaussfilt(b,6);
local=min(1,max(0,(hypot(devA,devB)-4)/15));
ac=ac+0.38*local.*devA;
bc=bc+0.22*local.*devB;
ac=28*tanh(ac/28); bc=38*tanh(bc/38);
lab(:,:,2)=a+cast*(ac-a);
lab(:,:,3)=b+cast*(bc-b);
out=min(1,max(0,lab2rgb(lab)));
% 观察层 · 图 1-4 经过色轴校正的 RGB 图，偏色很弱时直接返回幂律变换结果
diag.chroma_corrected=out;
end
