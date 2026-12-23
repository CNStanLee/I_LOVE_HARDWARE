<!-- 本文件由 tools/build.pl 根据同目录的 notes.md 生成；请改 notes.md 后重新运行 perl tools/build.pl -->

# 第4层 · 神经网络加速器结构

神经网络加速器里反复出现的结构：三类基本架构、脉动阵列与各种“驻留”数据流、流式（dataflow）加速器、指令驱动的 overlay / NPU、Transformer 加速器。
本页的图来自 MICRO、HPCA、ASPLOS、DAC、ICCAD、FPGA、FCCM、FPL 等论文的作者原图。

**目录**：[4.1 三类架构](#41-三类基本架构) · [4.2 脉动阵列](#42-脉动阵列与谁驻留) · [4.3 流式加速器](#43-流式数据流加速器) · [4.4 Overlay / NPU](#44-overlay--npu指令驱动) · [4.5 Transformer](#45-transformer-加速器) · [4.6 芯片实例](#46-芯片实例)

---

## 4.1 三类基本架构

### 知识要点

- 按**运算单元怎么组织**分：
  - **点积式（dot-product）**：一排乘法器 + 一棵加法树，操作数从缓冲广播到每个乘法器。
  - **脉动阵列（systolic array）**：PE 排成网格，操作数每拍在相邻 PE 之间传一格，一份数据被沿途所有 PE 复用，对存储带宽的需求最低。
  - **空间阵列（spatial array）**：每个 PE 自带较大的本地存储和控制，更灵活，互连也更贵。
- 按**控制方式**分：
  - **指令驱动（overlay / NPU）**：固定的数据通路，由指令流配置每一步做什么，换模型不用重新综合。
  - **流式 / 数据流（dataflow）**：每一层（甚至每个算子）有自己的专用硬件，层间用流接口和 FIFO 相连，数据来了就算，没有全局控制器。
  - **单计算引擎分时复用**：一个大的卷积 / 矩阵乘引擎，各层轮流使用。

### 图

<p align="center"><a href="svg/accel_arch_operand_reuse__s2ta2022.svg"><img src="svg/accel_arch_operand_reuse__s2ta2022.svg" width="720" alt="常见加速器结构对比（点积 / 脉动阵列 / 张量 PE）"></a></p>

> **常见加速器结构对比（点积 / 脉动阵列 / 张量 PE）** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，源码包内的图（arXiv 版正文未使用） · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：三类常见加速器结构在“操作数复用”上的差别：左边点积式，中间脉动阵列，右边空间阵列。  
> 用色：<img src="palette/accel_arch_operand_reuse__s2ta2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/dataflow_accel_pattern__streamtensor2025.svg"><img src="svg/dataflow_accel_pattern__streamtensor2025.svg" width="680" alt="数据流加速器的计算模式"></a></p>

> **数据流加速器的计算模式** — Hanchen Ye, Deming Chen, *StreamTensor: Make Tensors Stream in Dataflow Accelerators for LLMs*, **MICRO 2025**，原图 Fig. 1 · [arXiv:2509.13694](https://arxiv.org/abs/2509.13694) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：数据流加速器的计算模式示意：算子之间用流连接，数据一边流动一边被处理。  
> 用色：<img src="palette/dataflow_accel_pattern__streamtensor2025.svg" height="28" alt="palette">


---

## 4.2 脉动阵列与“谁驻留”

### 知识要点

- **PE 的基本构成**：一个乘法器、一个加法器、几个寄存器（暂存输入、权重、部分和）。
- **“驻留”（stationary）分类法**：看哪一种数据留在 PE 里不动，哪一种在流动。
  - **权重驻留（WS）**：权重留在 PE，输入滑过阵列，部分和向下逐级累加。
  - **输出驻留（OS）**：部分和留在 PE 内累加，输入和权重流动。
  - **输入驻留（IS）**：输入留在 PE，权重流动。
  - **行驻留（RS）**：以“行”为单位处理，权重行沿水平方向广播，输入行沿对角线方向广播，部分和沿竖直方向累加。
- 用脉动阵列做矩阵乘 `C = A × B` 的经典排法：`A` 的元素向右传，`B` 的元素向下传，每个 PE 内累加 `C[i][j]`。
- 选哪种数据流取决于哪种数据最大、最值得复用；它直接决定存储访问次数和寄存器数量。

### 图：权重驻留脉动阵列（卷积）

<p align="center"><a href="svg/systolic_weight_stationary__trim2025.svg"><img src="svg/systolic_weight_stationary__trim2025.svg" width="640" alt="权重驻留（WS）脉动阵列"></a></p>

> **权重驻留（WS）脉动阵列** — Cristian Sestito, Shady Agwa, Themis Prodromakis, *TrIM, Triangular Input Movement Systolic Array for Convolutional Neural Networks: Dataflow and Analytical Modelling*, **IEEE TCAS-AI 2025**，原图 Fig. 2 · [arXiv:2408.01254](https://arxiv.org/abs/2408.01254) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：权重驻留脉动阵列：输入从左向右移动，部分和自上而下累加，FIFO 负责在时间上对齐。(b) 用 5×5 输入、3×3 卷积核的例子说明数据怎样重排，红色是重复出现的冗余数据。  
> 用色：<img src="palette/systolic_weight_stationary__trim2025.svg" height="28" alt="palette">


**画法要点**

- **上半部分是结构，下半部分是数据**：(a) 画 PE 阵列和一个 PE 的放大细节，(b) 用编号方格说明输入特征图和卷积核在这种数据流下要怎样重排。
- PE 用**带下标的小方块**（`PE₀,₀`）排成网格，省略号表示规模可变；阵列左侧、下方的 FIFO 画成**分格的长条**。
- **虚线放大引线**把一个 PE 连到右侧的细节图：细节图里寄存器是浅蓝小方块，乘法、加法是圆内 `×`、`+`。
- **红色只用来标数据通路上的关键信号**（input、psum），其余连线全黑。
- 下方的方格里，重排后**冗余（重复出现）的数据用红色粗体**数字标出；输入特征图浅绿、卷积核浅粉。

<p align="center"><a href="svg/conv_layer_example__trim2025.svg"><img src="svg/conv_layer_example__trim2025.svg" width="520" alt="卷积层运算示意"></a></p>

> **卷积层运算示意** — Cristian Sestito, Shady Agwa, Themis Prodromakis, *TrIM, Triangular Input Movement Systolic Array for Convolutional Neural Networks: Dataflow and Analytical Modelling*, **IEEE TCAS-AI 2025**，原图 Fig. 1 · [arXiv:2408.01254](https://arxiv.org/abs/2408.01254) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：卷积层运算示意：(a) N 个三维卷积核作用在 M 个输入特征图上，得到 N 个输出特征图；(b) 一个 5×5 输入和 3×3 卷积核做二维卷积的例子。  
> 用色：<img src="palette/conv_layer_example__trim2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/systolic_row_stationary__trim2025.svg"><img src="svg/systolic_row_stationary__trim2025.svg" width="600" alt="行驻留（RS）脉动阵列"></a></p>

> **行驻留（RS）脉动阵列** — Cristian Sestito, Shady Agwa, Themis Prodromakis, *TrIM, Triangular Input Movement Systolic Array for Convolutional Neural Networks: Dataflow and Analytical Modelling*, **IEEE TCAS-AI 2025**，原图 Fig. 3 · [arXiv:2408.01254](https://arxiv.org/abs/2408.01254) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：行驻留脉动阵列（3×3 个 PE）：权重行水平广播，输入行沿对角线广播，部分和竖直累加。(b) 列出了每个 PE 在各拍做的乘法。  
> 用色：<img src="palette/systolic_row_stationary__trim2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/systolic_triangular_input_movement__trim2025.svg"><img src="svg/systolic_triangular_input_movement__trim2025.svg" width="640" alt="TrIM：三角形输入移动的脉动阵列与数据流"></a></p>

> **TrIM：三角形输入移动的脉动阵列与数据流** — Cristian Sestito, Shady Agwa, Themis Prodromakis, *TrIM, Triangular Input Movement Systolic Array for Convolutional Neural Networks: Dataflow and Analytical Modelling*, **IEEE TCAS-AI 2025**，原图 Fig. 5 · [arXiv:2408.01254](https://arxiv.org/abs/2408.01254) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：TrIM 结构：3×3 个 PE 加两个移位寄存器缓冲，让输入沿三角形的路径移动。(b) 逐拍列出每个 PE 的运算：蓝色是从外部新取的输入，红色是从右向左复用的，橙色是沿对角线复用的，绿色是加法树的输出。  
> 用色：<img src="palette/systolic_triangular_input_movement__trim2025.svg" height="28" alt="palette">


### 图：输入驻留 / 输出驻留，及其在注意力计算里的应用

<p align="center"><a href="svg/dataflow_input_vs_output_stationary__vitality2023.svg"><img src="svg/dataflow_input_vs_output_stationary__vitality2023.svg" width="680" alt="稠密矩阵乘的两种数据流：输入驻留 / 输出驻留"></a></p>

> **稠密矩阵乘的两种数据流：输入驻留 / 输出驻留** — Jyotikrishna Dass et al., *ViTALiTy: Unifying Low-rank and Sparse Approximation for Vision Transformer Acceleration with a Linear Taylor Attention*, **HPCA 2023**，原图 Fig. 8 · [arXiv:2211.05109](https://arxiv.org/abs/2211.05109) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稠密矩阵乘的两种数据流：(a) 输入驻留，部分和向下逐级累加；(b) 输出驻留，部分和在 PE 内部累加。  
> 用色：<img src="palette/dataflow_input_vs_output_stationary__vitality2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/systolic_g_stationary_dataflow__vitality2023.svg"><img src="svg/systolic_g_stationary_dataflow__vitality2023.svg" width="680" alt="脉动阵列的两种候选数据流"></a></p>

> **脉动阵列的两种候选数据流** — Jyotikrishna Dass et al., *ViTALiTy: Unifying Low-rank and Sparse Approximation for Vision Transformer Acceleration with a Linear Taylor Attention*, **HPCA 2023**，原图 Fig. 9 · [arXiv:2211.05109](https://arxiv.org/abs/2211.05109) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：同一个脉动阵列上的两种候选数据流，区别在于让哪一个中间矩阵留在 PE 里不动。  
> 用色：<img src="palette/systolic_g_stationary_dataflow__vitality2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/attention_input_stationary__swat2022.svg"><img src="svg/attention_input_stationary__swat2022.svg" width="600" alt="输入驻留数据流"></a></p>

> **输入驻留数据流** — Zhenyu Bai et al., *SWAT: Scalable and Efficient Window Attention-based Transformers Acceleration on FPGAs*, **DAC 2022**，原图 Fig. 5 · [arXiv:2405.17025](https://arxiv.org/abs/2405.17025) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：窗口注意力计算采用的输入驻留数据流。  
> 用色：<img src="palette/attention_input_stationary__swat2022.svg" height="28" alt="palette">


### 图：脉动阵列做 GEMM，及阵列的稀疏 / 低功耗变体

<p align="center"><a href="svg/systolic_gemm_2d__sst2025.svg"><img src="svg/systolic_gemm_2d__sst2025.svg" width="680" alt="2D 脉动 GEMM：稠密实现与稀疏模式动态配置"></a></p>

> **2D 脉动 GEMM：稠密实现与稀疏模式动态配置** — Endri Taka et al., *Systolic Sparse Tensor Slices: FPGA Building Blocks for Sparse and Dense AI Acceleration*, **FPGA 2025**，原图 Fig. 4 · [arXiv:2502.03763](https://arxiv.org/abs/2502.03763) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：二维脉动阵列做矩阵乘：(a) 稠密实现，(b) 运行时在各种稀疏模式之间切换的配置。  
> 用色：<img src="palette/systolic_gemm_2d__sst2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/pg_systolic_dataflow__regate2025.svg"><img src="svg/pg_systolic_dataflow__regate2025.svg" width="480" alt="电源门控脉动阵列的数据流"></a></p>

> **电源门控脉动阵列的数据流** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 13 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：阵列的一个维度没有用满时，电源门控的脉动阵列怎样工作。图例区分了已关断、正在关断、计算中、空闲、正在上电几种状态的 PE。  
> 用色：<img src="palette/pg_systolic_dataflow__regate2025.svg" height="28" alt="palette">


---

## 4.3 流式（数据流）加速器

### 知识要点

- **行缓冲（line buffer）**：像素按行流入时，K×K 卷积需要同时看到 K 行。只缓存 (K−1) 行加当前的 K 个像素，就能每拍给出一个完整窗口，不需要整幅图的存储。
- **层流水**：每层一个专用模块，模块之间用流接口直连，整个网络是一条长流水线，吞吐高、延迟低，代价是资源随网络深度增长。
- **路径平衡**：有跳连（残差）时，两条路径的延迟不同，短的那条必须插 FIFO，否则会死锁或卡顿。FIFO 深度是流式设计里最容易出错的参数。
- **流水粒度**：
  - **粗粒度**：以层为单位，层间用乒乓缓冲（PIPO）整块交接，缓冲大。
  - **细粒度**：以算子为单位，算子间用小 FIFO 逐元素传递，缓冲小但控制分散。
  - **混合粒度**：两者结合。

### 图：行缓冲结构

<p align="center"><a href="svg/stream_line_buffer_arch__aocstream2023.svg"><img src="svg/stream_line_buffer_arch__aocstream2023.svg" width="560" alt="基于流的行缓冲（line buffer）结构"></a></p>

> **基于流的行缓冲（line buffer）结构** — Hyeong-Ju Kang, *AoCStream: All-on-Chip CNN Accelerator With Stream-Based Line-Buffer Architecture*, **FPGA 2023 (poster)**，原图 Fig. 3 · [arXiv:2212.11438](https://arxiv.org/abs/2212.11438) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：流式行缓冲结构：底部是逐层串联的流水，放大的那一层里有 (K−1) 行的行缓冲、权重缓冲、一组 PE、累加缓冲和输出单元。  
> 用色：纯黑白灰


**画法要点**

- **“一行方框 + 气泡放大”**：底部一排 `Layer 0 block → Layer 1 block → …` 表示层流水；用一个对话气泡形的大框从其中一层“拉出”内部结构。
- 行缓冲画成一条**细格子带**，当前卷积窗口用**粗黑框**圈出来。
- PE 画成**多层叠放的卡片**，表示“有很多个一样的”；数据总线用**空心粗箭头**，单根信号用细箭头。
- 全图黑白，是最朴素、也最不容易出错的框图风格。

### 图：分层放大的总览图

<p align="center"><a href="svg/vit_accel_overview__hgpipe2024.svg"><img src="svg/vit_accel_overview__hgpipe2024.svg" width="640" alt="全流水 ViT 加速器总览"></a></p>

> **全流水 ViT 加速器总览** — Qingyu Guo et al., *HG-PIPE: Vision Transformer Acceleration with Hybrid-Grained Pipeline*, **ICCAD 2024**，原图 Fig. 4 · [arXiv:2407.17879](https://arxiv.org/abs/2407.17879) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：三级放大的总览图：FPGA 级（处理器、DMA 和流水主体），块间级（注意力和 MLP 模块之间的 FIFO 与残差连接），块内级（LayerNorm、矩阵乘、GeLU 等算子和各自的控制器）。  
> 用色：<img src="palette/vit_accel_overview__hgpipe2024.svg" height="28" alt="palette">


**画法要点**

- **三级放大**：FPGA 级 → 块间（Inter-Block）级 → 块内（Intra-Block）级，从左到右，每一级底部写级别名称；相邻两级之间用**虚线梯形**连接“被放大的小框”和“放大后的大框”。
- 放大后的面板底色与被放大的小框同色（灰蓝 → 灰蓝，浅蓝 → 浅蓝），读者不会连错。
- FIFO 画成“中间一道横线的小矩形”，加法画成圆内十字；跳连画成绕到左侧的回线。
- 配色是 draw.io 默认色板里的浅蓝、浅红、浅灰，线条为深蓝灰色。

<p align="center"><a href="svg/pipeline_coarse_vs_fine__hgpipe2024.svg"><img src="svg/pipeline_coarse_vs_fine__hgpipe2024.svg" width="640" alt="粗粒度与细粒度流水对比"></a></p>

> **粗粒度与细粒度流水对比** — Qingyu Guo et al., *HG-PIPE: Vision Transformer Acceleration with Hybrid-Grained Pipeline*, **ICCAD 2024**，原图 Fig. 2a · [arXiv:2407.17879](https://arxiv.org/abs/2407.17879) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：粗粒度流水和细粒度流水在时间轴上的对比：粗粒度按整块数据交接，细粒度逐元素流动，各级重叠得更紧。  
> 用色：<img src="palette/pipeline_coarse_vs_fine__hgpipe2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/hybrid_grained_hw_view__hgpipe2024.svg"><img src="svg/hybrid_grained_hw_view__hgpipe2024.svg" width="680" alt="混合粒度流水的硬件视图"></a></p>

> **混合粒度流水的硬件视图** — Qingyu Guo et al., *HG-PIPE: Vision Transformer Acceleration with Hybrid-Grained Pipeline*, **ICCAD 2024**，原图 Fig. 7 · [arXiv:2407.17879](https://arxiv.org/abs/2407.17879) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：混合粒度流水的硬件视图：各个算子模块按什么粒度衔接，缓冲放在哪里。  
> 用色：<img src="palette/hybrid_grained_hw_view__hgpipe2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/mha_dataflow__hgpipe2024.svg"><img src="svg/mha_dataflow__hgpipe2024.svg" width="720" alt="多头注意力模块的数据流设计"></a></p>

> **多头注意力模块的数据流设计** — Qingyu Guo et al., *HG-PIPE: Vision Transformer Acceleration with Hybrid-Grained Pipeline*, **ICCAD 2024**，原图 Fig. 5 · [arXiv:2407.17879](https://arxiv.org/abs/2407.17879) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：多头注意力模块的数据流设计：把注意力计算拆成几个阶段，阶段之间用流和缓冲衔接。  
> 用色：<img src="palette/mha_dataflow__hgpipe2024.svg" height="28" alt="palette">


### 图：路径平衡、循环结构、整体数据流

<p align="center"><a href="svg/dataflow_path_balancing__hida2024.svg"><img src="svg/dataflow_path_balancing__hida2024.svg" width="520" alt="数据流路径平衡（token buffer / FIFO）"></a></p>

> **数据流路径平衡（token buffer / FIFO）** — Hanchen Ye, Hyegang Jun, Deming Chen, *HIDA: A Hierarchical Dataflow Compiler for High-Level Synthesis*, **ASPLOS 2024**，原图 Fig. 8 · [arXiv:2311.03379](https://arxiv.org/abs/2311.03379) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：平衡数据通路：(a) 原始调度，(b)(c) 两种优化后的调度。虚线框是 1 位的 token 缓冲；太深的 FIFO 放到片外存储里，经 AXI 访问。  
> 用色：<img src="palette/dataflow_path_balancing__hida2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/lstm_scan_operator__finngl2025.svg"><img src="svg/lstm_scan_operator__finngl2025.svg" width="640" alt="用 Scan 算子表达 LSTM 的循环状态计算"></a></p>

> **用 Scan 算子表达 LSTM 的循环状态计算** — Shashwat Khandelwal et al., *FINN-GL: Generalized Mixed-Precision Extensions for FPGA-Accelerated LSTMs*, **FPL 2025**，原图 Fig. 4 · [arXiv:2506.20810](https://arxiv.org/abs/2506.20810) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：用 Scan 算子表达 LSTM 的循环计算：黄、红、蓝三种箭头分别标出每个时间步里输入数据处理和状态更新的路径。  
> 用色：<img src="palette/lstm_scan_operator__finngl2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/lutmul_accel_arch__lutmul2025.svg"><img src="svg/lutmul_accel_arch__lutmul2025.svg" width="420" alt="全片上数据流加速器结构"></a></p>

> **全片上数据流加速器结构** — Yanyue Xie et al., *LUTMUL: Exceed Conventional FPGA Roofline Limit by LUT-based Efficient Multiplication for Neural Network Inference*, **ASP-DAC 2025**，原图 Fig. 4 · [arXiv:2411.11852](https://arxiv.org/abs/2411.11852) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：全片上的流式加速器结构：各层模块串成流水，权重和中间结果都放在片上，不使用 DRAM 或 HBM。  
> 用色：<img src="palette/lutmul_accel_arch__lutmul2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/mixed_precision_dataflow__mixedprec2022.svg"><img src="svg/mixed_precision_dataflow__mixedprec2022.svg" width="560" alt="混合精度 CNN 加速器通用方案"></a></p>

> **混合精度 CNN 加速器通用方案** — Cecilia Latotzke, Tim Ciesielski, Tobias Gemmeke, *Design of High-Throughput Mixed-Precision CNN Accelerators on FPGA*, **FPL 2022**，原图 Fig. 5 · [arXiv:2208.04854](https://arxiv.org/abs/2208.04854) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：混合精度 CNN 加速器的通用方案：片外存储，权重、激活、部分和三个缓冲，加一个 PE 阵列。  
> 用色：<img src="palette/mixed_precision_dataflow__mixedprec2022.svg" height="28" alt="palette">


---

## 4.4 Overlay / NPU（指令驱动）

### 知识要点

- **结构**：指令译码与分发 → 若干**矩阵 / 向量处理单元** → 寄存器堆和片上存储 → 与片外存储之间的 DMA。
- **矩阵处理单元**：一排点积引擎（乘法器 + 加法树），矩阵按**分块（tile）**从存储里流出，与寄存器堆里的向量相乘。
- **向量处理单元**：逐元素运算（加、乘、激活函数、归一化）。
- **多 FPGA 扩展**：把模型的层切分到多块 FPGA 上，FPGA 之间用轻量路由器同步数据。

### 图

<p align="center"><a href="svg/npu_overlay_arch__radsim2022.svg"><img src="svg/npu_overlay_arch__radsim2022.svg" width="640" alt="NPU overlay 结构总览"></a></p>

> **NPU overlay 结构总览** — Andrew Boutros, Eriko Nurvitadhi, Vaughn Betz, *RAD-Sim: Rapid Architecture Exploration for Novel Reconfigurable Acceleration Devices*, **FPL 2022**，原图 Fig. 5 · [arXiv:2301.04767](https://arxiv.org/abs/2301.04767) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：NPU overlay 的总览：中间是指令译码与分发，上方是几个矩阵-向量单元，下方是各类向量运算单元。红色连线是对延迟敏感的通道。  
> 用色：<img src="palette/npu_overlay_arch__radsim2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/dfx_appliance_arch__dfx2022.svg"><img src="svg/dfx_appliance_arch__dfx2022.svg" width="720" alt="多 FPGA Transformer 加速系统总体结构"></a></p>

> **多 FPGA Transformer 加速系统总体结构** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 5 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：多 FPGA 文本生成系统的全貌：左边是 GPT-2 模型怎样切分并行，中间是切分后的模型怎样映射到多块 FPGA，右边是单块加速器的微结构。  
> 用色：<img src="palette/dfx_appliance_arch__dfx2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/dfx_core_microarch__dfx2022.svg"><img src="svg/dfx_core_microarch__dfx2022.svg" width="640" alt="计算核微结构"></a></p>

> **计算核微结构** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 7 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：单个计算核的微结构，可以看到内部的模块划分和它们之间的连接。  
> 用色：<img src="palette/dfx_core_microarch__dfx2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/dfx_processing_units__dfx2022.svg"><img src="svg/dfx_processing_units__dfx2022.svg" width="640" alt="矩阵处理单元与向量处理单元"></a></p>

> **矩阵处理单元与向量处理单元** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 10 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：两种处理单元的内部结构：(a) 矩阵处理单元，(b) 向量处理单元。  
> 用色：<img src="palette/dfx_processing_units__dfx2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/dfx_mvm_tiling__dfx2022.svg"><img src="svg/dfx_mvm_tiling__dfx2022.svg" width="600" alt="矩阵-向量乘的分块（tiling）方案"></a></p>

> **矩阵-向量乘的分块（tiling）方案** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 9 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：矩阵-向量乘的分块方案：矩阵从 HBM 里按块取出，和寄存器堆里的向量逐块相乘。  
> 用色：<img src="palette/dfx_mvm_tiling__dfx2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/dla_bramac_arch__bramac2023.svg"><img src="svg/dla_bramac_arch__bramac2023.svg" width="640" alt="DLA 加速器结构与并行维度"></a></p>

> **DLA 加速器结构与并行维度** — Yuzong Chen, Mohamed S. Abdelfattah, *BRAMAC: Compute-in-BRAM Architectures for Multiply-Accumulate on FPGAs*, **FCCM 2023**，原图 Fig. 12 · [arXiv:2304.03974](https://arxiv.org/abs/2304.03974) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：(a) DLA 加速器的结构，(b) 卷积计算沿各个维度的并行方式，(c) 接入 BRAMAC 之后的结构（只画了一个 PE）。  
> 用色：<img src="palette/dla_bramac_arch__bramac2023.svg" height="28" alt="palette">


---

## 4.5 Transformer 加速器

### 知识要点

- **两类模块**：多头注意力（MHA）以矩阵乘和 softmax 为主，前馈网络（MLP / FFN）以大矩阵乘为主；两者都夹着 LayerNorm 和残差。
- **存储层次**：片外 DRAM → 片上 SRAM → PE 间的网络 → PE 内寄存器，越靠近运算单元越小越快。
- **层内流水**：把一层注意力里的前处理、主运算、后处理安排到不同阵列上并行，减少串行等待。
- **稀疏注意力**：只计算注意力图里保留下来的位置（窗口注意力、剪枝后的 token），PE 阵列的连接方式要跟着稀疏模式走。

### 图

<p align="center"><a href="svg/vit_accel_memory_hierarchy__vitality2023.svg"><img src="svg/vit_accel_memory_hierarchy__vitality2023.svg" width="680" alt="ViT 加速器总体结构（DRAM / SRAM / NoC / 寄存器四级存储）"></a></p>

> **ViT 加速器总体结构（DRAM / SRAM / NoC / 寄存器四级存储）** — Jyotikrishna Dass et al., *ViTALiTy: Unifying Low-rank and Sparse Approximation for Vision Transformer Acceleration with a Linear Taylor Attention*, **HPCA 2023**，原图 Fig. 6 · [arXiv:2211.05109](https://arxiv.org/abs/2211.05109) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：加速器全貌：DRAM、SRAM、片上网络、寄存器四级存储；运算部分由几个前 / 后处理器（累加、除法、加法阵列）和一个脉动阵列组成。  
> 用色：<img src="palette/vit_accel_memory_hierarchy__vitality2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/intra_layer_pipeline__vitality2023.svg"><img src="svg/intra_layer_pipeline__vitality2023.svg" width="600" alt="层内流水设计"></a></p>

> **层内流水设计** — Jyotikrishna Dass et al., *ViTALiTy: Unifying Low-rank and Sparse Approximation for Vision Transformer Acceleration with a Linear Taylor Attention*, **HPCA 2023**，原图 Fig. 7 · [arXiv:2211.05109](https://arxiv.org/abs/2211.05109) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：层内流水的时间线：累加阵列、除法阵列、加法阵列、脉动阵列各自在什么时候工作。前处理和后处理的开销被安排在主运算的同时进行。  
> 用色：<img src="palette/intra_layer_pipeline__vitality2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/spatial_accel_pe__salo2022.svg"><img src="svg/spatial_accel_pe__salo2022.svg" width="680" alt="空间型加速器与 PE 内部设计（稀疏注意力）"></a></p>

> **空间型加速器与 PE 内部设计（稀疏注意力）** — Guan Shen et al., *SALO: An Efficient Spatial Accelerator Enabling Hybrid Sparse Attention Mechanisms for Long Sequences*, **DAC 2022**，原图 Fig. 5 · [arXiv:2206.14550](https://arxiv.org/abs/2206.14550) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：面向稀疏注意力的空间型加速器：左边是按注意力稀疏模式排布的 PE 阵列，右边是单个 PE 的内部设计。  
> 用色：<img src="palette/spatial_accel_pe__salo2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/pe_5stage_datapath__salo2022.svg"><img src="svg/pe_5stage_datapath__salo2022.svg" width="680" alt="5 级数据通路"></a></p>

> **5 级数据通路** — Guan Shen et al., *SALO: An Efficient Spatial Accelerator Enabling Hybrid Sparse Attention Mechanisms for Long Sequences*, **DAC 2022**，原图 Fig. 6 · [arXiv:2206.14550](https://arxiv.org/abs/2206.14550) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：PE 行和加权求和模块的 5 级数据通路，不同颜色的箭头对应不同的流水级。  
> 用色：<img src="palette/pe_5stage_datapath__salo2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/swin_accel_microarch__swat2022.svg"><img src="svg/swin_accel_microarch__swat2022.svg" width="680" alt="窗口注意力加速器微结构"></a></p>

> **窗口注意力加速器微结构** — Zhenyu Bai et al., *SWAT: Scalable and Efficient Window Attention-based Transformers Acceleration on FPGAs*, **DAC 2022**，原图 Fig. 6 · [arXiv:2405.17025](https://arxiv.org/abs/2405.17025) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：面向窗口注意力的加速器微结构。  
> 用色：<img src="palette/swin_accel_microarch__swat2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/vit_sparse_hw_overview__vitprune2024.svg"><img src="svg/vit_sparse_hw_overview__vitprune2024.svg" width="680" alt="稀疏 ViT 加速器硬件结构总览"></a></p>

> **稀疏 ViT 加速器硬件结构总览** — Dhruv Parikh et al., *Accelerating ViT Inference on FPGA through Static and Dynamic Pruning*, **FCCM 2024**，原图 Fig. 6 · [arXiv:2403.14047](https://arxiv.org/abs/2403.14047) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稀疏 ViT 加速器的硬件结构总览。这张图用的是深色实心块配白字，在本书收录的图里比较少见。  
> 用色：<img src="palette/vit_sparse_hw_overview__vitprune2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/pipeline_stage_partition__ouroboros2026.svg"><img src="svg/pipeline_stage_partition__ouroboros2026.svg" width="680" alt="Transformer 块的流水级划分"></a></p>

> **Transformer 块的流水级划分** — Yiqi Liu et al., *Ouroboros: Wafer-Scale SRAM CIM with Token-Grained Pipelining for Large Language Model Inference*, **ASPLOS 2026**，原图 Fig. 4 · [arXiv:2603.02737](https://arxiv.org/abs/2603.02737) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：把一个 Transformer 块切成若干流水级的划分方式。  
> 用色：<img src="palette/pipeline_stage_partition__ouroboros2026.svg" height="28" alt="palette">


---

## 4.6 芯片实例

<p align="center"><a href="svg/s2ta_accelerator_overview__s2ta2022.svg"><img src="svg/s2ta_accelerator_overview__s2ta2022.svg" width="720" alt="S2TA 加速器与 TPE 阵列总览"></a></p>

> **S2TA 加速器与 TPE 阵列总览** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，原图 Fig. 7 · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：(a) 加速器总览：张量 PE 阵列、动态激活剪枝、本地 SRAM 和微控制器；(b) 起是几种 PE 配置，从最简单的标量 MAC 到支持结构化稀疏的版本。  
> 用色：<img src="palette/s2ta_accelerator_overview__s2ta2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/gemm_chip_arch__gemmchip2026.svg"><img src="svg/gemm_chip_arch__gemmchip2026.svg" width="560" alt="16 nm DNN 加速芯片结构总览"></a></p>

> **16 nm DNN 加速芯片结构总览** — Xiaoling Yi et al., *A 16 nm 1.60TOPS/W High Utilization DNN Accelerator with 3D Spatial Data Reuse and Efficient Shared Memory Access*, **ISCAS 2026**，原图 Fig. 2 · [arXiv:2602.11357](https://arxiv.org/abs/2602.11357) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：一颗 16 nm DNN 加速芯片的结构总览。  
> 用色：纯黑白灰


<p align="center"><a href="svg/spatial_array_2d_vs_3d__gemmchip2026.svg"><img src="svg/spatial_array_2d_vs_3d__gemmchip2026.svg" width="600" alt="2D 空间阵列 vs. 共享存储的 3D 空间阵列"></a></p>

> **2D 空间阵列 vs. 共享存储的 3D 空间阵列** — Xiaoling Yi et al., *A 16 nm 1.60TOPS/W High Utilization DNN Accelerator with 3D Spatial Data Reuse and Efficient Shared Memory Access*, **ISCAS 2026**，原图 Fig. 1 · [arXiv:2602.11357](https://arxiv.org/abs/2602.11357) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：(a) 数据缓冲和分发器各自独立的 2D 空间阵列，(b) 共享存储加数据流送器的 3D 空间阵列，(c) 两者在相同分块策略下的存储占用对比。  
> 用色：<img src="palette/spatial_array_2d_vs_3d__gemmchip2026.svg" height="28" alt="palette">


---

## 本层还缺什么

- 最经典的一批加速器（DianNao、Eyeriss、EIE、SCNN、FINN、hls4ml、Gemmini、Brainwave 等）的结构图**不是 CC 许可**，不能放进仓库。它们的出处和图号整理在 [仅索引清单](../INDEX_ONLY.md#第4层--神经网络加速器结构)，建议对照原文看。
