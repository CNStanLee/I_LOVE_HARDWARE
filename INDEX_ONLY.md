# 仅索引清单：值得学、但不能放进仓库的经典图

这些论文在 arXiv 上用的是默认许可（arXiv non-exclusive distribution license），**读者可以看，但别人不能再分发**，所以图没有收进仓库。这里只记录“哪篇论文的第几张图画了什么”，点链接去原文看。

- 图号是按 arXiv 版 LaTeX 源码里 figure 的出现顺序推得的，和正式出版版本可能差一两位，仅供定位。
- “看点”一栏是我自己的概括，不是原图题。
- 如果作者之后把 arXiv 许可改成 CC，或者论文有 CC 许可的开放获取正式版，就可以按 [README](README.md#怎样新增一张图) 里的流程把图收进来。

---

## 第1层 · FPGA 组件与结构

| 论文 | 出处 | 看哪张图 | 看点 |
|---|---|---|---|
| LUXOR: An FPGA Logic Cell Architecture for Efficient Compressor Tree Implementations | FPGA 2020 · [arXiv:2003.03043](https://arxiv.org/abs/2003.03043) | Fig. 5 | Xilinx slice 与 Intel ALM 的基本逻辑单元并排画出，改动部分用红色标出。学“在厂商原结构上标改动”的画法 |
| 同上 | 同上 | Fig. 1、3、4 | (3:2) 计数器、(4:2) 压缩器的点图记法；行波进位加法器与进位保留加法器的对比 |
| Xilinx 7 Series / UltraScale CLB、DSP、存储资源用户手册 | UG474、UG574、UG579、UG573（厂商文档，版权归 AMD） | CLB / slice 结构图、DSP48E2 完整框图、RAMB36 框图 | 工业界的“标准画法”：slice 内 LUT、进位链、FF、各级 MUX 的完整连接关系 |
| Intel Stratix 10 / Agilex 逻辑阵列块与 ALM 手册 | 厂商文档，版权归 Intel / Altera | ALM 高层框图、各工作模式图 | ALM 的正常 / 算术 / 共享算术模式 |
| FPGA Architecture: Principles and Progression（Boutros & Betz） | IEEE Circuits and Systems Magazine, 2021 | 全文 | 可编程逻辑、布线、DSP、BRAM、时钟、I/O 的演进综述，本层缺的布线结构图基本都能在这里找到 |

## 第2层 · ASIC 组件与结构

| 论文 | 出处 | 看哪张图 | 看点 |
|---|---|---|---|
| Ara: A 1 GHz+ Scalable and Energy-Efficient RISC-V Vector Processor … | IEEE TVLSI 2020 · [arXiv:1906.00478](https://arxiv.org/abs/1906.00478) | Fig. 3 | 向量处理器顶层框图 + 单个 lane 的内部结构 |
| The Cost of Application-Class Processing（CVA6 / Ariane） | IEEE TVLSI 2019 · [arXiv:1904.05442](https://arxiv.org/abs/1904.05442) | 核流水线框图 | 六级流水应用级 RISC-V 核：取指、译码、发射、执行、提交各级的模块划分 |
| Manticore: A 4096-core RISC-V Chiplet Architecture … | IEEE Micro 2021 · [arXiv:2008.06502](https://arxiv.org/abs/2008.06502) | Fig. 3、4 | chiplet 内的存储层次；基于 Snitch 的计算集群简化框图 |
| FPnew: An Open-Source Multi-Format Floating-Point Unit Architecture … | IEEE TVLSI 2021 · [arXiv:2007.01530](https://arxiv.org/abs/2007.01530) | Fig. 2、3、5 | 多格式浮点单元的层次化数据通路；SoC 平面布局与芯片显微照片配框图 |
| FlooNoC: A Multi-Tbps Wide NoC for Heterogeneous AXI4 Traffic | [arXiv:2305.08562](https://arxiv.org/abs/2305.08562) | Fig. 1、2 | 带重排缓冲的 AXI 网络接口；一个 flit 的字段格式图 |
| Neural Cache: Bit-Serial In-Cache Acceleration of Deep Neural Networks | ISCA 2018 · [arXiv:1805.03718](https://arxiv.org/abs/1805.03718) | Fig. 2、6、7、11 | SRAM 位线计算电路、位线外围电路、转置存储单元、SRAM 阵列版图。本层缺的“SRAM 电路级画法”主要看这篇 |
| 同上 | 同上 | Fig. 4、5 | 位串行加法、乘法在存储阵列里一步一步怎么做 |

## 第3层 · FPGA 运算结构

| 论文 | 出处 | 看哪张图 | 看点 |
|---|---|---|---|
| BISMO: A Scalable Bit-Serial Matrix Multiplication Overlay … | FPL 2018 · [arXiv:1806.08862](https://arxiv.org/abs/1806.08862) | Fig. 2、3、4 | 位串行矩阵乘 overlay 的总体结构、数据通路关键部件、点积单元（与门 + popcount + 移位累加） |
| LUXOR | FPGA 2020 · [arXiv:2003.03043](https://arxiv.org/abs/2003.03043) | Fig. 8 | 同一个多操作数加法在基线架构和改进架构上的压缩树点图对比 |
| Fast inference of deep neural networks in FPGAs for particle physics（hls4ml） | JINST 2018 · [arXiv:1804.06913](https://arxiv.org/abs/1804.06913) | Fig. 8 | “复用因子”示意：同一组乘法在全并行和分时复用时各用多少个乘法器 |
| FloPoCo 系列（de Dinechin 等） | ARITH / FPL 多篇，HAL 开放存档 | 乘法器 tiling、位堆（bit heap）图 | FPGA 上把大乘法拆成 DSP 块 + LUT 小乘法器的“铺砖”图，以及位堆压缩的点图 |

## 第4层 · 神经网络加速器结构

| 论文 | 出处 | 看哪张图 | 看点 |
|---|---|---|---|
| Efficient Processing of Deep Neural Networks: A Tutorial and Survey | Proc. IEEE 2017 · [arXiv:1703.09039](https://arxiv.org/abs/1703.09039) | Fig. 22、23、25 | 存储层次与搬运能耗；DNN 中的数据复用机会；权重驻留 / 输出驻留 / 无本地复用三种数据流。这几张是整个领域引用最多的示意图 |
| 同上 | 同上 | Fig. 18、19、27、28 | 全连接 / 卷积怎样映射成矩阵乘；行驻留数据流在 PE 内和阵列内的复用 |
| Eyeriss v2: A Flexible Accelerator for Emerging Deep Neural Networks on Mobile Devices | IEEE JETCAS 2019 · [arXiv:1807.07928](https://arxiv.org/abs/1807.07928) | Fig. 6、8–13、17 | 顶层结构；层次化 mesh 网络及其几种工作模式；支持压缩格式的 PE 结构 |
| EIE: Efficient Inference Engine on Compressed Deep Neural Network | ISCA 2016 · [arXiv:1602.01528](https://arxiv.org/abs/1602.01528) | Fig. 3、4、5 | 压缩稀疏列格式在存储器里的排布；前导非零检测节点与 PE 结构；单个 PE 的版图 |
| SCNN: An Accelerator for Compressed-sparse Convolutional Neural Networks | ISCA 2017 · [arXiv:1708.04485](https://arxiv.org/abs/1708.04485) | Fig. 5、6 | 整体结构；采用笛卡尔积稀疏数据流的 PE（乘法器阵列 + 坐标计算 + 分散累加） |
| ESE: Efficient Speech Recognition Engine with Sparse LSTM on FPGA | FPGA 2017 · [arXiv:1612.00694](https://arxiv.org/abs/1612.00694) | Fig. 7、10、11、12 | 稀疏权重的编码与对齐；系统结构；状态流；存储管理单元 |
| FINN: A Framework for Fast, Scalable Binarized Neural Network Inference | FPGA 2017 · [arXiv:1612.07119](https://arxiv.org/abs/1612.07119) | Fig. 5、6 | 矩阵-向量-阈值单元（MVTU）总览与 PE 数据通路（XNOR + popcount + 阈值比较） |
| FINN-R | ACM TRETS 2018 · [arXiv:1809.04570](https://arxiv.org/abs/1809.04570) | Fig. 10 | 逐层定制的流式数据流结构，与带回环的单引擎结构对比 |
| Gemmini: Enabling Systematic Deep-Learning Architecture Evaluation via Full-Stack Integration | DAC 2021 · [arXiv:1911.09925](https://arxiv.org/abs/1911.09925) | Fig. 1、3 | 加速器生成器的结构模板；脉动阵列式与向量并行式两种空间结构的对比 |
| HPIPE: Heterogeneous Layer-Pipelined and Sparse-Aware CNN Inference for FPGAs | FPT 2020 · [arXiv:2007.10451](https://arxiv.org/abs/2007.10451) | Fig. 2、5、6 | 激活值分区结构；网络前几层到硬件模块的映射；卷积模块框图 |

## 第5层 · 稀疏运算引擎与全展开图

| 论文 | 出处 | 看哪张图 | 看点 |
|---|---|---|---|
| LogicNets: Co-Designed Neural Networks and Circuits for Extreme-Throughput Applications | FPL 2020 · [arXiv:2004.03021](https://arxiv.org/abs/2004.03021) | Fig. 1、2、3 | 两种专用推理结构的对比；一个带 BN 的 6 输入神经元怎样等价成一个 6 输入 LUT；稀疏网络示例与 LUT 代价计算 |
| LUTNet: Rethinking Inference in FPGA Soft Logic | FCCM 2019 · [arXiv:1904.00938](https://arxiv.org/abs/1904.00938) | 结构示意图 | 用 K-LUT 取代 XNOR 的最初提法 |
| Unrolling Ternary Neural Networks | ACM TRETS 2019 · [arXiv:1909.04509](https://arxiv.org/abs/1909.04509) | 展开卷积的结构图 | 三值权重全展开后，卷积变成带公共子表达式消除的加法树 |
| SpArch: Efficient Architecture for Sparse Matrix Multiplication | HPCA 2020 · [arXiv:2002.08947](https://arxiv.org/abs/2002.08947) | Fig. 3、4、5、8、10 | 比较器阵列合并器及其层次化版本；合并树；决定合并顺序的 Huffman 树调度；系统结构 |
| Sextans: A Streaming Accelerator for General-Purpose Sparse-Matrix Dense-Matrix Multiplication | FPGA 2022 · [arXiv:2109.11081](https://arxiv.org/abs/2109.11081) | Fig. 2、3、4、5 | 整体结构；稀疏矩阵分区；PEG / PE / PU 三级结构；非零元素调度 |
| Serpens: A High Bandwidth Memory Based Accelerator for General-Purpose Sparse Matrix-Vector Multiplication | DAC 2022 · [arXiv:2111.12555](https://arxiv.org/abs/2111.12555) | Fig. 1、2 | 基于 HBM 多通道的 SpMV 结构；非零元素的“着色”与重排 |
| Hardware Acceleration of Sparse and Irregular Tensor Computations of ML Models: A Survey and Insights | Proc. IEEE 2021 · [arXiv:2007.00864](https://arxiv.org/abs/2007.00864) | Fig. 1、2、4、7 | 稀疏加速器的通用框图；常见稀疏结构；各种稀疏编码格式并排对比。想系统了解这个方向先看这篇 |
| 同上 | 同上 | Fig. 19、21、22、24 | 可配置互连与可配置归约树；稀疏 PE 流水线；常用数据流 |
| Deep Differentiable Logic Gate Networks | NeurIPS 2022 · [arXiv:2210.08277](https://arxiv.org/abs/2210.08277) | Fig. 1 | 可微逻辑门网络总览：每个节点是一个二输入逻辑门 |

---

## 这份清单怎么来的

`catalog/candidates.tsv` 记录了这一轮检索到的全部 526 篇顶刊顶会候选论文，`catalog/licenses.tsv` 是逐篇核验的许可结果。运行下面的命令可以列出某一层所有“非 CC 许可”的论文：

```powershell
perl tools/cc_candidates.pl 5 --all
```
