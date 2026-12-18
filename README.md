# I_LOVE_HARDWARE

硬件结构图的学习图库：把 FPGA / ASIC / 加速器里常见的资源和结构，按“顶刊顶会论文里是怎么画的”整理出来，配上知识要点、画法要点和配色数据。

- **图全部是论文作者的原图**，从 arXiv 上的 LaTeX 源码包里取出矢量 PDF，无损转成 SVG，没有任何重画或修改。（“先认识零件”一节里的零件小图是从这些原图上裁下来的局部，同样不重画。）
- **只收 Creative Commons 许可的论文**，每张图的出处、原图号、许可都有记录。
- 目前共 **157 张图，来自 51 篇论文**。

## 内容

| 层 | 内容 | 图数 | 入口 |
|---|---|---:|---|
| 1 | FPGA 组件与结构：逻辑块（LUT / FF / 进位链 / ALM）、BRAM、硬核块、器件排布 | 18 | [1_fpga_components](1_fpga_components/README.md) |
| 2 | ASIC 组件与结构：核与众核 tile、片上互连、SRAM / 存内计算宏、电源门控、chiplet | 16 | [2_asic_components](2_asic_components/README.md) |
| 3 | FPGA 运算结构：DSP 打包、乘法器（部分积 / 压缩树 / 前缀加法）、MAC、常数乘加法器图、CORDIC、硬核级联 | 28 | [3_fpga_arithmetic](3_fpga_arithmetic/README.md) |
| 4 | 神经网络加速器：脉动阵列与各种驻留数据流、流式加速器、overlay / NPU、Transformer 加速器 | 36 | [4_nn_accelerators](4_nn_accelerators/README.md) |
| 5 | 稀疏运算引擎与全展开图：全展开 DNN、LUT 即神经元、稀疏格式、稀疏数据通路、稀疏矩阵乘引擎 | 59 | [5_sparse_unrolled](5_sparse_unrolled/README.md) |

配套文档：

| 文档 | 内容 |
|---|---|
| [STYLE.md](STYLE.md) | **画法与配色总结**：配色统计、三套可直接套用的色板、用色规则、符号约定、版式约定、字体 |
| [PALETTES.md](PALETTES.md) | 每张图实际用到的颜色（十六进制）和它属于哪套色板（自动生成） |
| [SOURCES.md](SOURCES.md) | 每张图的论文、会议、原图号、许可（自动生成） |
| [INDEX_ONLY.md](INDEX_ONLY.md) | 许可不允许收录的经典图（EIE、Eyeriss、FINN、LogicNets、SpArch 等）：只列出处和图号 |
| `gallery.html` | 本地总览页，双击用浏览器打开，可以一屏浏览全部图 |
| [book/I_LOVE_HARDWARE_book_A4.pdf](book/I_LOVE_HARDWARE_book_A4.pdf) | **A4 打印版 PDF 图册**（104 页）：五章图文 + 画法与配色总结 + 两个附录，每张图配中文讲解、出处和色值；小图与讲解左右并排，一页两三张图，有页眉和页码 |
| [book/I_LOVE_HARDWARE_book.pdf](book/I_LOVE_HARDWARE_book.pdf) | **手机版 PDF 图册**（284 页）：内容与 A4 版相同，按手机屏幕比例排，一页一张图；宽图排在横版页上 |

第 1 层开头有一节[“先认识零件”](1_fpga_components/README.md#10-先认识零件fpga-里有哪些资源)：一张总览表列出 FPGA 里的各类资源（是什么、两家厂商各自怎么叫、论文图里怎么画），再用从论文图上裁下来的 22 张零件小图逐个介绍 LUT、选择器、触发器、进位链、连接盒、DSP 各级等。第一次看这类结构图，建议从这一节读起。

每层目录的结构：

```
1_fpga_components/
  README.md     说明文档（由 notes.md 生成，图、出处、色卡自动填入）
  notes.md      人工撰写的知识要点与画法要点，要改内容改这个
  svg/          论文原图（SVG，文件头注释里写有出处与许可）
  palette/      每张图的色卡（SVG）
  parts/        零件图：从本库的论文图上裁出的局部（目前只有第 1、3 层有）
```

## 取图原则

1. **只从硬件方向的顶刊顶会论文里取图**，不自己画。51 篇论文的分布：FPL 10、DAC 6、FPGA 4、MICRO 4、HPCA 4、ASPLOS 4、FCCM 3、IEEE TC 2、ICCAD 2、FPT 2、ISCA 1、IEEE TVLSI 1、ACM TRETS 1、ACM TODAES 1，另有 DATE、ASP-DAC、MLSys、ISCAS、IEEE TCAS-AI 各 1。
   - 其中有 3 项不算严格意义上的顶会正式论文，已在 `catalog/papers.txt` 里标明，介意的话可以删掉：AoCStream（FPGA 2023 的 poster）、一篇 ISCAS 2026 的芯片论文、NeuraLUT-Assemble（arXiv 元数据没写发表处，我没能核实）。
2. **只取矢量原图**。来源是 arXiv 源码包里作者自己的 PDF 图，用 `pdftocairo` 转成 SVG，线条、字体、颜色与论文中完全一致。位图不收。
3. **只收 CC 许可的论文**。逐篇读取 arXiv 摘要页上的许可声明。这一轮检索到 526 篇候选论文，其中 203 篇（约四成）是 CC 许可。
   - 许可分布：CC BY × 93 张，CC BY-NC-ND × 24，CC BY-NC-SA × 20，CC BY-SA × 11，CC0 × 9。
   - 带 **ND** 的图只能原样使用，不能改画；带 **NC** 的不能商用；带 **SA** 的衍生作品要沿用同样的许可。
   - 很多经典论文（EIE、SCNN、Eyeriss、FINN、hls4ml、LogicNets、Gemmini、SpArch …）在 arXiv 上是默认许可，不允许别人再分发，所以它们的图**没有**收进来，只在 [INDEX_ONLY.md](INDEX_ONLY.md) 里给出处和图号。

## 怎样新增一张图

需要：Git Bash（自带 `perl`、`curl`、`tar`）和 MiKTeX（自带 `pdftocairo`、`pdfinfo`、`pdffonts`）。下面的命令都在 Git Bash 里、仓库根目录下运行。

```bash
# 1. 查这篇论文的许可（结果追加到 catalog/licenses.tsv）
echo 2407.06033 > /tmp/ids.txt
perl tools/arxiv_license.pl /tmp/ids.txt catalog/licenses.tsv

# 2. 下载源码包，列出里面的图（图号、文件、图题）
bash tools/fetch_arxiv.sh 2407.06033
perl tools/list_figs.pl 2407.06033

# 3. 想先看一眼某张图
bash tools/preview.sh 2407.06033 figures/fpga_arch.pdf

# 4. 在 catalog/papers.txt 加一行论文、在 catalog/figures.txt 加一行图，然后
perl tools/arxiv_meta.pl --from-papers
perl tools/build.pl
```

`build.pl` 会重新生成全部 SVG、色卡、各层 README、SOURCES.md、PALETTES.md 和 gallery.html。非 CC 许可的论文会被跳过并提示。

每张图的中文讲解写在 `catalog/explain.txt`（一行一张：`slug | 讲解`），会同时出现在各层 README 和 PDF 图册里。

想在说明文档里放一张图，在对应层的 `notes.md` 里写 `{{fig:图的slug}}`（可加宽度：`{{fig:slug|600}}`），图、出处、许可、色卡会自动填进去；没被引用的图会自动列在文末。

想单独介绍某张图里的一个局部（零件图），在 `catalog/parts.txt` 加一行 `id | 来源图 slug | x,y,w,h | 中文名`（裁剪框用来源 SVG 的坐标），再在 `notes.md` 的表格单元格里写 `{{part:id 宽度}}`。零件图只裁剪、不重画；来源图的许可带 ND 时 `build.pl` 会拒绝，这种图只能整张放出来，另配一张对照表。

刚克隆下来的仓库没有 `.cache/` 里的论文源码包，这时 `build.pl` 会沿用仓库里已有的 SVG，只重新生成零件图、文档和数据，所以只改文字不需要重新下载论文。

重新生成 PDF 图册（需要本机有 Chrome 或 Edge，用它的无头模式打印；另需 `pdftotext` 来定位目录页码）：

```bash
perl tools/build.pl                # 先更新图和数据
perl tools/build_book.pl           # A4 打印版：book/I_LOVE_HARDWARE_book_A4.pdf
perl tools/build_book.pl --phone   # 手机版：book/I_LOVE_HARDWARE_book.pdf
perl tools/build_book.pl --all     # 两版都生成
```

A4 版里每张图的大小由 `{{fig:slug|宽度}}` 里的宽度和图的宽高比决定：较窄的图排在左边、讲解在右边，宽图或写了 700 以上宽度的图尽量排满版心、讲解在图下分两栏。打印时选 A4、实际大小（100%）、双面即可。

想找更多候选论文：在 `catalog/queries.txt` 里加检索式，运行 `perl tools/arxiv_discover.pl catalog/queries.txt catalog/candidates.tsv`，再用 `perl tools/cc_candidates.pl <层号>` 列出其中 CC 许可的。

## 路线图

- [x] 第一步：SVG 图库 + 说明文档 + 画法与配色总结（本次完成）
- [x] 手机版 PDF 图册（`book/`）
- [x] A4 打印版 PDF 图册；第 1 层开头的“先认识零件”（资源总览表 + 零件小图）
- [ ] 第二步：做成 Visio 模具库（`.vssx`）。形状清单、两套主题色、线型和字体的方案见 [STYLE.md 第 7 节](STYLE.md#7-给-visio-库的落地建议)
- [ ] 补齐各层 README 末尾“本层还缺什么”里列出的内容：FPGA 布线结构、时钟网络、标准单元与 SRAM 位单元电路、Booth / Karatsuba / 除法 / FFT 等

## 已知不足

- **原图号可能有偏差**：图号是按 arXiv 版源码里 figure 的顺序推出来的，和正式出版版本可能差一两位。
- **少数图内嵌位图**：PowerPoint / Visio 导出的 PDF 有时会把阴影、图标栅格化，这些图在 SOURCES.md 里标了“含位图”。
- **个别字体被替换**：原 PDF 没有内嵌的字体（如 Symbol）在转换时用了替代字体，极少数符号可能和论文里略有出入，建议对照原文。
- **第 1、2 层偏薄**：器件 / 电路级的图多出自厂商手册和 JSSC / ISSCC，这两类来源都不是 CC 许可。

## 许可

`svg/` 下的每张图沿用其原论文的许可（见文件头注释和 [SOURCES.md](SOURCES.md)），使用时请按各自许可的要求署名。本仓库对这些图只做了格式转换。

`parts/` 下的零件图是从 `svg/` 里的图上裁出的局部，只裁剪、不重画、不改色，属于对原图的改动，所以只取自许可允许演绎的图（CC BY、CC BY-SA、CC0），并沿用来源图的许可；每张的来源和裁剪范围写在文件头注释和 [SOURCES.md](SOURCES.md) 里。
