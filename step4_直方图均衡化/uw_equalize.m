function [out,diag]=uw_equalize(I)
lab=rgb2lab(I); L=lab(:,:,1)/100;
% 全局均衡化仅作对照。局部增强与原亮度融合，避免放大水体中的噪点。
% 观察层 · 图 4-1 全局均衡明度，仅供对照
diag.global_equalized=histeq(L,256);
C=adapthisteq(L,'NumTiles',[8 8],'ClipLimit',0.009,'NBins',256);
% 观察层 · 图 4-1 局部均衡明度，尚未与输入混合
diag.local_equalized=C;
% 平坦水域减少直方图均衡的强度，保留有纹理前景的局部对比。
smooth=imgaussfilt(L,1.5);
sd=sqrt(max(0,imboxfilt(smooth.^2,17)-imboxfilt(smooth,17).^2));
texture=sd.^2./(sd.^2+0.013^2);
w=0.15+0.33*texture;
Y=(1-w).*L+w.*C;
Y=Y+0.23*Y.*(1-Y).*(2*Y-1);
% 蓝色平滑区域常有 JPEG 块与渐变色带，避免将色带边界当作新细节。
flat=imboxfilt((1-texture).*min(1,max(0,-lab(:,:,3)/10)),9);
Y=Y+0.8*flat.*(imboxfilt(Y,11)-Y);
lab(:,:,1)=100*Y;
% 沿 Lab 色相方向提升中等色度。保护灰白、强饱和、暗部与高光。
a=lab(:,:,2); b=lab(:,:,3);
a=a+flat.*(imboxfilt(a,15)-a); b=b+flat.*(imboxfilt(b,15)-b);
chroma=hypot(a,b);
active=max(0,min(1,(chroma-6)/9));
active=active.^2.*(3-2*active);
room=min(1,min(Y/0.24,(1-Y)/0.23));
% 以原通道距黑白端点的余量连续限制增益，避免硬切换带来的颜色跳变。
headroom=min(min(I,[],3),1-max(I,[],3));
safe=min(1,headroom./(0.13+0.006*chroma));
% 色彩一致的大面积水域和近灰暗块保守处理，将增益更多分给有固有色差的目标。
local=hypot(a-imboxfilt(a,41),b-imboxfilt(b,41));
support=min(1,local/8);
cool=min(1,max(0,-b/10));
confidence=(0.55+0.45*support).*(1-0.58*cool);
gain=1+0.40*active.*room.*safe.*confidence./(1+(chroma/32).^3);
% 弱色度以小幅收缩为主，避免把灰卡或噪声染色。
gain=gain-0.27*max(0,1-chroma/15);
lab(:,:,2)=a.*gain; lab(:,:,3)=b.*gain;
% 观察层 · 图 4-3 色度增益线性映射到灰度范围，亮处增益较大
diag.chroma_gain=min(1,max(0,(gain-0.73)/0.67));
% 观察层 · 图 4-3 局部均衡权重，亮处采用更多均衡结果
diag.clahe_weight=w;
% 在线性 RGB 中，以相同亮度的中性灰为起点，沿颜色向量寻找可用范围。
% 给后续锐化预留暗端与亮端空间，避免简单截断单通道导致色相跳变。
rgb=lab2rgb(lab,'ColorSpace','linear-rgb');
gray=((100*Y+16)/116).^3;
low=Y<=0.08; gray(low)=Y(low)/9.03296;
diff=rgb-gray;
lo=0.955*gray./max(1e-7,-min(diff,[],3));
hi=0.98*(1-gray)./max(1e-7,max(diff,[],3));
t=min(1,min(lo,hi));
% 观察层 · 图 4-4 色域保留比例，白色表示无需缩减
diag.gamut_weight=t;
linear=min(1,max(0,gray+t.*diff));
out=12.92*linear; idx=linear>0.0031308;
out(idx)=1.055*linear(idx).^(1/2.4)-0.055;
end
