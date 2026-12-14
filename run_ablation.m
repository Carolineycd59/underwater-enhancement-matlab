function T=run_ablation
% 固定步骤 1、2、5，分别替换步骤 3 和 4。在增强完成后才使用评测框。
root=uw_setup;
files=dir(fullfile(root,'data','SQUID_RGB','*_input_rgb.jpg'));
assert(~isempty(files),'请先准备 SQUID 网页样图。');
ids=["3158","3204","4376","4485"];
rect=[390 210 510 230;450 205 510 230;430 60 510 230;500 90 510 230];
op3={@uw_flatfield_v2,@uw_flatfield};
op4={@uw_equalize_v2,@uw_equalize};
rows={};
for f=files'
    [~,name]=fileparts(f.name); id=string(name(5:8));
    I=im2single(imread(fullfile(f.folder,f.name)));
    assert(isequal(size(I),[914 1369 3]),'对照实验要求使用原始网页尺寸。')
    black=max(I,[],3)<.045;
    border=repmat(black & ~imclearborder(black),1,1,3);
    A=uw_balance(I); A(border)=0;
    B=uw_denoise(A); B(border)=0;
    for i=1:2
        C=op3{i}(B); C(border)=0;
        for j=1:2
            D=op4{j}(C); D(border)=0;
            E=uw_sharpen(D); E(border)=0; J=im2uint8(E);
            lab=rgb2lab(im2single(J)); L=lab(:,:,1);
            chroma=hypot(lab(:,:,2),lab(:,:,3));
            if i==1 && j==1
                mask=imerode(max(J,[],3)>12,ones(5)); colored=mask & chroma>=10;
                folder=fullfile(root,'baseline','results',name);
                if ~isfolder(folder),mkdir(folder);end
                imwrite(J,fullfile(folder,'final.png'));
            end
            idx=find(id==ids); mid=nan; high=nan;
            if ~isempty(idx)
                r=rect(idx,:); x=r(1)+(0:r(3)-1); y=r(2)+(0:r(4)-1);
                M=imgaussfilt(L,2.6)-imgaussfilt(L,25);
                H=L-imgaussfilt(L,1);
                mid=std(M(y,x),0,'all'); high=std(H(y,x),0,'all');
            end
            clip=100*nnz(mask & any(J==0 | J==255,3))/nnz(mask);
            rows(end+1,:)={char(id),i+1,j+1,mean(chroma(colored)),mid,high,clip}; %#ok<AGROW>
        end
    end
    fprintf('Done %s\n',id);
end
T=cell2table(rows,'VariableNames',{'ID','Step3','Step4','ColorRegion','MidStd','HighStd','ClipPct'});
dest=fullfile(root,'results'); if ~isfolder(dest),mkdir(dest);end
writetable(T,fullfile(dest,'ablation.csv'));
end
