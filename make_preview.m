function make_preview
root=uw_setup;
files=dir(fullfile(root,'data','SQUID_RGB','*.jpg'));
grid=[];
for k=1:numel(files)
    [~,id]=fileparts(files(k).name);
    I=imread(fullfile(files(k).folder,files(k).name));
    R=imread(fullfile(root,'results',id,'final.png'));
    row=[imresize(I,[174 261]),imresize(R,[174 261])];
    paper=fullfile(root,'data','SQUID_paper',strrep(files(k).name,'input_rgb','output_img'));
    if isfile(paper)
        ref=imread(paper);
        row=[row,imresize(ref,[174 261])];
    else
        row=[row,zeros(174,261,3,'uint8')];
    end
    grid=[grid;row;repmat(uint8(245),4,size(row,2),3)]; %#ok<AGROW>
end
imwrite(grid,fullfile(root,'results','preview.jpg'),'Quality',94);
end
