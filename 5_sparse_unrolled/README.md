<!-- 本文件由 tools/build.pl 根据同目录的 notes.md 生成；请改 notes.md 后重新运行 perl tools/build.pl -->

# 第5层 · 稀疏运算引擎与全展开图

两条利用稀疏性的路线：把网络**全展开**成专用电路（权重写死在硬件里，零权重直接消失），或者做一个**通用的稀疏运算引擎**（数据带着压缩格式流过硬件）。
本页的图来自 ASPLOS、MICRO、ISCA、HPCA、DAC、FPGA、FPL、FPT、ACM TRETS、IEEE TVLSI 等论文的作者原图。

**目录**：[5.1 全展开 DNN](#51-全展开unrolleddnn) · [5.2 LUT 即神经元](#52-lut-即神经元) · [5.3 稀疏的表示](#53-稀疏的表示) · [5.4 稀疏数据通路](#54-稀疏数据通路) · [5.5 稀疏矩阵乘引擎](#55-稀疏矩阵乘引擎) · [5.6 其他稀疏加速器](#56-其他稀疏加速器)

---

## 5.1 全展开（unrolled）DNN

### 知识要点

- **全展开**：一层里的每一次乘法、每一次加法都有自己的一份硬件，不做任何时分复用。整层在一拍（或几级流水）内算完，延迟可以做到纳秒级。
- 朴素地展开非常贵。让它变得可行的是三件事（下面第一张图里的 ①②③）：
  1. **专用化（specialization）**：权重是常数，乘法器退化成常数乘法（若干次移位相加），综合器还会进一步化简。
  2. **剪枝（pruning）**：权重为零的乘法器和它后面的加法器输入**直接从电路里消失**。稀疏模式就体现在连线上，不需要任何索引或压缩格式。
  3. **量化（quantization）**：位宽越窄，加法器越小。
- **输入的展开因子**：权重总是全展开的，输入则可以逐像素流入、整行并行、或整幅全并行，对应不同的吞吐和面积。
- **两种硬件形态**：乘加树（每个输出一棵树，组合路径短）和权重驻留脉动阵列（规整，寄存器多）。
- 全展开之后，一层全连接就是一个**常数矩阵-向量乘（CMVM）**，优化目标变成“用最少的加法器实现这张加法器图”，见 [第 3 层 3.4](../3_fpga_arithmetic/README.md#34-常数乘法与加法器图)。
- **代价**：权重一改就要重新综合；面积随非零权重数线性增长，只适合小网络或对延迟要求极端的场景（高能物理触发、网络入侵检测等）。

### 图

<p align="center"><a href="svg/unrolled_dnn_overview__kratos2024.svg"><img src="svg/unrolled_dnn_overview__kratos2024.svg" width="760" alt="全展开 DNN 示意与面积增长"></a></p>

> **全展开 DNN 示意与面积增长** — Xilai Dai, Yuzong Chen, Mohamed S. Abdelfattah, *Kratos: An FPGA Benchmark for Unrolled DNNs with Fine-Grained Sparsity and Mixed Precision*, **FPL 2024**，原图 Fig. 1 · [arXiv:2407.06033](https://arxiv.org/abs/2407.06033) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：全展开 DNN 的示意，以及一个 64×64 矩阵乘在 FPGA 上的面积：朴素展开要占 63% 的器件，经过专用化 ①、剪枝 ②、量化 ③ 之后面积缩小约 600 倍，只占 0.1%。  
> 用色：<img src="palette/unrolled_dnn_overview__kratos2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/unrolling_factor_dataflow__kratos2024.svg"><img src="svg/unrolling_factor_dataflow__kratos2024.svg" width="680" alt="不同输入展开因子下的数据流"></a></p>

> **不同输入展开因子下的数据流** — Xilai Dai, Yuzong Chen, Mohamed S. Abdelfattah, *Kratos: An FPGA Benchmark for Unrolled DNNs with Fine-Grained Sparsity and Mixed Precision*, **FPL 2024**，原图 Fig. 2 · [arXiv:2407.06033](https://arxiv.org/abs/2407.06033) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：(a) 矩阵乘和 (b) 卷积在三种输入展开因子下的数据流：逐像素、整行并行、全展开。权重始终是全展开的。  
> 用色：<img src="palette/unrolling_factor_dataflow__kratos2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/gemm_adder_tree_vs_systolic__kratos2024.svg"><img src="svg/gemm_adder_tree_vs_systolic__kratos2024.svg" width="720" alt="GEMM 硬件实现：乘加树 vs. 权重驻留脉动阵列"></a></p>

> **GEMM 硬件实现：乘加树 vs. 权重驻留脉动阵列** — Xilai Dai, Yuzong Chen, Mohamed S. Abdelfattah, *Kratos: An FPGA Benchmark for Unrolled DNNs with Fine-Grained Sparsity and Mixed Precision*, **FPL 2024**，原图 Fig. 3 · [arXiv:2407.06033](https://arxiv.org/abs/2407.06033) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：矩阵乘的两种全展开硬件实现：(a) 乘加树，(b) 权重驻留脉动阵列。  
> 用色：<img src="palette/gemm_adder_tree_vs_systolic__kratos2024.svg" height="28" alt="palette">


**画法要点**（第三张图）

- **两种颜色各管一类东西**：蓝色 = 数据（输入 / 输出寄存器组，蓝框浅蓝底，数据走的线也是蓝色）；橙色 = 权重相关的运算（圆形，橙色描边浅橙底，圆内上方写 `×`、下方写权重符号）。其余全是灰和黑。
- 寄存器画成**带时钟三角的小灰矩形**，横放、竖放表示数据流向；加法器是灰色小圆内写 `+`。
- 模块用浅灰底的方框圈起来，框内顶部写模块名；左侧 `×p` 加**叠放的卡片**表示“这样的树有 p 棵”。
- (a)(b) 两个子图用同一套符号，可以直接对比“树”和“阵列”的差别。

### 图：展开后的优化流程（常数矩阵-向量乘）

<p align="center"><a href="svg/cmvm_flow__da4ml2025.svg"><img src="svg/cmvm_flow__da4ml2025.svg" width="640" alt="常数矩阵-向量乘（CMVM）自动优化流程"></a></p>

> **常数矩阵-向量乘（CMVM）自动优化流程** — Chang Sun et al., *da4ml: Distributed Arithmetic for Real-time Neural Networks on FPGAs*, **ACM TRETS 2026**，原图 Fig. 1 · [arXiv:2507.04535](https://arxiv.org/abs/2507.04535) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：常数矩阵-向量乘的自动优化流程：先用图方法把常数矩阵分解成两个子矩阵，再分别做公共子表达式消除，得到加法器更少、延迟更低的加法树。  
> 用色：<img src="palette/cmvm_flow__da4ml2025.svg" height="28" alt="palette">


第 3 层里有这套方法的三张细节图，其中加法器图最能说明“全展开图”长什么样：

<p align="center"><a href="../3_fpga_arithmetic/svg/cmvm_adder_graph__da4ml2025.svg"><img src="../3_fpga_arithmetic/svg/cmvm_adder_graph__da4ml2025.svg" width="640" alt="优化前后的加法器图"></a></p>

> **优化前后的加法器图** — Chang Sun et al., *da4ml: Distributed Arithmetic for Real-time Neural Networks on FPGAs*, **ACM TRETS 2026**，原图 Fig. 4 · [arXiv:2507.04535](https://arxiv.org/abs/2507.04535) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：H.264 变换矩阵的加法器图：优化前要 12 个加法器，优化后只要 8 个。方块是加法器或减法器，边的颜色表示系数的符号和大小。  
> 用色：<img src="../3_fpga_arithmetic/palette/cmvm_adder_graph__da4ml2025.svg" height="28" alt="palette">


---

## 5.2 LUT 即神经元

### 知识要点

- **核心想法**：一个神经元如果只有 F 个输入、每个输入 β 位，它就是一个 F·β 位输入的布尔函数。把它的真值表**整个枚举出来**，就得到一张“逻辑 LUT”（L-LUT），再交给综合工具映射成器件上的物理 LUT。乘法、加法、归一化、激活函数全部被吸收进这张表。
- **必须稀疏**：真值表大小是 2^(F·β)，所以每个神经元的扇入必须很小。这类网络天然是“极度稀疏 + 极低位宽”的。
- **演进路线**（表里装的函数越来越强，于是层数可以越来越少）：
  - **LUTNet**：用 K-LUT 代替二值网络里的 XNOR。
  - **LogicNets**：把“线性组合 + BN + 量化激活”整体枚举成一张 L-LUT。
  - **PolyLUT**：表里装的是多元多项式而不是线性函数。
  - **NeuraLUT**：表里藏一个带跳连的小型全连接子网络。
  - **NeuraLUT-Assemble**：把多个 L-LUT 组装成树，突破单个 LUT 的扇入限制。
- **TreeLUT**：换一种模型，用梯度提升决策树。比较器（key generator）把输入变成一组 1 位的“键”，每棵决策树是键上的一小块组合逻辑，最后把各棵树的输出加起来。
- **ReducedLUT**：训练数据里从未出现过的输入组合是“无关项（don't care）”，利用它们可以把表压得更小。

### 图：三种 L-LUT 的对比（同一版式）

<p align="center"><a href="svg/llut_lutnet__polylut2023.svg"><img src="svg/llut_lutnet__polylut2023.svg" width="440" alt="LUTNet：K-LUT 替换 XNOR"></a></p>

> **LUTNet：K-LUT 替换 XNOR** — Marta Andronic, George A. Constantinides, *PolyLUT: Learning Piecewise Polynomials for Ultra-Low Latency FPGA LUT-based Inference*, **FPT 2023**，原图 Fig. 1a · [arXiv:2309.02334](https://arxiv.org/abs/2309.02334) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：LUTNet：用 K-LUT（图中是 3-LUT）代替二值网络里的 XNOR。每个 LUT 的额外输入是从输入向量里随机挑选的。  
> 用色：<img src="palette/llut_lutnet__polylut2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/llut_logicnets__polylut2023.svg"><img src="svg/llut_logicnets__polylut2023.svg" width="440" alt="LogicNets：神经元整体映射为 L-LUT"></a></p>

> **LogicNets：神经元整体映射为 L-LUT** — Marta Andronic, George A. Constantinides, *PolyLUT: Learning Piecewise Polynomials for Ultra-Low Latency FPGA LUT-based Inference*, **FPT 2023**，原图 Fig. 1b · [arXiv:2309.02334](https://arxiv.org/abs/2309.02334) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：LogicNets：把“线性组合 + 批归一化 + 量化激活”整体当成一张逻辑 LUT。  
> 用色：<img src="palette/llut_logicnets__polylut2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/llut_polylut__polylut2023.svg"><img src="svg/llut_polylut__polylut2023.svg" width="440" alt="PolyLUT：LUT 内学习分段多项式"></a></p>

> **PolyLUT：LUT 内学习分段多项式** — Marta Andronic, George A. Constantinides, *PolyLUT: Learning Piecewise Polynomials for Ultra-Low Latency FPGA LUT-based Inference*, **FPT 2023**，原图 Fig. 1c · [arXiv:2309.02334](https://arxiv.org/abs/2309.02334) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：PolyLUT：LUT 内部先生成输入的各个单项式再求和，表里装的是多元多项式。  
> 用色：<img src="palette/llut_polylut__polylut2023.svg" height="28" alt="palette">


**画法要点**

- 三张图是同一篇论文里的 (a)(b)(c)，用**同一套符号和同一个方向**（输入在左、输出在右）。(a) 里 LUT 只是求和之前的一排小方框；(b)(c) 里一个浅灰圆角大框代表“一个 LUT 的边界”，求和、BN、激活都被圈了进去。比较“框圈住了多少东西”，就看懂了三种方法的区别。
- 框内的运算用最少的符号：小圆 = 乘法 / 单项式，`Σ` = 求和，一个带底色的小框 = BN + 量化激活。颜色取自 draw.io 默认色板。
- 被省略的输入用竖排的 `⋮`。

<p align="center"><a href="svg/lut_network_3layer__polylut2023.svg"><img src="svg/lut_network_3layer__polylut2023.svg" width="520" alt="三层 LUT 网络示意"></a></p>

> **三层 LUT 网络示意** — Marta Andronic, George A. Constantinides, *PolyLUT: Learning Piecewise Polynomials for Ultra-Low Latency FPGA LUT-based Inference*, **FPT 2023**，原图 Fig. 2 · [arXiv:2309.02334](https://arxiv.org/abs/2309.02334) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：一个三层网络的示意：每个方块是一个神经元（线性或多项式函数加激活），层与层之间只有稀疏的连接。  
> 用色：纯黑白灰


### 图：LUT 里藏一个子网络

<p align="center"><a href="svg/llut_neuralut__neuralut2024.svg"><img src="svg/llut_neuralut__neuralut2024.svg" width="420" alt="NeuraLUT：LUT 内隐藏子网络"></a></p>

> **NeuraLUT：LUT 内隐藏子网络** — Marta Andronic, George A. Constantinides, *NeuraLUT: Hiding Neural Network Density in Boolean Synthesizable Functions*, **FPL 2024**，原图 Fig. 1c · [arXiv:2403.00849](https://arxiv.org/abs/2403.00849) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：NeuraLUT 的逻辑 LUT：框里是一个全连接的小网络，末端接量化。  
> 用色：<img src="palette/llut_neuralut__neuralut2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/subnetwork_arch__neuralut2024.svg"><img src="svg/subnetwork_arch__neuralut2024.svg" width="560" alt="稀疏连接的稠密子网络（带跳连）"></a></p>

> **稀疏连接的稠密子网络（带跳连）** — Marta Andronic, George A. Constantinides, *NeuraLUT: Hiding Neural Network Density in Boolean Synthesizable Functions*, **FPL 2024**，原图 Fig. 2 · [arXiv:2403.00849](https://arxiv.org/abs/2403.00849) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：NeuraLUT 的整体结构：每个子网络内部是稠密的（带跳连），子网络之间是稀疏连接。  
> 用色：<img src="palette/subnetwork_arch__neuralut2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/llut_tree__neuralutassemble2025.svg"><img src="svg/llut_tree__neuralutassemble2025.svg" width="600" alt="单个 L-LUT 与 L-LUT 树"></a></p>

> **单个 L-LUT 与 L-LUT 树** — Marta Andronic, George A. Constantinides, *NeuraLUT-Assemble: Hardware-aware Assembling of Sub-Neural Networks for Efficient LUT Inference*, **arXiv 2025（正式发表处未核实）**，原图 Fig. 1 · [arXiv:2504.00592](https://arxiv.org/abs/2504.00592) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：左边是单个 NeuraLUT 的逻辑 LUT，右边是 NeuraLUT-Assemble 把多个逻辑 LUT 组装成的树。圆点表示仿射变换，f 是激活函数。  
> 用色：<img src="palette/llut_tree__neuralutassemble2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/llut_tree_configs__neuralutassemble2025.svg"><img src="svg/llut_tree_configs__neuralutassemble2025.svg" width="640" alt="16 输入树的两种组装配置"></a></p>

> **16 输入树的两种组装配置** — Marta Andronic, George A. Constantinides, *NeuraLUT-Assemble: Hardware-aware Assembling of Sub-Neural Networks for Efficient LUT Inference*, **arXiv 2025（正式发表处未核实）**，原图 Fig. 2 · [arXiv:2504.00592](https://arxiv.org/abs/2504.00592) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：16 输入的树的两种组装配置。红色连接由最初的稠密训练阶段决定，黑色连接始终固定。  
> 用色：<img src="palette/llut_tree_configs__neuralutassemble2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/lut_network_6layer__neuralutassemble2025.svg"><img src="svg/lut_network_6layer__neuralutassemble2025.svg" width="640" alt="6 层 LUT 网络的高层视图"></a></p>

> **6 层 LUT 网络的高层视图** — Marta Andronic, George A. Constantinides, *NeuraLUT-Assemble: Hardware-aware Assembling of Sub-Neural Networks for Efficient LUT Inference*, **arXiv 2025（正式发表处未核实）**，原图 Fig. 4 · [arXiv:2504.00592](https://arxiv.org/abs/2504.00592) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：一个 6 层示例网络的高层视图。  
> 用色：<img src="palette/lut_network_6layer__neuralutassemble2025.svg" height="28" alt="palette">


### 图：用决策树代替神经网络

<p align="center"><a href="svg/treelut_binary_arch__treelut2025.svg"><img src="svg/treelut_binary_arch__treelut2025.svg" width="600" alt="TreeLUT 二分类总体结构"></a></p>

> **TreeLUT 二分类总体结构** — Alireza Khataei, Kia Bazargan, *TreeLUT: An Efficient Alternative to Deep Neural Networks for Inference Acceleration Using Gradient Boosted Decision Trees*, **FPGA 2025**，原图 Fig. 3 · [arXiv:2501.01511](https://arxiv.org/abs/2501.01511) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：二分类的总体结构：输入先过 key 生成层，再进 M 棵决策树，最后把各棵树的输出和偏置加起来。  
> 用色：<img src="palette/treelut_binary_arch__treelut2025.svg" height="28" alt="palette">


**画法要点**

- **单色系**：整张图只用一种蓝（深蓝实心 + 白字作为模块标题栏，极浅的蓝作为模块底色）加灰色。单色图最不容易显得杂乱。
- 数据（输入 `x`、输出 `QF`）画成**浅灰圆**，模块画成**矩形**；同类模块（`qf₁ … qf_M`）用相同的“标题栏 + 内容区”卡片样式，中间 `…` 省略。
- 每张卡片里画一棵**微缩决策树**：深灰实心节点表示被选中的路径，空心节点表示没选中。用一个小图标就交代了模块内部在做什么。
- 汇总用一个蓝色圆内 `+`，所有卡片的输出线汇到这里。

<p align="center"><a href="svg/treelut_multiclass_arch__treelut2025.svg"><img src="svg/treelut_multiclass_arch__treelut2025.svg" width="600" alt="TreeLUT 多分类总体结构"></a></p>

> **TreeLUT 多分类总体结构** — Alireza Khataei, Kia Bazargan, *TreeLUT: An Efficient Alternative to Deep Neural Networks for Inference Acceleration Using Gradient Boosted Decision Trees*, **FPGA 2025**，原图 Fig. 4 · [arXiv:2501.01511](https://arxiv.org/abs/2501.01511) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：多分类版本：每个类别有自己的一组决策树和一个加法器，key 生成层共用。  
> 用色：<img src="palette/treelut_multiclass_arch__treelut2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/treelut_key_generator__treelut2025.svg"><img src="svg/treelut_key_generator__treelut2025.svg" width="560" alt="Key 生成层（比较器阵列）"></a></p>

> **Key 生成层（比较器阵列）** — Alireza Khataei, Kia Bazargan, *TreeLUT: An Efficient Alternative to Deep Neural Networks for Inference Acceleration Using Gradient Boosted Decision Trees*, **FPGA 2025**，原图 Fig. 5 · [arXiv:2501.01511](https://arxiv.org/abs/2501.01511) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：key 生成层：每个三角形是一个比较器，把一个输入特征和一个阈值比较，输出一位的 key。  
> 用色：<img src="palette/treelut_key_generator__treelut2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/treelut_decision_tree_arch__treelut2025.svg"><img src="svg/treelut_decision_tree_arch__treelut2025.svg" width="560" alt="决策树的硬件结构"></a></p>

> **决策树的硬件结构** — Alireza Khataei, Kia Bazargan, *TreeLUT: An Efficient Alternative to Deep Neural Networks for Inference Acceleration Using Gradient Boosted Decision Trees*, **FPGA 2025**，原图 Fig. 6 · [arXiv:2501.01511](https://arxiv.org/abs/2501.01511) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：一棵决策树的硬件结构：(a) 树本身，(b) 用 key 的逻辑组合选出叶子值的电路。  
> 用色：<img src="palette/treelut_decision_tree_arch__treelut2025.svg" height="28" alt="palette">


### 图：压缩查找表与工具流

<p align="center"><a href="svg/lut_dont_care_decomposition__reducedlut2025.svg"><img src="svg/lut_dont_care_decomposition__reducedlut2025.svg" width="520" alt="利用无关项（don't care）压缩查找表"></a></p>

> **利用无关项（don't care）压缩查找表** — Oliver Cassidy et al., *ReducedLUT: Table Decomposition with "Don't Care" Conditions*, **FPGA 2025**，原图 Fig. 1 · [arXiv:2412.18579](https://arxiv.org/abs/2412.18579) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：利用无关项的例子：训练数据里从未出现过的输入，对应的表项可以任意取值，查找表因此可以分解得更小。  
> 用色：<img src="palette/lut_dont_care_decomposition__reducedlut2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/toolflow__polylut2023.svg"><img src="svg/toolflow__polylut2023.svg" width="440" alt="PolyLUT 工具流"></a></p>

> **PolyLUT 工具流** — Marta Andronic, George A. Constantinides, *PolyLUT: Learning Piecewise Polynomials for Ultra-Low Latency FPGA LUT-based Inference*, **FPT 2023**，原图 Fig. 4 · [arXiv:2309.02334](https://arxiv.org/abs/2309.02334) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：工具流：从训练到生成硬件的各个步骤。红色标出的是相对 LogicNets 工具流改动的部分。  
> 用色：<img src="palette/toolflow__polylut2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/toolflow__neuralut2024.svg"><img src="svg/toolflow__neuralut2024.svg" width="680" alt="NeuraLUT 四阶段工具流"></a></p>

> **NeuraLUT 四阶段工具流** — Marta Andronic, George A. Constantinides, *NeuraLUT: Hiding Neural Network Density in Boolean Synthesizable Functions*, **FPL 2024**，原图 Fig. 4 · [arXiv:2403.00849](https://arxiv.org/abs/2403.00849) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：NeuraLUT 从训练到硬件实现的四阶段工具流。  
> 用色：<img src="palette/toolflow__neuralut2024.svg" height="28" alt="palette">


---

## 5.3 稀疏的表示

### 知识要点

- **非结构化稀疏**：零可以出现在任何位置。压缩率最高，但硬件要处理不规则的索引。
- **结构化稀疏**：对零的位置加约束，换取规整的硬件。
  - **N:M 稀疏**：每 M 个连续元素里最多 N 个非零（如 2:4）。
  - **DBB（density-bound block）**：把张量沿通道方向切成大小为 BZ 的块，每块最多 NNZ 个非零。
  - 两者的压缩存储都是“**非零值 + 位置掩码（或短索引）**”，每块的非零个数固定，所以硬件的操作数带宽恒定。
- **通用压缩格式**（CSR / CSC / DCSR 等）可以统一用 **fibertree** 来理解：张量的每一维是一层，每层由若干 fiber 组成，fiber 里是（坐标，子节点）对。压缩层在内存里就是“段数组 + 坐标数组”两个数组。
- **把非结构化近似成结构化之和**：一个非结构化稀疏张量可以分解成几个不同稀疏度的结构化稀疏张量相加，这样就能在只支持结构化稀疏的硬件上运行。

### 图：非结构化 vs 结构化

<p align="center"><a href="svg/sparsity_unstructured_50__sst2025.svg"><img src="svg/sparsity_unstructured_50__sst2025.svg" width="380" alt="50% 非结构化稀疏矩阵"></a></p>

> **50% 非结构化稀疏矩阵** — Endri Taka et al., *Systolic Sparse Tensor Slices: FPGA Building Blocks for Sparse and Dense AI Acceleration*, **FPGA 2025**，原图 Fig. 1a · [arXiv:2502.03763](https://arxiv.org/abs/2502.03763) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稀疏度 50% 的非结构化稀疏矩阵：零可以出现在任何位置，没有规律。  
> 用色：<img src="palette/sparsity_unstructured_50__sst2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/sparsity_structured_2_4__sst2025.svg"><img src="svg/sparsity_structured_2_4__sst2025.svg" width="560" alt="2:4 结构化稀疏矩阵及压缩格式"></a></p>

> **2:4 结构化稀疏矩阵及压缩格式** — Endri Taka et al., *Systolic Sparse Tensor Slices: FPGA Building Blocks for Sparse and Dense AI Acceleration*, **FPGA 2025**，原图 Fig. 1b · [arXiv:2502.03763](https://arxiv.org/abs/2502.03763) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：2:4 结构化稀疏：每 4 个元素里恰好 2 个非零。压缩后只存非零值，外加每个值一个 2 位的位置索引。  
> 用色：<img src="palette/sparsity_structured_2_4__sst2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/dbb_block_compression__s2ta2022.svg"><img src="svg/dbb_block_compression__s2ta2022.svg" width="520" alt="4/8 密度约束块（DBB）压缩示例"></a></p>

> **4/8 密度约束块（DBB）压缩示例** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，原图 Fig. 5 · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：4/8 DBB 的例子：沿通道方向每 8 个元素一块，每块最多 4 个非零。压缩后只存非零值和一个位置掩码 M；权重和激活都可以这样压缩。  
> 用色：颜色在图里内嵌的位图上，没有提取


<p align="center"><a href="svg/nm_sparse_compact_storage__nmsparse2022.svg"><img src="svg/nm_sparse_compact_storage__nmsparse2022.svg" width="520" alt="N:M 稀疏参数矩阵的紧凑存储"></a></p>

> **N:M 稀疏参数矩阵的紧凑存储** — Chao Fang, Aojun Zhou, Zhongfeng Wang, *An Algorithm-Hardware Co-Optimized Framework for Accelerating N:M Sparse Transformers*, **IEEE TVLSI 2022**，原图 Fig. 4 · [arXiv:2208.06118](https://arxiv.org/abs/2208.06118) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：N:M 稀疏参数矩阵的紧凑存储（图中是 2:4）：只存非零元素，矩阵缩小一半，另外加一张标记位置的位掩码。  
> 用色：<img src="palette/nm_sparse_compact_storage__nmsparse2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/structured_decomposition_example__tasd2025.svg"><img src="svg/structured_decomposition_example__tasd2025.svg" width="600" alt="把非结构化稀疏分解为结构化稀疏之和"></a></p>

> **把非结构化稀疏分解为结构化稀疏之和** — Geonhwa Jeong et al., *Enabling Unstructured Sparse Acceleration on Structured Sparse Accelerators*, **MLSys 2025**，原图 Fig. 4 · [arXiv:2403.07953](https://arxiv.org/abs/2403.07953) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：用一个 2×8 的矩阵演示分解：先取出一个结构化稀疏的部分，对剩下的余项再取一个结构化稀疏的部分，几项相加近似原矩阵。  
> 用色：<img src="palette/structured_decomposition_example__tasd2025.svg" height="28" alt="palette">


**画法要点**

- 稀疏矩阵的通用画法：**方格阵列，非零格涂色、零格留白**。可以用颜色深浅表示数值大小，也可以直接把数字写在格子里。
- 压缩过程画成“原矩阵 → 箭头 → 压缩后的值数组 + 索引 / 掩码数组”，三样东西横排。

### 图：fibertree —— 同一个稀疏矩阵的四种看法

<p align="center"><a href="svg/fibertree_matrix__sam2023.svg"><img src="svg/fibertree_matrix__sam2023.svg" width="300" alt="稀疏矩阵示例"></a></p>

> **稀疏矩阵示例** — Olivia Hsu et al., *The Sparse Abstract Machine*, **ASPLOS 2023**，原图 Fig. 1a · [arXiv:2208.14610](https://arxiv.org/abs/2208.14610) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：示例用的稀疏矩阵，共 5 个非零元素。  
> 用色：<img src="palette/fibertree_matrix__sam2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/fibertree_coordinate_tree__sam2023.svg"><img src="svg/fibertree_coordinate_tree__sam2023.svg" width="420" alt="坐标 fibertree 表示"></a></p>

> **坐标 fibertree 表示** — Olivia Hsu et al., *The Sparse Abstract Machine*, **ASPLOS 2023**，原图 Fig. 1b · [arXiv:2208.14610](https://arxiv.org/abs/2208.14610) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：同一个矩阵画成坐标树：第一层是有非零的行号，第二层是各行里非零的列号，叶子是数值。  
> 用色：<img src="palette/fibertree_coordinate_tree__sam2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/fibertree_memory_layout__sam2023.svg"><img src="svg/fibertree_memory_layout__sam2023.svg" width="420" alt="压缩格式的内存布局"></a></p>

> **压缩格式的内存布局** — Olivia Hsu et al., *The Sparse Abstract Machine*, **ASPLOS 2023**，原图 Fig. 1c · [arXiv:2208.14610](https://arxiv.org/abs/2208.14610) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：坐标树在内存里的样子（DCSR 格式）：每一层是一个段数组加一个坐标数组，最后是数值数组。  
> 用色：<img src="palette/fibertree_memory_layout__sam2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/fibertree_streams__sam2023.svg"><img src="svg/fibertree_streams__sam2023.svg" width="420" alt="稀疏数据流（stream）表示"></a></p>

> **稀疏数据流（stream）表示** — Olivia Hsu et al., *The Sparse Abstract Machine*, **ASPLOS 2023**，原图 Fig. 1d · [arXiv:2208.14610](https://arxiv.org/abs/2208.14610) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：同样的数据作为“流”在硬件里传递：数据之间夹着表示一个 fiber 结束的停止记号，最后是表示整个流结束的完成记号。时间方向是从右向左。  
> 用色：<img src="palette/fibertree_streams__sam2023.svg" height="28" alt="palette">


**画法要点**

- 四张小图讲的是同一个矩阵：(a) 矩阵本身，(b) 坐标树，(c) 内存里的数组，(d) 硬件里流动的数据流。**同一个非零元素在四张图里用同一种颜色**（红、紫、绿），读者可以一路追踪。
- 数据流画成一条长箭头上排列的小方格，控制记号（表示 fiber 结束的 stop token、表示流结束的 done token）和数据格用不同底色区分，并用深红色文字 + 弯箭头做注释。

---

## 5.4 稀疏数据通路

### 知识要点

对同样的吞吐，利用稀疏性的硬件做法大致有下面几种（S2TA 论文把它们画成了一组对比图）：

1. **稠密通路**：不管是不是零都算，稀疏带不来任何好处。
2. **随机稀疏 + 时钟门控**：操作数为零时把对应的乘法器门控掉。省了动态功耗，但面积没省、数据搬运没省，硬件利用率随稀疏度下降。
3. **随机稀疏 + 重排**：把非零操作数“挤”到一起再算，利用率高了，但要额外的**收集（gather）**或**分发（scatter）**电路，这部分开销可能比省下的还多。
4. **结构化稀疏（如 4/8 DBB）**：每 8 个里固定 4 个非零，所以只放 4 个乘法器，每个前面一个 8:1 选择器按掩码取数。利用率 100%，选择器的代价固定且很小。
5. **时间展开**：让每块的非零个数可变，非零多的块多算几拍。

其他常见构件：

- **稠密 / 稀疏双模 PE**：同一个 PE 支持“稠密-稠密”和“稀疏-稠密”两种模式，图里高亮的是各模式下被激活的通路。
- **动态激活剪枝**：推理时在线把每块激活值里幅度最小的几个置零，硬件上是一串级联的“取最大幅值”单元。
- **可重构加法树**：加法树的结构可以按当前的稀疏模式重新配置。

### 图：稠密、随机稀疏、结构化稀疏的数据通路对比

<p align="center"><a href="svg/sparse_datapaths_unrolled__s2ta2022.svg"><img src="svg/sparse_datapaths_unrolled__s2ta2022.svg" width="860" alt="空间展开的稠密 / 稀疏数据通路对比"></a></p>

> **空间展开的稠密 / 稀疏数据通路对比** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，源码包内的图（arXiv 版正文未使用） · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：吞吐相同（每拍 16 次运算）的几种空间展开数据通路：稠密、随机稀疏加时钟门控、DBB 结构化稀疏。每个方案下面的红绿文字给出能耗、硬件利用率和操作数带宽。  
> 用色：<img src="palette/sparse_datapaths_unrolled__s2ta2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/parallel_sparse_mac__s2ta2022.svg"><img src="svg/parallel_sparse_mac__s2ta2022.svg" width="860" alt="并行稀疏 MAC 硬件（稠密 / 零值门控 / DBB）"></a></p>

> **并行稀疏 MAC 硬件（稠密 / 零值门控 / DBB）** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，原图 Fig. 6 · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：并行稀疏乘加硬件的演进：(a) 稠密的 8 路点积，(b) 加上零值时钟门控，(c) 权重用 4/8 DBB，只需要 4 个乘加单元，各配一个 8:1 选择器，(d) 权重和激活都用 DBB，选择器降为 4:1，(e) 激活一侧改成按时间展开。  
> 用色：<img src="palette/parallel_sparse_mac__s2ta2022.svg" height="28" alt="palette">


**画法要点**

- **操作数条 + 箭头 + 运算符**：权重 `W` 一条红色方格、激活 `A` 一条绿色方格，零元素留白；每个非零格向下引一条同色箭头到乘法器（圆内 `×`）。
- **不工作的硬件用浅灰色**画出（被时钟门控掉的乘法器和它的输入箭头），而不是删掉。这样读者能看到“硬件还在，只是没用上”，这正是随机稀疏的问题所在。
- 选择器画成绿色小梯形，内写 `8:1`；掩码 `M` 画成条末尾的一个灰格。
- 第一张图在每个方案下方用**红字 / 绿字**直接写结论（能耗、利用率、操作数带宽），红 = 差，绿 = 好。图自己就把对比结论说完了。
- 五个方案等宽横排、上下对齐，是“方案对比图”的标准版式。

<p align="center"><a href="svg/sparse_gemm_structures__s2ta2022.svg"><img src="svg/sparse_gemm_structures__s2ta2022.svg" width="520" alt="稀疏 GEMM 硬件结构及其重排开销"></a></p>

> **稀疏 GEMM 硬件结构及其重排开销** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，原图 Fig. 2 · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：通用的稀疏矩阵乘硬件需要显式重排数据，带来额外开销（红色模块）：(a) 计算前先收集操作数，(b) 计算后把结果分发到分布式累加器。  
> 用色：<img src="palette/sparse_gemm_structures__s2ta2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/time_unrolled_sparse_block__s2ta2022.svg"><img src="svg/time_unrolled_sparse_block__s2ta2022.svg" width="680" alt="时间展开的可变 NNZ 结构化稀疏块处理"></a></p>

> **时间展开的可变 NNZ 结构化稀疏块处理** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，源码包内的图（arXiv 版正文未使用） · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：时间展开的结构化稀疏处理：每块的非零个数可以连续变化（从全稠密到 87.5% 稀疏），硬件利用率始终是 100%，操作数带宽不变。  
> 用色：<img src="palette/time_unrolled_sparse_block__s2ta2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/dynamic_activation_pruning__s2ta2022.svg"><img src="svg/dynamic_activation_pruning__s2ta2022.svg" width="680" alt="硬件动态激活剪枝阵列（级联最大池化）"></a></p>

> **硬件动态激活剪枝阵列（级联最大池化）** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，原图 Fig. 8 · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：硬件上的动态激活剪枝：一串级联的“取最大幅值”单元，每一级选出当前幅值最大的元素并把它排除（红色），选够规定的个数为止，同时得到位置掩码。  
> 用色：<img src="palette/dynamic_activation_pruning__s2ta2022.svg" height="28" alt="palette">


### 图：N:M 稀疏加速器与双模 PE

<p align="center"><a href="svg/nm_sparse_accel_arch__nmsparse2022.svg"><img src="svg/nm_sparse_accel_arch__nmsparse2022.svg" width="600" alt="N:M 稀疏 Transformer 加速器总体结构"></a></p>

> **N:M 稀疏 Transformer 加速器总体结构** — Chao Fang, Aojun Zhou, Zhongfeng Wang, *An Algorithm-Hardware Co-Optimized Framework for Accelerating N:M Sparse Transformers*, **IEEE TVLSI 2022**，原图 Fig. 5 · [arXiv:2208.06118](https://arxiv.org/abs/2208.06118) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：加速器由计算、存储、控制三类模块组成。红色箭头传控制信号，黑色箭头传数据。  
> 用色：<img src="palette/nm_sparse_accel_arch__nmsparse2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/matmul_engine_hier__nmsparse2022.svg"><img src="svg/matmul_engine_hier__nmsparse2022.svg" width="640" alt="统一 MatMul 计算引擎的层次结构"></a></p>

> **统一 MatMul 计算引擎的层次结构** — Chao Fang, Aojun Zhou, Zhongfeng Wang, *An Algorithm-Hardware Co-Optimized Framework for Accelerating N:M Sparse Transformers*, **IEEE TVLSI 2022**，原图 Fig. 6 · [arXiv:2208.06118](https://arxiv.org/abs/2208.06118) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：矩阵乘引擎的层次：(a) H 个并行的统一计算引擎，(b) 每个引擎由 R×C 个统一的脉动 PE 组成，(c) 非零元素选择器，(d) N 路并行乘加。  
> 用色：<img src="palette/matmul_engine_hier__nmsparse2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/pe_dense_vs_sparse_datapath__nmsparse2022.svg"><img src="svg/pe_dense_vs_sparse_datapath__nmsparse2022.svg" width="640" alt="PE 在稠密-稠密 / 稀疏-稠密模式下的激活通路"></a></p>

> **PE 在稠密-稠密 / 稀疏-稠密模式下的激活通路** — Chao Fang, Aojun Zhou, Zhongfeng Wang, *An Algorithm-Hardware Co-Optimized Framework for Accelerating N:M Sparse Transformers*, **IEEE TVLSI 2022**，原图 Fig. 7 · [arXiv:2208.06118](https://arxiv.org/abs/2208.06118) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：同一个 PE 在 (a) 稠密-稠密和 (b) 稀疏-稠密两种模式下各自被激活的通路。  
> 用色：<img src="palette/pe_dense_vs_sparse_datapath__nmsparse2022.svg" height="28" alt="palette">


### 图：其他构件

<p align="center"><a href="svg/pe_array_tasd_dataflow__tasd2025.svg"><img src="svg/pe_array_tasd_dataflow__tasd2025.svg" width="600" alt="PE 阵列与分解单元间的数据流"></a></p>

> **PE 阵列与分解单元间的数据流** — Geonhwa Jeong et al., *Enabling Unstructured Sparse Acceleration on Structured Sparse Accelerators*, **MLSys 2025**，原图 Fig. 10 · [arXiv:2403.07953](https://arxiv.org/abs/2403.07953) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：PE 阵列和分解单元之间的数据流：PE 阵列的输出送进各个分解单元，变成下一层要用的结构化稀疏输入。  
> 用色：<img src="palette/pe_array_tasd_dataflow__tasd2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/sparsity_exploit_flows__tasd2025.svg"><img src="svg/sparsity_exploit_flows__tasd2025.svg" width="640" alt="利用 DNN 稀疏性的几种流程"></a></p>

> **利用 DNN 稀疏性的几种流程** — Geonhwa Jeong et al., *Enabling Unstructured Sparse Acceleration on Structured Sparse Accelerators*, **MLSys 2025**，原图 Fig. 1 · [arXiv:2403.07953](https://arxiv.org/abs/2403.07953) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：利用 DNN 稀疏性的几条路线的对比，最后一行是该文提出的做法。  
> 用色：<img src="palette/sparsity_exploit_flows__tasd2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/reconfigurable_adder_tree__phi2025.svg"><img src="svg/reconfigurable_adder_tree__phi2025.svg" width="640" alt="可重构加法树"></a></p>

> **可重构加法树** — Chiyue Wei et al., *Phi: Leveraging Pattern-based Hierarchical Sparsity for High-Efficiency Spiking Neural Networks*, **ISCA 2025**，原图 Fig. 6 · [arXiv:2505.10909](https://arxiv.org/abs/2505.10909) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：可重构加法树及其配置示例。  
> 用色：<img src="palette/reconfigurable_adder_tree__phi2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/snn_sparse_accel_overview__phi2025.svg"><img src="svg/snn_sparse_accel_overview__phi2025.svg" width="640" alt="分层稀疏 SNN 加速器结构总览"></a></p>

> **分层稀疏 SNN 加速器结构总览** — Chiyue Wei et al., *Phi: Leveraging Pattern-based Hierarchical Sparsity for High-Efficiency Spiking Neural Networks*, **ISCA 2025**，原图 Fig. 3 · [arXiv:2505.10909](https://arxiv.org/abs/2505.10909) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：利用分层稀疏模式的脉冲神经网络加速器的总体结构。  
> 用色：<img src="palette/snn_sparse_accel_overview__phi2025.svg" height="28" alt="palette">


---

## 5.5 稀疏矩阵乘引擎

### 知识要点

- **三种数据流**就是三重循环的三种嵌套顺序，计算 `C[m,n] += A[m,k] × B[k,n]`：
  - **内积（inner product）**：最外两层遍历输出的行、列，最内层把 A 的一行和 B 的一列做交集。稀疏时大量交集是空的，白白浪费。
  - **外积（outer product）**：最外层遍历 k，A 的第 k 列乘 B 的第 k 行，得到一整张部分积矩阵，最后把所有部分积矩阵**合并**。乘法阶段没有浪费，但合并很贵。
  - **Gustavson（逐行）**：对 A 第 m 行的每个非零 `A[m,k]`，取出 B 的第 k 行整体缩放，再合并进 C 的第 m 行。合并的规模小，是多数加速器的选择。
- 哪种数据流最好取决于矩阵的稀疏度和形状，所以有的加速器做成三种都支持。
- **硬件构件**：乘法器阵列；**合并 / 归约网络**（一棵树，节点是比较器或加法器：坐标相同就相加，不同就按序输出）；存坐标和指针的 FIFO；存部分和的专用存储；片外大容量存储的缓存。
- **稀疏张量代数的数据流抽象**：把任意稀疏运算表示成一张数据流图，节点是几种固定的原语：层扫描器（按坐标遍历一层 fiber）、复制器、交集 / 并集器、数组读取、运算单元、归约器、层写入器；边上流动的是坐标流、引用流、数值流，流里夹着控制记号。
- **稀疏分块**：稀疏张量每块的非零数不可预测。可以按平均情况定块大小，允许少数块“溢出”缓冲，再用额外机制处理溢出。

### 图：三种数据流

<p align="center"><a href="svg/spmspm_dataflows__flexagon2023.svg"><img src="svg/spmspm_dataflows__flexagon2023.svg" width="640" alt="矩阵乘的三种数据流：内积 / 外积 / Gustavson"></a></p>

> **矩阵乘的三种数据流：内积 / 外积 / Gustavson** — Francisco Muñoz-Martínez et al., *Flexagon: A Multi-Dataflow Sparse-Sparse Matrix Multiplication Accelerator for Efficient DNN Processing*, **ASPLOS 2023**，原图 Fig. 2 · [arXiv:2301.10852](https://arxiv.org/abs/2301.10852) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：矩阵乘的六种循环嵌套顺序（内积、外积、Gustavson 三种数据流，各分以 M 或 N 为外层两种）。为了看得清，画的是稠密矩阵。  
> 用色：<img src="palette/spmspm_dataflows__flexagon2023.svg" height="28" alt="palette">


**画法要点**

- **每一行是一种数据流，每一列是 A、B、C 三个矩阵**，六行版式完全相同，形成一张“图表式”的对照图。
- 左侧直接写出对应的**三重循环伪代码**，循环变量的缩进就是嵌套顺序。
- 矩阵上的**箭头表示遍历方向**，箭头旁标 `1 (K)`、`2 (N)`、`3 (M)`：数字是循环的内外层次，字母是遍历的维度；箭头由深到浅对应由内到外。
- 三个矩阵各用一种浅色（A 浅蓝、B 浅黄、C 浅红），当前正在访问的元素用**粗黑框**圈出；外积产生的多张部分积矩阵画成**叠放的卡片**。

### 图：合并-归约网络

<p align="center"><a href="svg/merger_reduction_network__flexagon2023.svg"><img src="svg/merger_reduction_network__flexagon2023.svg" width="760" alt="合并-归约网络（MRN）拓扑与节点微结构"></a></p>

> **合并-归约网络（MRN）拓扑与节点微结构** — Francisco Muñoz-Martínez et al., *Flexagon: A Multi-Dataflow Sparse-Sparse Matrix Multiplication Accelerator for Efficient DNN Processing*, **ASPLOS 2023**，原图 Fig. 4 · [arXiv:2301.10852](https://arxiv.org/abs/2301.10852) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：(a) 合并-归约网络的树形拓扑，(b) 加法器 / 比较器节点的微结构，(c) 乘法器的微结构。  
> 用色：<img src="palette/merger_reduction_network__flexagon2023.svg" height="28" alt="palette">


**画法要点**

- 树形网络自下而上画，左侧标层号（`Lv 0 … Lv 4`）；叶子是乘法器（圆内 `×`），内部节点是“加法器 / 比较器”可配置节点（圆内 `+/>`）。
- **两种颜色的线分别表示两类数据**：橙色 = 数值，绿色 = 坐标；每个节点的输入输出都是一对橙绿线，放大图 (b)(c) 里的信号名也用同样的颜色写。
- 配置信号用**红色粗虚线**从顶部的配置逻辑框拉到各节点，和数据线（实线）明确区分。
- 左上角有图例；右侧两个灰底小框是两种节点的微结构，运算单元用浅蓝方块，寄存器用浅黄小格，选择器用紫色小块。

<p align="center"><a href="svg/spgemm_accel_overview__flexagon2023.svg"><img src="svg/spgemm_accel_overview__flexagon2023.svg" width="600" alt="多数据流 SpMSpM 加速器总览"></a></p>

> **多数据流 SpMSpM 加速器总览** — Francisco Muñoz-Martínez et al., *Flexagon: A Multi-Dataflow Sparse-Sparse Matrix Multiplication Accelerator for Efficient DNN Processing*, **ASPLOS 2023**，原图 Fig. 3 · [arXiv:2301.10852](https://arxiv.org/abs/2301.10852) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：多数据流稀疏矩阵乘加速器的高层总览，以及它运行时经历的几个阶段。  
> 用色：<img src="palette/spgemm_accel_overview__flexagon2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/spmspm_inner_product_example__flexagon2023.svg"><img src="svg/spmspm_inner_product_example__flexagon2023.svg" width="720" alt="内积数据流运行示例"></a></p>

> **内积数据流运行示例** — Francisco Muñoz-Martínez et al., *Flexagon: A Multi-Dataflow Sparse-Sparse Matrix Multiplication Accelerator for Efficient DNN Processing*, **ASPLOS 2023**，原图 Fig. 5 · [arXiv:2301.10852](https://arxiv.org/abs/2301.10852) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：内积数据流在加速器上的运行示例：逐个阶段画出各节点的配置和数据流向。带星号的是部分和。  
> 用色：<img src="palette/spmspm_inner_product_example__flexagon2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/spmspm_outer_product_example__flexagon2023.svg"><img src="svg/spmspm_outer_product_example__flexagon2023.svg" width="720" alt="外积数据流运行示例"></a></p>

> **外积数据流运行示例** — Francisco Muñoz-Martínez et al., *Flexagon: A Multi-Dataflow Sparse-Sparse Matrix Multiplication Accelerator for Efficient DNN Processing*, **ASPLOS 2023**，原图 Fig. 6 · [arXiv:2301.10852](https://arxiv.org/abs/2301.10852) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：外积数据流的运行示例。带星号表示输出的还是部分和，不是最终结果，后面还要合并。  
> 用色：<img src="palette/spmspm_outer_product_example__flexagon2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/spmspm_gustavson_example__flexagon2023.svg"><img src="svg/spmspm_gustavson_example__flexagon2023.svg" width="720" alt="Gustavson（逐行）数据流运行示例"></a></p>

> **Gustavson（逐行）数据流运行示例** — Francisco Muñoz-Martínez et al., *Flexagon: A Multi-Dataflow Sparse-Sparse Matrix Multiplication Accelerator for Efficient DNN Processing*, **ASPLOS 2023**，原图 Fig. 7 · [arXiv:2301.10852](https://arxiv.org/abs/2301.10852) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：Gustavson（逐行）数据流的运行示例。带星号的同样是部分和。  
> 用色：<img src="palette/spmspm_gustavson_example__flexagon2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/sparse_memory_structures__flexagon2023.svg"><img src="svg/sparse_memory_structures__flexagon2023.svg" width="640" alt="稀疏加速器的片上存储结构"></a></p>

> **稀疏加速器的片上存储结构** — Francisco Muñoz-Martínez et al., *Flexagon: A Multi-Dataflow Sparse-Sparse Matrix Multiplication Accelerator for Efficient DNN Processing*, **ASPLOS 2023**，原图 Fig. 9 · [arXiv:2301.10852](https://arxiv.org/abs/2301.10852) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：加速器里的几种片上存储结构。  
> 用色：<img src="palette/sparse_memory_structures__flexagon2023.svg" height="28" alt="palette">


### 图：稀疏张量代数的数据流图

<p align="center"><a href="svg/sam_spmm_dataflow_graph__sam2023.svg"><img src="svg/sam_spmm_dataflow_graph__sam2023.svg" width="860" alt="稀疏矩阵乘的数据流图（DCSR，ikj 顺序）"></a></p>

> **稀疏矩阵乘的数据流图（DCSR，ikj 顺序）** — Olivia Hsu et al., *The Sparse Abstract Machine*, **ASPLOS 2023**，原图 Fig. 4 · [arXiv:2208.14610](https://arxiv.org/abs/2208.14610) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稀疏矩阵乘（按行的线性组合，i、k、j 顺序）的数据流图。点线、实线、双线箭头分别表示引用流、坐标流、数值流。  
> 用色：<img src="palette/sam_spmm_dataflow_graph__sam2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/sparse_union_coiteration__sam2023.svg"><img src="svg/sparse_union_coiteration__sam2023.svg" width="640" alt="并集协同迭代（union）示例"></a></p>

> **并集协同迭代（union）示例** — Olivia Hsu et al., *The Sparse Abstract Machine*, **ASPLOS 2023**，原图 Fig. 5 · [arXiv:2208.14610](https://arxiv.org/abs/2208.14610) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：并集协同迭代的例子：两个稀疏向量相加，只要任一方在某个坐标上有值就要输出。  
> 用色：<img src="palette/sparse_union_coiteration__sam2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/sparse_row_reducer__sam2023.svg"><img src="svg/sparse_row_reducer__sam2023.svg" width="640" alt="行归约器（reducer）示例"></a></p>

> **行归约器（reducer）示例** — Olivia Hsu et al., *The Sparse Abstract Machine*, **ASPLOS 2023**，原图 Fig. 7 · [arXiv:2208.14610](https://arxiv.org/abs/2208.14610) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：行归约器的例子：把前面那个示例矩阵的各列累加起来。  
> 用色：<img src="palette/sparse_row_reducer__sam2023.svg" height="28" alt="palette">


**画法要点**

- 数据流图的节点是**白底、彩色粗边框的圆角矩形**，同一类原语用同一种边框颜色（如层扫描器绿色、复制器浅蓝），框内第一行粗体写原语名，第二行等宽字体写它作用的张量和维度。
- 边按流的种类区分线型和颜色，流的名字用深色粗体标在边上。

### 图：存储层次、分块与 SpMV

<p align="center"><a href="svg/sparse_buffer_hierarchy__tailors2023.svg"><img src="svg/sparse_buffer_hierarchy__tailors2023.svg" width="640" alt="稀疏张量加速器的存储层次与缓冲溢出"></a></p>

> **稀疏张量加速器的存储层次与缓冲溢出** — Zi Yu Xue et al., *Tailors: Accelerating Sparse Tensor Algebra by Overbooking Buffer Capacity*, **MICRO 2023**，原图 Fig. 4 · [arXiv:2310.00192](https://arxiv.org/abs/2310.00192) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：左：典型的加速器存储层次（全局缓冲、PE 缓冲、运算），每个缓冲配一个地址生成器。中、右：缓冲上的几种操作，以及数据什么时候可以被释放。  
> 用色：<img src="palette/sparse_buffer_hierarchy__tailors2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/sparse_tiling_overview__tailors2023.svg"><img src="svg/sparse_tiling_overview__tailors2023.svg" width="640" alt="稀疏张量分块（tiling）概览"></a></p>

> **稀疏张量分块（tiling）概览** — Zi Yu Xue et al., *Tailors: Accelerating Sparse Tensor Algebra by Overbooking Buffer Capacity*, **MICRO 2023**，原图 Fig. 6 · [arXiv:2310.00192](https://arxiv.org/abs/2310.00192) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稀疏张量的分块过程。深色格是非零：先按全局平均稀疏度估一个初始块大小，再采样若干块（黄色虚线框）看实际占用，最后调整出最终分块（黄色实线框）。  
> 用色：<img src="palette/sparse_tiling_overview__tailors2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/topk_spmv_multicore__topkspmv2021.svg"><img src="svg/topk_spmv_multicore__topkspmv2021.svg" width="720" alt="多核 Top-K SpMV 框图（HBM + BS-CSR）"></a></p>

> **多核 Top-K SpMV 框图（HBM + BS-CSR）** — Alberto Parravicini et al., *Scaling up HBM Efficiency of Top-K SpMV for Approximate Embedding Similarity on FPGAs*, **DAC 2021**，原图 Fig. 4 · [arXiv:2103.04808](https://arxiv.org/abs/2103.04808) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：多核 Top-K 稀疏矩阵-向量乘的框图：矩阵分成若干分区，每个核处理一个分区、从 HBM 读取按包组织的压缩数据，各自求出局部的 Top-K 再汇总。  
> 用色：<img src="palette/topk_spmv_multicore__topkspmv2021.svg" height="28" alt="palette">


---

## 5.6 其他稀疏加速器

### 稀疏训练加速器

<p align="center"><a href="svg/sparse_training_arch__sparsetrain2020.svg"><img src="svg/sparse_training_arch__sparsetrain2020.svg" width="520" alt="稀疏训练加速器总体结构"></a></p>

> **稀疏训练加速器总体结构** — Pengcheng Dai et al., *SparseTrain: Exploiting Dataflow Sparsity for Efficient Convolutional Neural Networks Training*, **DAC 2020**，原图 Fig. 7a · [arXiv:2007.13595](https://arxiv.org/abs/2007.13595) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稀疏训练加速器的总体结构：控制器、缓冲、一组 PE 和后处理单元，外接片外存储。  
> 用色：<img src="palette/sparse_training_arch__sparsetrain2020.svg" height="28" alt="palette">


<p align="center"><a href="svg/sparse_training_pe__sparsetrain2020.svg"><img src="svg/sparse_training_pe__sparsetrain2020.svg" width="480" alt="处理单元（PE）"></a></p>

> **处理单元（PE）** — Pengcheng Dai et al., *SparseTrain: Exploiting Dataflow Sparsity for Efficient Convolutional Neural Networks Training*, **DAC 2020**，原图 Fig. 7c · [arXiv:2007.13595](https://arxiv.org/abs/2007.13595) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：处理单元（PE）：几个端口各带格式转换器，中间是乘加单元，另有寄存器和数据合并器。  
> 用色：<img src="palette/sparse_training_pe__sparsetrain2020.svg" height="28" alt="palette">


<p align="center"><a href="svg/sparse_training_ppu__sparsetrain2020.svg"><img src="svg/sparse_training_ppu__sparsetrain2020.svg" width="360" alt="后处理单元（PPU）"></a></p>

> **后处理单元（PPU）** — Pengcheng Dai et al., *SparseTrain: Exploiting Dataflow Sparsity for Efficient Convolutional Neural Networks Training*, **DAC 2020**，原图 Fig. 7b · [arXiv:2007.13595](https://arxiv.org/abs/2007.13595) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：后处理单元（PPU）：累加、ReLU 和格式转换。  
> 用色：<img src="palette/sparse_training_ppu__sparsetrain2020.svg" height="28" alt="palette">


### 稀疏三值大模型加速器

<p align="center"><a href="svg/sparse_ternary_llm_arch__sparta2027.svg"><img src="svg/sparse_ternary_llm_arch__sparta2027.svg" width="600" alt="稀疏三值 LLM 加速器结构总览"></a></p>

> **稀疏三值 LLM 加速器结构总览** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 8 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稀疏三值大模型加速器的结构总览。  
> 用色：<img src="palette/sparse_ternary_llm_arch__sparta2027.svg" height="28" alt="palette">


<p align="center"><a href="svg/ternary_spmm_bitserial_dataflow__sparta2027.svg"><img src="svg/ternary_spmm_bitserial_dataflow__sparta2027.svg" width="640" alt="三值 SpMM/SpMV 与位串行注意力的统一数据流"></a></p>

> **三值 SpMM/SpMV 与位串行注意力的统一数据流** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 7 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：把三值权重的稀疏矩阵乘和位串行注意力统一到同一套数据流里：(a) 解码阶段的稀疏矩阵-向量乘，(b) 预填充阶段的稀疏矩阵-矩阵乘，(c) 位串行注意力。  
> 用色：<img src="palette/ternary_spmm_bitserial_dataflow__sparta2027.svg" height="28" alt="palette">


---

## 本层还缺什么

- 这个方向最常被引用的几张图（LogicNets、LUTNet 原文、EIE 的 PE、SCNN 的笛卡尔积 PE、SpArch 的合并树、Sextans / Serpens 的 HBM SpMM 结构、*Unrolling Ternary Neural Networks*、HPIPE）都**不是 CC 许可**，不能放进仓库。出处和图号见 [仅索引清单](../INDEX_ONLY.md#第5层--稀疏运算引擎与全展开图)。
- 稀疏三角求解、图计算引擎这两类这一轮没有收。
