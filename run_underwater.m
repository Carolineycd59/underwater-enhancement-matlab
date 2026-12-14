function [out,stats,frames]=run_underwater(file,dest,limit)
% 无参数运行会弹出文件选择框，单张默认保留原尺寸，最大长边 1920。
[root,steps,ops]=uw_setup;
out=[]; stats=[]; frames={};
if nargin<1
    [name,path]=uigetfile({'*.jpg;*.png;*.tif;*.jpeg','水下照片'},'选择一张照片',fullfile(root,'data','SQUID_RGB','*.jpg'));
    if isequal(name,0), return; end
    file=fullfile(path,name);
end
[~,id]=fileparts(file); id=string(id);
if nargin<2
    p=uigetdir(root,'选择输出目录');
    if isequal(p,0), return; end
    dest=fullfile(p,id+"_"+string(datetime('now','Format','yyyyMMdd_HHmmss_SSS')));
end
if nargin<3, limit=1920; end
I=im2single(imread(file));
assert(size(I,3)==3 && min(size(I,[1 2]))>=64,'请选择短边至少 64 像素的 RGB 照片。')
if max(size(I))>limit, I=imresize(I,limit/max(size(I))); end
% 仅屏蔽从四周连通进来的近黑色边框，保留主体暗纹。
black=max(I,[],3)<.045;
border=black & ~imclearborder(black);
valid=~border;
if nnz(valid)<100, valid(:)=true; border(:)=false; end
frames={I}; values=zeros(6,5); values(1,:)=measure(I,valid);
for k=1:5
    path=fullfile(dest,steps(k));
    ins=fullfile(path,'input'); outs=fullfile(path,'output');
    extra=fullfile(path,'details',id);
    for d=[ins outs extra], if ~isfolder(d),mkdir(d);end,end
    imwrite(I,fullfile(ins,id+".png"));
    [J,D]=ops{k}(I);
    assert(isequal(size(I),size(J)) && all(isfinite(J),'all'));
    J=min(1,max(0,J)); J(repmat(border,1,1,3))=0;
    imwrite(J,fullfile(outs,id+".png"));
    for f=string(fieldnames(D))'
        imwrite(D.(f),fullfile(extra,f+".png"));
    end
    I=J; frames{k+1}=J;
    values(k+1,:)=measure(J,valid);
end
out=I;
folder=fullfile(dest,'results',id);
if ~isfolder(folder), mkdir(folder); end
imwrite(out,fullfile(folder,'final.png'));
imwrite([frames{1},ones(size(out,1),6,3,'single'),out],fullfile(folder,'before_after.png'));
stats=[table(repmat(id,6,1),(0:5)','VariableNames',{'Image','Step'}), ...
    array2table(values,'VariableNames',{'Mean_R','Mean_G','Mean_B','GrayStd','Gradient'})];
writetable(stats,fullfile(folder,'steps.csv'));
uw_sheet(frames,["原图","1   颜色补偿与灰度变换","2   空域平滑","3   频域光照校正","4   局部直方图均衡","5   空域锐化"],3,430,fullfile(folder,'stages.png'));
fprintf('%s -> %s\n',id,folder);
if nargin<2 && usejava('desktop'), figure('Name','水下图像增强');imshow(imread(fullfile(folder,'stages.png'))); end
if nargout==0, clear out; end
end

function v=measure(I,mask)
rgb=reshape(I,[],3); L=im2gray(I); [x,y]=gradient(L);
g=hypot(x,y); inner=imerode(mask,ones(5));
v=[mean(rgb(mask(:),:),1),std(L(mask)),mean(g(inner))]*255;
end
