<!-- 本文件由 tools/build.pl 根据同目录的 notes.md 生成；请改 notes.md 后重新运行 perl tools/build.pl -->

# 第3层 · FPGA 运算结构

在 FPGA 上“怎么算”：DSP 硬核的用法、乘法器的三段式结构、MAC / PE、常数乘法的加法器图、CORDIC，以及硬核级联与布局。
本页的图来自 FPL、ICCAD、DAC、ASP-DAC、ACM TRETS / TODAES、IEEE TC 等论文的作者原图。

**目录**：[3.1 DSP 与位宽打包](#31-dsp-硬核与位宽打包) · [3.2 乘法器](#32-乘法器部分积--压缩树--进位传播加法器) · [3.3 MAC 与 PE](#33-mac-与-pelut-乘法位串行与位并行) · [3.4 常数乘与加法器图](#34-常数乘法与加法器图) · [3.5 CORDIC](#35-cordic) · [3.6 硬核级联与布局](#36-硬核级联与布局) · [3.7 其他运算引擎](#37-其他运算引擎)

---

## 3.1 DSP 硬核与位宽打包

### 知识要点

- **DSP48E2 的功能**可以概括成一个式子：`P = (A + D) × B + C`（另有级联输入 `Pin`、级联输出 `Pcout`）。三段分别是 27 位预加器、27×18 乘法器、48 位加法器 / 累加器，段与段之间是可旁路的流水寄存器。
- **位宽打包（DSP packing）**：低精度网络里操作数只有 4–8 位，一个 27×18 的乘法器太浪费。把多个小操作数**错开位置**拼进同一个端口，一次宽乘法的结果里就包含了多个小乘法的结果，只要各结果的位域互不重叠即可。
  - 图中的 INT4 打包：`w0`、`w1` 分别从 A、D 端口进入并经预加器拼在一起，`a0`、`a1` 拼在 B 端口，一次乘法得到 `a0w0`、`a1w0`、`a0w1`、`a1w1` 四个积。
  - 结果位域之间留 `δ` 个**填充位**，这样级联累加时最多可以累加 2^δ 次而不串位。
  - 有符号数要做**符号扩展**（图中的 `$`），低位域的符号借位会污染高位域，需要修正电路或近似修正。
- **加法打包**：一个 48 位加法器同时做多个窄加法，中间插入**保护位（guard bit）**拦截进位。

### 图

<p align="center"><a href="svg/dsp48e2_dataflow__sommer2022.svg"><img src="svg/dsp48e2_dataflow__sommer2022.svg" width="520" alt="DSP48E2 简化数据通路（预加器→乘法器→累加器）"></a></p>

> **DSP48E2 简化数据通路（预加器→乘法器→累加器）** — Jan Sommer et al., *DSP-Packing: Squeezing Low-precision Arithmetic into FPGA DSP Blocks*, **FPL 2022**，原图 Fig. 1 · [arXiv:2203.11028](https://arxiv.org/abs/2203.11028) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：DSP48E2 的简化数据通路：A 和 D 先在预加器里相加，再和 B 相乘，最后与 C 或级联输入相加；每一段之间都有寄存器。  
> 用色：纯黑白灰


**画法要点**

- 这是最简洁的数据通路画法，**全图只用黑、白、一种灰**：硬核边界是一个灰底粗黑框，寄存器是白色方框 + 左下角时钟三角，运算符是白色圆内粗 `+` / `×`。
- 端口名（A / D / B / C / P）用大号衬线字写在框外；**位宽用短斜线 + 数字**标在每段连线上。
- 级联端口画在与主数据流正交的方向（`Pcout` 向上、`Pin` 从下方进入），暗示它们走的是专用级联线。

<p align="center"><a href="svg/dsp_int4_packing__sommer2022.svg"><img src="svg/dsp_int4_packing__sommer2022.svg" width="760" alt="单个 DSP 内打包 4 个 INT4 乘法"></a></p>

> **单个 DSP 内打包 4 个 INT4 乘法** — Jan Sommer et al., *DSP-Packing: Squeezing Low-precision Arithmetic into FPGA DSP Blocks*, **FPL 2022**，原图 Fig. 2 · [arXiv:2203.11028](https://arxiv.org/abs/2203.11028) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：把两个 4 位权重和两个 4 位激活错开位置拼进 A / D 和 B 端口，一次乘法就在 P 端口的不同位域里同时得到 4 个积。`$` 是符号扩展位，`δ` 是填充位。  
> 用色：<img src="palette/dsp_int4_packing__sommer2022.svg" height="28" alt="palette">


**画法要点**

- **位域条**：每个比特画一个小方格，一个端口就是一长条；属于同一个操作数的格子涂同一种颜色，格内写位序号，符号扩展位写 `$`，填充位写 `δ`。
- 输出条下方用**花括号**标出每个结果位域对应哪个积。
- 位域条末端用实心圆点引出折线，接到右侧缩小版的 DSP 框图的对应端口。左边讲“比特怎么摆”，右边讲“摆进哪个端口”，一张图说清两件事。

<p align="center"><a href="svg/dsp_packing_rounding_fix__sommer2022.svg"><img src="svg/dsp_packing_rounding_fix__sommer2022.svg" width="760" alt="DSP 打包的舍入修正电路"></a></p>

> **DSP 打包的舍入修正电路** — Jan Sommer et al., *DSP-Packing: Squeezing Low-precision Arithmetic into FPGA DSP Blocks*, **FPL 2022**，原图 Fig. 3 · [arXiv:2203.11028](https://arxiv.org/abs/2203.11028) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：用额外的硬件实现四舍五入修正，消除位宽打包带来的误差。橙色圆点标出的是各结果位域里假想的小数点位置。  
> 用色：<img src="palette/dsp_packing_rounding_fix__sommer2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/dsp_addition_packing_guardbit__sommer2022.svg"><img src="svg/dsp_addition_packing_guardbit__sommer2022.svg" width="520" alt="带保护位的加法打包"></a></p>

> **带保护位的加法打包** — Jan Sommer et al., *DSP-Packing: Squeezing Low-precision Arithmetic into FPGA DSP Blocks*, **FPL 2022**，原图 Fig. 8 · [arXiv:2203.11028](https://arxiv.org/abs/2203.11028) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：两个窄加法共用一个宽加法器：中间插一位保护位，接住低位那个加法的进位，不让它串进高位那个加法。  
> 用色：<img src="palette/dsp_addition_packing_guardbit__sommer2022.svg" height="28" alt="palette">


---

## 3.2 乘法器：部分积 → 压缩树 → 进位传播加法器

### 知识要点

- **三段式结构**：
  1. **部分积生成（PPG）**：N×N 乘法产生 N 行部分积（与门阵列，或用 Booth 编码减少行数）。
  2. **压缩树（CT）**：把很多行压到只剩两行。基本单元是 **3:2 压缩器**（全加器）和 **2:2 压缩器**（半加器）。
  3. **进位传播加法器（CPA）**：把最后两行加起来，通常用前缀加法器。
- **点图（dot diagram）**是描述前两段的标准画法：每个点是一个比特，同一列的点权重相同；一级压缩画成一层，层与层之间画一条横线。
- **三种压缩策略**（下面第一张图）：
  - **Cascade（级联 / 阵列）**：一行一行加，每次用一条加法链。
  - **Wallace**：每一级都尽可能多地压缩。
  - **Dadda**：每一级只压到刚好满足下一级的高度目标，压缩器最少。
- **FPGA 上的特殊性**：进位链是专用硬连线，行波进位加法器又快又省，所以“用加法链逐行加”在 FPGA 上常常不输给 Wallace / Dadda；用 LUT 实现的压缩器（广义并行计数器 GPC）适合和进位链混用。
- **前缀加法器**：先算每位的生成 `g`、传播 `p`，再用前缀网络合并。前缀网络的节点分两种：同时输出 `G`、`P` 的完整节点，和只输出 `G` 的简化节点。网络的**深度**和**扇出**是一对矛盾。
- **融合 MAC（fused MAC）**：把被累加数直接当作一行并进压缩树，省掉一个独立的加法器和一次进位传播。

### 图：三种压缩策略

<p align="center"><a href="svg/multiplier_cascade_wallace_dadda__doubleduty2025.svg"><img src="svg/multiplier_cascade_wallace_dadda__doubleduty2025.svg" width="600" alt="4-bit 乘法器的 Cascade / Wallace / Dadda 压缩结构"></a></p>

> **4-bit 乘法器的 Cascade / Wallace / Dadda 压缩结构** — Junius Pun et al., *Double Duty: FPGA Architecture to Enable Concurrent LUT and Adder Chain Usage*, **FPL 2025**，原图 Fig. 1 · [arXiv:2507.11709](https://arxiv.org/abs/2507.11709) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：同一个 4 位乘法器的三种压缩方式。蓝色圆角矩形是一条全加器链，黑色胶囊形是一个用 LUT 实现的压缩器，每条横线隔开一级压缩。  
> 用色：<img src="palette/multiplier_cascade_wallace_dadda__doubleduty2025.svg" height="28" alt="palette">


**画法要点**

- 纯黑点 + 两种圈法：**蓝色圆角矩形 = 一条全加器链**，**黑色胶囊形 = 一个 LUT 压缩器**（原图题里的约定）。每个圈圈住它消耗的那些点。
- 每一级压缩之间画一条横线，自上而下就是压缩的时间顺序；三种策略并排，高度差一眼可见。

### 图：三段式结构与前缀加法器

<p align="center"><a href="svg/multiplier_arch_ppg_ct_cpa__ufomac2024.svg"><img src="svg/multiplier_arch_ppg_ct_cpa__ufomac2024.svg" width="520" alt="乘法器结构：部分积生成 + 压缩树 + 进位传播加法器"></a></p>

> **乘法器结构：部分积生成 + 压缩树 + 进位传播加法器** — Dongsheng Zuo et al., *UFO-MAC: A Unified Framework for Optimization of High-Performance Multipliers and Multiply-Accumulators*, **ICCAD 2024**，原图 Fig. 2 · [arXiv:2408.06935](https://arxiv.org/abs/2408.06935) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：乘法器三段式结构的全貌：部分积生成，压缩树（橙框是 2:2 压缩器，蓝框是 3:2 压缩器），最后是由前缀网络构成的进位传播加法器。  
> 用色：<img src="palette/multiplier_arch_ppg_ct_cpa__ufomac2024.svg" height="28" alt="palette">


**画法要点**

- **三个大容器框自上而下**对应三段，每个框右上角用粗体写段名。
- 压缩树里用**彩色圆角框圈住被同一个压缩器消耗的点**（橙 = 2:2，蓝 = 3:2），旁边放一个同色的小图例框，画出该压缩器的门级电路。颜色把“点图里的圈”和“门级电路”对应起来。
- 前缀网络用**小方块节点**：黑色方块是完整节点（算 G 和 P），浅蓝方块是只算 G 的节点，同样各配一个门级图例。

<p align="center"><a href="svg/prefix_adder_transforms__ufomac2024.svg"><img src="svg/prefix_adder_transforms__ufomac2024.svg" width="600" alt="前缀加法器的两种优化变换（深度 / 扇出）"></a></p>

> **前缀加法器的两种优化变换（深度 / 扇出）** — Dongsheng Zuo et al., *UFO-MAC: A Unified Framework for Optimization of High-Performance Multipliers and Multiply-Accumulators*, **ICCAD 2024**，原图 Fig. 9 · [arXiv:2408.06935](https://arxiv.org/abs/2408.06935) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：前缀网络上的两种优化变换：一种用来降低深度，另一种用来降低扇出。  
> 用色：<img src="palette/prefix_adder_transforms__ufomac2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/compressor_interconnect_order__ufomac2024.svg"><img src="svg/compressor_interconnect_order__ufomac2024.svg" width="560" alt="压缩树一列内的互连顺序"></a></p>

> **压缩树一列内的互连顺序** — Dongsheng Zuo et al., *UFO-MAC: A Unified Framework for Optimization of High-Performance Multipliers and Multiply-Accumulators*, **ICCAD 2024**，原图 Fig. 6 · [arXiv:2408.06935](https://arxiv.org/abs/2408.06935) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：压缩树一列之内的互连顺序示例：同一列里的压缩器谁接谁的输出，会影响关键路径的长短。  
> 用色：<img src="palette/compressor_interconnect_order__ufomac2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/fused_mac_arch__ufomac2024.svg"><img src="svg/fused_mac_arch__ufomac2024.svg" width="520" alt="融合 MAC 结构"></a></p>

> **融合 MAC 结构** — Dongsheng Zuo et al., *UFO-MAC: A Unified Framework for Optimization of High-Performance Multipliers and Multiply-Accumulators*, **ICCAD 2024**，原图 Fig. 3 · [arXiv:2408.06935](https://arxiv.org/abs/2408.06935) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：常规 MAC（乘法器后面再接一个累加器）和融合 MAC（把被累加数并进压缩树，只做一次进位传播）的结构对比。  
> 用色：<img src="palette/fused_mac_arch__ufomac2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/multiplier_arch__rlmul2025.svg"><img src="svg/multiplier_arch__rlmul2025.svg" width="520" alt="乘法器结构"></a></p>

> **乘法器结构** — Dongsheng Zuo et al., *RL-MUL 2.0: Multiplier Design Optimization with Parallel Deep Reinforcement Learning and Space Reduction*, **ACM TODAES 2025**，原图 Fig. 1 · [arXiv:2404.00639](https://arxiv.org/abs/2404.00639) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：另一篇论文画的乘法器结构：左边是部分积生成、压缩树、最终加法器三步流程，右边配了对应的点图。  
> 用色：<img src="palette/multiplier_arch__rlmul2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/compressor_tree_representation__rlmul2025.svg"><img src="svg/compressor_tree_representation__rlmul2025.svg" width="600" alt="压缩树的矩阵 / 张量表示"></a></p>

> **压缩树的矩阵 / 张量表示** — Dongsheng Zuo et al., *RL-MUL 2.0: Multiplier Design Optimization with Parallel Deep Reinforcement Learning and Space Reduction*, **ACM TODAES 2025**，原图 Fig. 3 · [arXiv:2404.00639](https://arxiv.org/abs/2404.00639) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：压缩树的两种数字化表示：矩阵表示记录每一列用了几个压缩器，张量表示再加上“第几级”这一维；右边是对应的点图。  
> 用色：<img src="palette/compressor_tree_representation__rlmul2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/mac_architectures__rlmul2025.svg"><img src="svg/mac_architectures__rlmul2025.svg" width="640" alt="MAC 结构（分离式与融合式）"></a></p>

> **MAC 结构（分离式与融合式）** — Dongsheng Zuo et al., *RL-MUL 2.0: Multiplier Design Optimization with Parallel Deep Reinforcement Learning and Space Reduction*, **ACM TODAES 2025**，原图 Fig. 4 · [arXiv:2404.00639](https://arxiv.org/abs/2404.00639) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：几种 MAC 结构的对比：累加器接在乘法器之后，或者把累加并进压缩树。  
> 用色：<img src="palette/mac_architectures__rlmul2025.svg" height="28" alt="palette">


### 图：展开乘法的压缩级

<p align="center"><a href="svg/unrolled_multiplier_reduction__doubleduty2025.svg"><img src="svg/unrolled_multiplier_reduction__doubleduty2025.svg" width="560" alt="6x6 展开乘法及其压缩级"></a></p>

> **6x6 展开乘法及其压缩级** — Junius Pun et al., *Double Duty: FPGA Architecture to Enable Concurrent LUT and Adder Chain Usage*, **FPL 2025**，原图 Fig. 4 · [arXiv:2507.11709](https://arxiv.org/abs/2507.11709) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：一个 6×6 展开乘法的例子：乘数已知时，各级压缩里会出现重复的加法链；图中逐级标出了每一级压缩的强度。  
> 用色：<img src="palette/unrolled_multiplier_reduction__doubleduty2025.svg" height="28" alt="palette">


---

## 3.3 MAC 与 PE：LUT 乘法、位串行与位并行

### 知识要点

- **用 LUT 做乘法**：权重是常数时，乘积的每一位只是激活值各位的布尔函数，可以直接写进 LUT 的 INIT。一个 LUT6_2 内部是两个共享输入的 LUT5，能同时出两位结果。图中 4 位激活 `A[3:0]` 加一位 `WS` 信号作为 LUT5 的 5 个输入，第 6 个输入接常数 `1` 以启用双输出，4 个 LUT6_2 给出 8 位乘积 `O0–O7`。
- **可拆分乘法器（BitBrick 思路）**：把乘法器拆成若干个 2 位 × 2 位的小乘法器，再用移位加法按需拼成 2 / 4 / 8 位乘法，一个 PE 支持多种精度。
- **位串行 vs 位并行**：位串行每拍处理一位，硬件小、精度可变，但要多拍；位并行一拍算完。部分和的合并方式也有两种：各算各的、最后用加法树合并（原图称 Sum-Apart），或不设加法树、直接合在一起累加（Sum-Together）。

### 图

<p align="center"><a href="svg/lut_multiplication__lutmul2025.svg"><img src="svg/lut_multiplication__lutmul2025.svg" width="560" alt="用查找表实现乘法"></a></p>

> **用查找表实现乘法** — Yanyue Xie et al., *LUTMUL: Exceed Conventional FPGA Roofline Limit by LUT-based Efficient Multiplication for Neural Network Inference*, **ASP-DAC 2025**，原图 Fig. 5 · [arXiv:2411.11852](https://arxiv.org/abs/2411.11852) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：用 LUT6_2 原语实现乘法：把权重和 4 位激活的乘积表写进 LUT 的 INIT，4 个 LUT6_2 的 8 个输出拼成 8 位乘积。原图题说明图中嵌入的是两个示例权重的乘积。  
> 用色：纯黑白灰


**画法要点**

- **器件原语的画法**：外框写原语名和编号（`LUT6_2 #3`），框内画出内部的两个 LUT5 和输出选择器，框底写配置值 `INIT=64'h…`。信号名用 Verilog 写法（`A[3:0]`、`1'b1`），位宽用斜线加数字。
- 全图黑白，四个原语用完全相同的版式排成 2×2，只有 INIT 和输出编号不同。

<p align="center"><a href="svg/mac_pe_bitbrick__mixedprec2022.svg"><img src="svg/mac_pe_bitbrick__mixedprec2022.svg" width="600" alt="常规 MAC PE 与可分部分积 MAC PE"></a></p>

> **常规 MAC PE 与可分部分积 MAC PE** — Cecilia Latotzke, Tim Ciesielski, Tobias Gemmeke, *Design of High-Throughput Mixed-Precision CNN Accelerators on FPGA*, **FPL 2022**，原图 Fig. 1 · [arXiv:2208.04854](https://arxiv.org/abs/2208.04854) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：输入字长 4 位时的两种 MAC PE：(a) 常规乘法器，(b) 把部分积生成拆成 2 位乘 2 位的小块，可以重组成不同精度。  
> 用色：纯黑白灰


<p align="center"><a href="svg/pe_bitserial_vs_parallel__mixedprec2022.svg"><img src="svg/pe_bitserial_vs_parallel__mixedprec2022.svg" width="640" alt="PE 设计选项：位串行 / 位并行"></a></p>

> **PE 设计选项：位串行 / 位并行** — Cecilia Latotzke, Tim Ciesielski, Tobias Gemmeke, *Design of High-Throughput Mixed-Precision CNN Accelerators on FPGA*, **FPL 2022**，原图 Fig. 4 · [arXiv:2208.04854](https://arxiv.org/abs/2208.04854) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：PE 的几种设计选项：输入按位串行还是位并行处理；部分和用加法树合并（Sum-Apart），还是不设加法树（Sum-Together）。  
> 用色：纯黑白灰


---

## 3.4 常数乘法与加法器图

### 知识要点

- **常数乘法不需要乘法器**：`x × c` 可以拆成若干次“移位后相加 / 相减”。用 CSD（规范有符号数）表示常数可以让非零位最少，加法器也最少。
- **多常数乘法（MCM）**：同一个输入乘多个常数时，中间结果可以共享。
- **常数矩阵-向量乘（CMVM）**：`y = M x`，`M` 是常数矩阵。全连接层的权重固定后就是这个问题，这也是第 5 层“全展开”网络的核心运算。
- **公共子表达式消除（CSE）**：在所有输出的表达式里找重复出现的两项组合（如 `x0 + x3`），只算一次，到处复用。
- **加法器图（adder graph）**：结果的标准表示。节点是加法器 / 减法器，边表示输入，边上的移位量和符号决定系数。

### 图

<p align="center"><a href="svg/cmvm_adder_graph__da4ml2025.svg"><img src="svg/cmvm_adder_graph__da4ml2025.svg" width="680" alt="优化前后的加法器图"></a></p>

> **优化前后的加法器图** — Chang Sun et al., *da4ml: Distributed Arithmetic for Real-time Neural Networks on FPGAs*, **ACM TRETS 2026**，原图 Fig. 4 · [arXiv:2507.04535](https://arxiv.org/abs/2507.04535) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：H.264 变换矩阵的加法器图：优化前要 12 个加法器，优化后只要 8 个。方块是加法器或减法器，边的颜色表示系数的符号和大小。  
> 用色：<img src="palette/cmvm_adder_graph__da4ml2025.svg" height="28" alt="palette">


**画法要点**

- **节点形状区分角色**：圆 = 输入 / 输出，方块 = 加法器（`+`）或减法器（`−`）。
- **边的颜色编码系数**：浅红 = ×1，深红 = ×2，浅蓝 = ×(−1)，深蓝 = ×(−2)。正负用冷暖色、大小用深浅，是典型的“发散型”配色，右侧给出图例。
- 优化前后**左右并排**，中间一个粗箭头；加法器从 12 个减到 8 个，不用读数字就能看出右图更稀疏。

<p align="center"><a href="svg/cmvm_cse_example__da4ml2025.svg"><img src="svg/cmvm_cse_example__da4ml2025.svg" width="700" alt="公共子表达式消除示例（H.264 常数矩阵）"></a></p>

> **公共子表达式消除示例（H.264 常数矩阵）** — Chang Sun et al., *da4ml: Distributed Arithmetic for Real-time Neural Networks on FPGAs*, **ACM TRETS 2026**，原图 Fig. 3 · [arXiv:2507.04535](https://arxiv.org/abs/2507.04535) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：第二阶段的公共子表达式消除。同色的框圈出重复出现的两项组合，出现次数最多的（如 x0 + x3）先实现；每一步被消掉的部分用底色标出。  
> 用色：<img src="palette/cmvm_cse_example__da4ml2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/cmvm_decompose_graph__da4ml2025.svg"><img src="svg/cmvm_decompose_graph__da4ml2025.svg" width="520" alt="常数矩阵分解得到的图（CMVM 第一阶段）"></a></p>

> **常数矩阵分解得到的图（CMVM 第一阶段）** — Chang Sun et al., *da4ml: Distributed Arithmetic for Real-time Neural Networks on FPGAs*, **ACM TRETS 2026**，原图 Fig. 2 · [arXiv:2507.04535](https://arxiv.org/abs/2507.04535) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：算法的第一阶段：把常数矩阵的各列看成图的顶点，边权是把一列变成另一列需要多少个非零数字，然后取最小生成树（彩色边）来分解矩阵。  
> 用色：<img src="palette/cmvm_decompose_graph__da4ml2025.svg" height="28" alt="palette">


---

## 3.5 CORDIC

### 知识要点

- **原理**：用一串“移位 + 加减”逼近旋转，每次迭代只需两个移位器、三个加减法器和一张小表：
  `x' = x − d·y·2^-i`，`y' = y + d·x·2^-i`，`z' = z − d·θi`。
- **三种模式**：圆周模式算 sin / cos / 模与相位；**线性模式**算乘法和除法，所以可以拿来做 MAC；双曲模式算 exp、tanh、sigmoid，可用来实现激活函数。
- **两种实现**：迭代式（一级硬件反复用，面积小，迭代次数可在运行时调节以换精度）和展开流水式（每次迭代一级，吞吐高）。

### 图

<p align="center"><a href="svg/cordic_iterative_mac__corvet2026.svg"><img src="svg/cordic_iterative_mac__corvet2026.svg" width="480" alt="迭代式 CORDIC MAC（迭代深度可运行时配置）"></a></p>

> **迭代式 CORDIC MAC（迭代深度可运行时配置）** — Sonu Kumar et al., *CORVET: A CORDIC-Powered, Resource-Frugal Mixed-Precision Vector Processing Engine for High-Throughput AIoT applications*, **IEEE TC 2026**，原图 Fig. 5 · [arXiv:2602.19268](https://arxiv.org/abs/2602.19268) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：迭代式 CORDIC 乘加单元：X、Y、Z 三路各有输入选择器、寄存器和加减器，一级硬件反复迭代，迭代次数可以在运行时配置。  
> 用色：<img src="palette/cordic_iterative_mac__corvet2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/cordic_vector_engine__corvet2026.svg"><img src="svg/cordic_vector_engine__corvet2026.svg" width="560" alt="基于 CORDIC 的向量引擎框图"></a></p>

> **基于 CORDIC 的向量引擎框图** — Sonu Kumar et al., *CORVET: A CORDIC-Powered, Resource-Frugal Mixed-Precision Vector Processing Engine for High-Throughput AIoT applications*, **IEEE TC 2026**，原图 Fig. 1 · [arXiv:2602.19268](https://arxiv.org/abs/2602.19268) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：以 CORDIC 向量引擎为核心的轻量级加速器框图，可以看到控制、存储和向量运算几部分之间的关系。  
> 用色：<img src="palette/cordic_vector_engine__corvet2026.svg" height="28" alt="palette">


---

## 3.6 硬核级联与布局

### 知识要点

- DSP、BRAM、URAM 都有**专用级联线**（如 DSP 的 `PCOUT → PCIN`），只连同一列里相邻的硬核。用好级联线可以把一串乘加做成不占通用布线的高速链路。
- 代价是**布局受限**：级联的硬核必须按列连续摆放。面向 FPGA 优化的脉动阵列要先决定硬核怎么摆，再让逻辑去就它；必要时用 floorplan 约束避免跨越不相关的硬核。

### 图

<p align="center"><a href="svg/systolic_conv_block_cascade__rapidlayout2020.svg"><img src="svg/systolic_conv_block_cascade__rapidlayout2020.svg" width="640" alt="FPGA 优化脉动阵列的卷积单元（URAM / BRAM / DSP 级联）"></a></p>

> **FPGA 优化脉动阵列的卷积单元（URAM / BRAM / DSP 级联）** — Niansong Zhang, Xiang Chen, Nachiket Kapre, *RapidLayout: Fast Hard Block Placement of FPGA-optimized Systolic Arrays using Evolutionary Algorithms*, **FPL 2020**，原图 Fig. 1 · [arXiv:2002.06998](https://arxiv.org/abs/2002.06998) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：面向 FPGA 优化的脉动阵列里的一个卷积单元，由 URAM、RAMB18、DSP48 三类硬核组成；加粗的箭头是硬核之间的专用级联线。  
> 用色：<img src="palette/systolic_conv_block_cascade__rapidlayout2020.svg" height="28" alt="palette">


**画法要点**

- **一种硬核一种颜色**：URAM 淡紫、RAMB18 红、DSP48 黄绿，色块里直接写原语名。
- **级联链路用粗黑箭头**，普通连线用细线，位宽用斜线加数字；原图题里也说明了“级联链路加粗”。
- 两个相同的子模块上下重复，各用一个灰色圆角框圈住，一眼能看出层次。

<p align="center"><a href="svg/hardblock_floorplan_block__rapidlayout2020.svg"><img src="svg/hardblock_floorplan_block__rapidlayout2020.svg" width="520" alt="单个卷积块的硬核布局可视化"></a></p>

> **单个卷积块的硬核布局可视化** — Niansong Zhang, Xiang Chen, Nachiket Kapre, *RapidLayout: Fast Hard Block Placement of FPGA-optimized Systolic Arrays using Evolutionary Algorithms*, **FPL 2020**，原图 Fig. 4 · [arXiv:2002.06998](https://arxiv.org/abs/2002.06998) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：单个卷积块里各硬核的摆放位置。彩色竖条是 DSP48、BRAM、URAM 所在的列，灰色区域是包住所有硬核和连线的外接多边形。  
> 用色：<img src="palette/hardblock_floorplan_block__rapidlayout2020.svg" height="28" alt="palette">


<p align="center"><a href="svg/hardblock_floorplan__imagine2024.svg"><img src="svg/hardblock_floorplan__imagine2024.svg" width="640" alt="通过 floorplan 避免跨越硬核"></a></p>

> **通过 floorplan 避免跨越硬核** — MD Arafat Kabir et al., *IMAGine: An In-Memory Accelerated GEMV Engine Overlay*, **FPL 2024**，原图 Fig. 5 · [arXiv:2410.04367](https://arxiv.org/abs/2410.04367) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：用 floorplan 约束避免逻辑跨越不相关的硬核：(a) 约束前的布局和连线，(b) 加上的 floorplan，(c) 最终设计的布局和连线。这张图是工具截图，属于位图。  
> 用色：<img src="palette/hardblock_floorplan__imagine2024.svg" height="28" alt="palette">


---

## 3.7 其他运算引擎

### BRAM 存内的矩阵-向量乘

<p align="center"><a href="svg/pim_gemv_tile_arch__imagine2024.svg"><img src="svg/pim_gemv_tile_arch__imagine2024.svg" width="640" alt="BRAM 存内 GEMV 引擎的系统与 tile 结构"></a></p>

> **BRAM 存内 GEMV 引擎的系统与 tile 结构** — MD Arafat Kabir et al., *IMAGine: An In-Memory Accelerated GEMV Engine Overlay*, **FPL 2024**，原图 Fig. 2 · [arXiv:2410.04367](https://arxiv.org/abs/2410.04367) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：BRAM 存内的矩阵-向量乘引擎：(a) 数据和指令怎样流过整个引擎，(b) 在一个 tile 内部怎样流动。  
> 用色：<img src="palette/pim_gemv_tile_arch__imagine2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/pim_gemv_controller__imagine2024.svg"><img src="svg/pim_gemv_controller__imagine2024.svg" width="640" alt="GEMV 控制器与 PIM 单元结构"></a></p>

> **GEMV 控制器与 PIM 单元结构** — MD Arafat Kabir et al., *IMAGine: An In-Memory Accelerated GEMV Engine Overlay*, **FPL 2024**，原图 Fig. 3 · [arXiv:2410.04367](https://arxiv.org/abs/2410.04367) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：(a) 矩阵-向量乘控制器的结构，(b) 改造后的存内计算单元。  
> 用色：<img src="palette/pim_gemv_controller__imagine2024.svg" height="28" alt="palette">


### 同态加密加速器（多项式运算流水）

<p align="center"><a href="svg/fhe_ntt_pipeline__matcha2022.svg"><img src="svg/fhe_ntt_pipeline__matcha2022.svg" width="640" alt="同态加密加速器的流水硬件"></a></p>

> **同态加密加速器的流水硬件** — Lei Jiang, Qian Lou, Nrushad Joshi, *MATCHA: A Fast and Energy-Efficient Accelerator for Fully Homomorphic Encryption over the Torus*, **DAC 2022**，原图 Fig. 6 · [arXiv:2202.08814](https://arxiv.org/abs/2202.08814) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：同态加密加速器里自举运算的流水安排：(a) 计算流程，(b) 流水各级分别在做什么。  
> 用色：纯黑白灰


<p align="center"><a href="svg/fhe_accel_arch__matcha2022.svg"><img src="svg/fhe_accel_arch__matcha2022.svg" width="640" alt="加速器总体结构（存储控制 / 地址生成 / 蝶形单元）"></a></p>

> **加速器总体结构（存储控制 / 地址生成 / 蝶形单元）** — Lei Jiang, Qian Lou, Nrushad Joshi, *MATCHA: A Fast and Energy-Efficient Accelerator for Fully Homomorphic Encryption over the Torus*, **DAC 2022**，原图 Fig. 7 · [arXiv:2202.08814](https://arxiv.org/abs/2202.08814) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：加速器的总体结构和内部的两种运算核。图中缩写：mem. ctrl 存储控制，addr gen. 地址生成，twid 旋转因子，butt. 蝶形单元，shift. 移位器。  
> 用色：纯黑白灰


---

## 本层还缺什么

- **进位链加法器 / 三元加法器在 slice 内的映射、Booth 乘法器、Karatsuba、除法器与开方、FFT 蝶形、FIR / 分布式算法、浮点运算单元**：这一轮没有找到合适的 CC 许可矢量原图。
- 经典论文里的对应图见 [仅索引清单](../INDEX_ONLY.md#第3层--fpga-运算结构)。
