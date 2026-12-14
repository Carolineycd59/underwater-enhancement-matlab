# step3　频域光照校正

观察远处轮廓与背景的明暗分离。权重图不表示真实距离。

| 输入 | 输出 |
|---|---|
| ![输入](input.png) | ![输出](output.png) |

### 估计光照

![估计光照](details/illumination.png)

### 低通滤波器中心区域

![低通滤波器中心区域](details/lowpass.png)

### 中频响应，灰色为零附近

![中频响应，灰色为零附近](details/midband.png)

### 镜像扩展后的对数幅度谱

![镜像扩展后的对数幅度谱](details/spectrum.png)

### 轮廓增强权重

![轮廓增强权重](details/structure_weight.png)
