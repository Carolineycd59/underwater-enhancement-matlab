function uw_sheet(images,labels,cols,w,file)
% 保持宽高比，按同一比例因子缩放每张图；添加标题不改原图。
rows=ceil(numel(images)/cols); h=round(w*0.668);
gap=12; bar=36; width=cols*(w+gap)+gap; height=rows*(h+bar+gap)+gap;
bg=uint8(244*ones(height,width,3));
for j=1:numel(images)
    I=images{j}; scale=min(w/size(I,2),h/size(I,1));
    J=im2uint8(imresize(I,[max(1,round(scale*size(I,1))) max(1,round(scale*size(I,2)))]));
    x=gap+mod(j-1,cols)*(w+gap); y=gap+floor((j-1)/cols)*(h+bar+gap);
    left=x+floor((w-size(J,2))/2); top=y+bar+floor((h-size(J,1))/2);
    bg(top+(1:size(J,1)),left+(1:size(J,2)),:)=J;
end
% 仅用 MATLAB 图形系统排版，不依赖 Computer Vision Toolbox。
fig=figure('Visible','off','Color','w','Units','pixels','Position',[20 20 width height]);
guard=onCleanup(@()close(fig));
ax=axes(fig,'Units','normalized','Position',[0 0 1 1]); image(ax,bg);
axis(ax,'off'); xlim(ax,[.5 width+.5]); ylim(ax,[.5 height+.5]);
for j=1:numel(images)
    x=gap+mod(j-1,cols)*(w+gap); y=gap+floor((j-1)/cols)*(h+bar+gap);
    text(ax,x+2,y+bar/2-2,labels(j),'FontName','Microsoft YaHei','FontUnits','pixels', ...
        'FontSize',17,'Interpreter','none','Color',[0.03 0.2 0.28]);
end
print(fig,char(file),'-dpng','-r0');
end
