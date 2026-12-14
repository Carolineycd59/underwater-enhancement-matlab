function make_report_figures(dest)
% MAKE_REPORT_FIGURES 为课程报告生成补充观察图，不改写五步处理结果。
% 先在水下图像增强工程根目录运行 prepare_squid(false) 和 run_batch。
% 灰块只用于核对表 1-1，缺少 SQUID 灰块坐标时单独跳过该项。
[root,steps,ops]=uw_setup;
if nargin==0, dest=fullfile(root,'results','report_figures');end
if ~isfolder(dest),mkdir(dest);end
for id=["3008","4376","5450","4485","3158"]
 key="RGT_"+id; name=key+"_input_rgb";
 X=imread(fullfile(root,'data','SQUID_RGB',name+".jpg"));
 J=imread(fullfile(root,steps(1),'output',name+".png"));
 coords=fullfile(root,'data','gray_patches',key+"_params.mat");
 if id=="5450" && isfile(coords)
  Q=load(coords,'data');
  charts=Q.data;
  % 取图中跨度最大的灰阶行，只用其坐标作观测。
  span=arrayfun(@(t) max(double(t.horizontal(1:6)))-min(double(t.horizontal(1:6))),charts);
  [~,c]=max(span);
  x=round(charts(c).horizontal(1:6));y=round(charts(c).vertical(1:6));
  disp(key);disp([double(x(:)),double(y(:))]);
  A=imresize(X,[1827 2737]); B=imresize(J,[1827 2737]);
  for k=1:6
    a=A(y(k)+(-2:2),x(k)+(-2:2),:); b=B(y(k)+(-2:2),x(k)+(-2:2),:);
    fprintf('patch %d: %d %d %d -> %d %d %d\n',k,median(double(reshape(a,[],3))),median(double(reshape(b,[],3))));
  end
 end
  % 直方图以相同通道和掩模作图，原图的连通黑框不计。
  if id=="3008"
   black=max(im2single(X),[],3)<.045;valid=~(black & ~imclearborder(black));
   fig=figure('Visible','off','Units','pixels','Position',[40 40 1200 385],'Color','white');
   colors=[0.86 0.19 0.12;0 0.49 0.27;0.02 0.36 0.80];
   counts=zeros(64,3,2); bins=0:4:256;
   for k=1:2
    if k==1,I=X;else,I=J;end
    for t=1:3
      p=I(:,:,t);
      counts(:,t,k)=100*histcounts(double(p(valid)),bins,'Normalization','probability')';
    end
   end
   for k=1:2
    ax=axes(fig,'Position',[0.075+(k-1)*0.505 0.18 0.403 0.69]);
    hold(ax,'on')
    styles={'-','--','-.'};
    for t=1:3,plot(ax,2:4:254,counts(:,t,k),'LineWidth',2.8,'Color',colors(t,:),'LineStyle',styles{t});end
    set(ax,'XLim',[0 255],'XTick',[0 64 128 192 255],'YLim',[0 1.08*max(counts,[],'all')],'FontName','Arial','FontSize',16,'TickDir','out','Box','off')
    grid(ax,'on');ax.GridAlpha=.12;
    ylabel(ax,'%','FontName','Arial','FontSize',16)
    legend(ax,{'R','G','B'},'Box','off','Orientation','horizontal','Location','northoutside');
   end
   print(fig,char(fullfile(dest,'rgb.png')),'-dpng','-r145');close(fig);
  end
 if any(id==["4376","3158"])
  % 重算到第三步，确认和已导出的频谱一致。
  I=im2single(X);black=max(I,[],3)<.045;border=repmat(black & ~imclearborder(black),1,1,3);
  for k=1:2,I=ops{k}(I);I(border)=0;end
  lab=rgb2lab(I); L=lab(:,:,1)/100;
  Z=log(L+0.08);P=[Z fliplr(Z)]; P=[P;flipud(P)];
  [m,n]=size(P);u=single(-n/2:n/2-1)/n;v=single((-m/2:m/2-1)')/m;
  F=fftshift(fft2(P)); sigma=.075*min(size(L));H=exp(-2*pi^2*sigma^2*(u.^2+v.^2));
  ref=imread(fullfile(root,steps(3),'details',name,'spectrum.png'));
  assert(isequal(ref,im2uint8(mat2gray(log1p(abs(F))))));
  % 使用与 uw_flatfield 中 diag.lowpass 完全相同的窗口。
  yy=m/2+(-24:24);xx=n/2+(-24:24);
  amp=log1p(abs(F)); filtered=log1p(abs(H.*F));mx=max(amp,[],'all');
  imwrite(imresize(amp(yy,xx)/mx,12,'nearest'),fullfile(dest,id+"_center.png"));
  imwrite(imresize(filtered(yy,xx)/mx,12,'nearest'),fullfile(dest,id+"_filtered.png"));
  T=imread(fullfile(root,steps(3),'details',name,'lowpass.png'));
  assert(isequal(T,im2uint8(H(yy,xx))));
 end
 for step=[2 5]
  a=imread(fullfile(root,steps(step),'input',name+".png"));
  b=imread(fullfile(root,steps(step),'output',name+".png"));
  diff=max(abs(im2single(a)-im2single(b)),[],3);
  imwrite(min(1,12*diff),fullfile(dest,id+"_diff"+step+".png"));
 end
end
plot_lightness_histograms(root,steps,dest);
disp('REPORT_FIGURES_OK')
end

function plot_lightness_histograms(root,steps,dest)
% 图 4-1 和图 4-2 共用同一组明度数据，三个子图的坐标轴范围一致。
for id=["3008","4376"]
 name="RGT_"+id+"_input_rgb";
 p=fullfile(root,steps(4));
 a=rgb2lab(im2single(imread(fullfile(p,'input',name+".png"))));
 x={a(:,:,1)/100,im2single(imread(fullfile(p,'details',name,'global_equalized.png'))),im2single(imread(fullfile(p,'details',name,'local_equalized.png')))};
 imwrite(x{1},fullfile(dest,id+"_L.png"));
 fig=figure('Visible','off','Units','pixels','Position',[40 40 1320 270],'Color','white');
 for k=1:3
    ax=axes(fig,'Position',[0.051+(k-1)*.333 0.2 0.255 .725]);
    bins=0:1/48:1;counts=histcounts(x{k}(:),bins,'Normalization','probability');
    bar(ax,(bins(2:end)+bins(1:end-1))/2,100*counts,1,'FaceColor',[.14 .38 .48],'EdgeColor','none')
    set(ax,'XLim',[0 1],'XTick',[0 .5 1],'YLim',[0 16],'YTick',[0 5 10 15],'FontName','Arial','FontSize',17,'TickDir','out','Box','off')
    ylabel(ax,'%','FontName','Arial','FontSize',17,'Rotation',0);grid(ax,'on');ax.GridAlpha=.12;
    assert(max(100*counts)<16,'Histogram exceeds plotting range.');
 end
 print(fig,char(fullfile(dest,id+"_hist.png")),'-dpng','-r145');close(fig);
end
end
