# step4　直方图均衡化

留意彩色物体的纹理和高光。全局均衡图仅供对照。

| 输入 | 输出 |
|---|---|
| ![输入](input.png) | ![输出](output.png) |

### 色度增益显示图

![色度增益显示图](details/chroma_gain.png)

### 均衡混合权重

![均衡混合权重](details/clahe_weight.png)

### 色域保留比例，白色表示无需缩减

![色域保留比例，白色表示无需缩减](details/gamut_weight.png)

### 全局均衡对照

![全局均衡对照](details/global_equalized.png)

### 局部均衡明度

![局部均衡明度](details/local_equalized.png)
