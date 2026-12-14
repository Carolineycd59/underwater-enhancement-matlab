# step2　空域平滑

放大平坦水域和物体边缘，比较颗粒变化与细节损失。

| 输入 | 输出 |
|---|---|
| ![输入](input.png) | ![输出](output.png) |

### 高斯平滑明度

![高斯平滑明度](details/gaussian.png)

### 平滑权重，越暗越保留原边缘

![平滑权重，越暗越保留原边缘](details/weight.png)
