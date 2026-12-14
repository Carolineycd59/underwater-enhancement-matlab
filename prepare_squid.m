function prepare_squid(includePaper)
% 从作者公开网页下载 9 张样图。第二组作者输出仅供可选的对照实验。
if nargin<1, includePaper=false; end
root=fileparts(mfilename('fullpath'));
base='https://csms.haifa.ac.il/profiles/tTreibitz/datasets/ambient_forwardlooking/files/';
folders=["SQUID_RGB","SQUID_paper"]; endings=["_input_rgb.jpg","_output_img.jpg"];
for j=1:(1+logical(includePaper))
    dest=fullfile(root,'data',folders(j));
    if ~isfolder(dest), mkdir(dest); end
    for n=[3008 3158 3204 4376 4485 4491 5450 5469 5478]
        file="RGT_"+n+endings(j);
        path=fullfile(dest,file);
        if isfile(path), continue; end
        local=fullfile(root,'examples',"RGT_"+n,'original.jpg');
        if j==1 && isfile(local)
            copyfile(local,path);
            continue
        end
        tmp=[tempname(dest) '.jpg'];
        websave(tmp,[base char(file)],weboptions('Timeout',60));
        info=imfinfo(tmp);
        assert(strcmpi(info.Format,'jpg') || strcmpi(info.Format,'jpeg'),'请检查下载地址。');
        movefile(tmp,path);
        fprintf('Saved %s\n',file);
    end
end
end
