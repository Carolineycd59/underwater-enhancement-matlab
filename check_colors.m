function check_colors(quick)
% 读取 SQUID 作者提供的灰阶块坐标，仅用于结果检查，不参与增强。
if nargin<1, quick=false; end
root=uw_setup;
list=dir(fullfile(root,'data','SQUID_RGB','*_input_rgb.jpg'));
rows={}; grid=[]; crops=[]; ids={};
for k=1:numel(list)
    [~,name]=fileparts(list(k).name);
    id=extractBefore(string(name),"_input");
    I=imread(fullfile(list(k).folder,list(k).name));
    old=imread(fullfile(uw_baseline(root),'results',name,'final.png'));
    if quick
        J=im2uint8(uw_balance(im2single(I)));
    else
        J=imread(fullfile(root,'results',name,'final.png'));
    end
    paper=imread(fullfile(root,'data','SQUID_paper',id+"_output_img.jpg"));
    images={I,old,J,paper};
    thumb=[]; scores=nan(1,4);
    S=load(fullfile(root,'data','gray_patches',id+"_params.mat"),'data');
    for j=1:4
        A=images{j};
        thumb=[thumb imresize(A,[156 234])]; %#ok<AGROW>
        if isempty(S.data), continue; end
        % 公开网页 JPEG 为 1369 x 914，参照作者评测代码统一到坐标所在的尺寸。
        A=im2double(imresize(A,[1827 2737]));
        degrees=nan(numel(S.data),6);
        for c=1:numel(S.data)
            x=round(S.data(c).horizontal(1:6)); y=round(S.data(c).vertical(1:6));
            for q=1:6
                pix=A(y(q)+(-2:2),x(q)+(-2:2),:);
                rgb=median(reshape(pix,[],3));
                if norm(rgb)>0
                    degrees(c,q)=acosd(min(1,sum(rgb)/(sqrt(3)*norm(rgb))));
                end
            end
            if j==2
                cx=round(mean(x)); cy=round(mean(y));
                xx=cx+(-220:219); yy=cy+(-110:109);
                cut=A(min(1827,max(1,yy)),min(2737,max(1,xx)),:);
                for q=1:6
                    cut(y(q)-cy+111+(-1:1),x(q)-cx+221+(-1:1),:)=repmat(reshape([1 0 0],1,1,3),3,3);
                end
                crops=cat(4,crops,im2uint8(imresize(cut,.65))); %#ok<AGROW>
                ids{end+1}=char(id); %#ok<AGROW>
            end
        end
        scores(j)=mean(degrees,'all','omitnan');
    end
    grid=[grid;thumb;255*ones(3,size(thumb,2),3,'uint8')]; %#ok<AGROW>
    rows(end+1,:)={id,numel(S.data),scores(1),scores(2),scores(3),scores(4)}; %#ok<AGROW>
end
T=cell2table(rows,'VariableNames',{'ID','Charts','Input_deg','V2_deg','V3_deg','Paper_deg'});disp(T)
disp(mean(T{:,3:6},1,'omitnan'))
dest=fullfile(root,'results');
if quick, dest=fullfile(root,'results','quick'); if ~isfolder(dest),mkdir(dest);end,end
imwrite(grid,fullfile(dest,'compare_versions.jpg'),'Quality',94);
writetable(T,fullfile(dest,'gray_check.csv'));
if ~isempty(crops)
    imwrite(imtile(crops,'GridSize',[NaN 4]),fullfile(dest,'patch_locations.png'));
end
end


