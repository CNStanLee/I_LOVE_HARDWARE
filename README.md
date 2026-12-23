# I_LOVE_HARDWARE

硬件论文配图的学习图库：把 FPGA / ASIC / 加速器里常见的资源和结构，按“顶刊顶会论文里是怎么画的”整理出来，配上知识要点、画法要点和配色数据；另有一层专门收同一批论文里的**结果图**（实验数据的柱状图、折线图、散点图等），分析它们的图型、用途、样式和配色。

- **图全部是论文作者的原图**，从 arXiv 上的 LaTeX 源码包里取出矢量 PDF，无损转成 SVG，没有任何重画或修改。（“先认识零件”一节里的零件小图是从这些原图上裁下来的局部，同样不重画。）
- **只收 Creative Commons 许可的论文**，每张图的出处、原图号、许可都有记录。
- 目前共 **281 张图，来自 51 篇论文**：157 张结构图（第 1–5 层）和 124 张结果图（第 6 层）。

## 内容

| 层 | 内容 | 图数 | 入口 |
|---|---|---:|---|
| 1 | FPGA 组件与结构：逻辑块（LUT / FF / 进位链 / ALM）、BRAM、硬核块、器件排布 | 18 | [1_fpga_components](1_fpga_components/README.md) |
| 2 | ASIC 组件与结构：核与众核 tile、片上互连、SRAM / 存内计算宏、电源门控、chiplet | 16 | [2_asic_components](2_asic_components/README.md) |
| 3 | FPGA 运算结构：DSP 打包、乘法器（部分积 / 压缩树 / 前缀加法）、MAC、常数乘加法器图、CORDIC、硬核级联 | 28 | [3_fpga_arithmetic](3_fpga_arithmetic/README.md) |
| 4 | 神经网络加速器：脉动阵列与各种驻留数据流、流式加速器、overlay / NPU、Transformer 加速器 | 36 | [4_nn_accelerators](4_nn_accelerators/README.md) |
| 5 | 稀疏运算引擎与全展开图：全展开 DNN、LUT 即神经元、稀疏格式、稀疏数据通路、稀疏矩阵乘引擎 | 59 | [5_sparse_unrolled](5_sparse_unrolled/README.md) |
| 6 | **结果图**：实验数据怎么画。分组柱状图、柱线组合图、构成分解、折线图、散点与 Pareto 前沿、分布图、热力图、消融、时间线、版图与芯片实测；附图型和用途的统计、配色、样式约定和检查清单 | 124 | [6_result_figures](6_result_figures/README.md) |

第 6 层和前五层的角度不一样：前五层按“画的是什么硬件”分，第 6 层按“这张图要回答什么问题”分。这 51 篇论文一共有 260 张结果图，每一张的图型和用途都记在 `catalog/result_figures.tsv` 里，其中 124 张收了进来，每张另外标注了画法（对数轴、纹理、双轴、图例位置等），统计表由这些标注生成。

配套文档：

| 文档 | 内容 |
|---|---|
| [STYLE.md](STYLE.md) | **结构图的画法与配色总结**：配色统计、三套可直接套用的色板、用色规则、符号约定、版式约定、字体。结果图的配色和样式写在第 6 层自己的 [6.13](6_result_figures/README.md#613-配色)、[6.14](6_result_figures/README.md#614-样式约定) 两节 |
| [PALETTES.md](PALETTES.md) | 每张图实际用到的颜色（十六进制）和它属于哪套色板（自动生成） |
| [SOURCES.md](SOURCES.md) | 每张图的论文、会议、原图号、许可（自动生成） |
| [INDEX_ONLY.md](INDEX_ONLY.md) | 许可不允许收录的经典图（EIE、Eyeriss、FINN、LogicNets、SpArch 等）：只列出处和图号 |
| `gallery.html` | 本地总览页，双击用浏览器打开，可以一屏浏览全部图 |
| [book/I_LOVE_HARDWARE_book_A4.pdf](book/I_LOVE_HARDWARE_book_A4.pdf) | **A4 打印版 PDF 图册**（174 页）：六章图文 + 结构图的画法与配色总结 + 两个附录，每张图配中文讲解、出处和色值；小图与讲解左右并排，一页两三张图，有页眉和页码 |
| [book/I_LOVE_HARDWARE_book.pdf](book/I_LOVE_HARDWARE_book.pdf) | **手机版 PDF 图册**（440 页）：内容与 A4 版相同，按手机屏幕比例排，一页一张图；宽图排在横版页上 |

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

第 6 层多出来的数据都在 `catalog/` 下：

```
catalog/result_figures.tsv   51 篇论文里的全部 260 张结果图：图号、图型、用途、是否收录（人工归类）
catalog/charts.txt           已收录的 124 张的图型 / 用途 / 样式标签（人工标注，文件开头有标签的含义）
catalog/figures_meta.tsv     每张图是用什么软件导出的、内嵌了哪些字体（读自原始 PDF 的元数据）
catalog/paper_figures.tsv    每篇论文一共多少张图
catalog/stats/*.md           由 tools/chart_stats.pl 生成的统计表，notes.md 里用 {{stats:名字}} 引用
```

## 取图原则

1. **只从硬件方向的顶刊顶会论文里取图**，不自己画。51 篇论文的分布：FPL 10、DAC 6、FPGA 4、MICRO 4、HPCA 4、ASPLOS 4、FCCM 3、IEEE TC 2、ICCAD 2、FPT 2、ISCA 1、IEEE TVLSI 1、ACM TRETS 1、ACM TODAES 1，另有 DATE、ASP-DAC、MLSys、ISCAS、IEEE TCAS-AI 各 1。
   - 其中有 3 项不算严格意义上的顶会正式论文，已在 `catalog/papers.txt` 里标明，介意的话可以删掉：AoCStream（FPGA 2023 的 poster）、一篇 ISCAS 2026 的芯片论文、NeuraLUT-Assemble（arXiv 元数据没写发表处，我没能核实）。
2. **只取矢量原图**。来源是 arXiv 源码包里作者自己的 PDF 图，用 `pdftocairo` 转成 SVG，线条、字体、颜色与论文中完全一致。位图不收。
   - 第 6 层有 11 张图是作者用 pgfplots 直接画在 LaTeX 源码里的，源码包里没有单独的图文件。这些图从 arXiv 上编译好的论文 PDF 的页面上按图的范围裁出（`catalog/figures.txt` 里源文件写成 `@paper.pdf#p=页&crop=x,y,w,h`），同样是矢量、同样不改动内容。带 ND 许可的论文不这样裁。
3. **只收 CC 许可的论文**。逐篇读取 arXiv 摘要页上的许可声明。这一轮检索到 526 篇候选论文，其中 203 篇（约四成）是 CC 许可。
   - 许可分布：CC BY × 170 张，CC BY-NC-ND × 46，CC BY-NC-SA × 35，CC BY-SA × 15，CC0 × 15。
   - 带 **ND** 的图只能原样使用，不能改画；带 **NC** 的不能商用；带 **SA** 的衍生作品要沿用同样的许可。
   - 很多经典论文（EIE、SCNN、Eyeriss、FINN、hls4ml、LogicNets、Gemmini、SpArch …）在 arXiv 上是默认许可，不允许别人再分发，所以它们的图**没有**收进来，只在 [INDEX_ONLY.md](INDEX_ONLY.md) 里给出处和图号。

## 怎样新增一张图

需要：`perl`、`curl`、`tar` 和 poppler 的命令行工具（`pdftocairo`、`pdfinfo`、`pdffonts`、`pdftotext`、`pdfimages`、`pdftoppm`）。Windows 上用 Git Bash 加 MiKTeX 即可，Linux 上装 `poppler-utils`。下面的命令都在仓库根目录下运行。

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

`build.pl` 会转换新加的图，并重新生成色卡、各层 README、SOURCES.md、PALETTES.md 和 gallery.html。非 CC 许可的论文会被跳过并提示。

仓库里已经有的 SVG **不会被重新转换**：不同版本的 `pdftocairo` 输出的 SVG 文本不完全相同，全部重转会让每个文件都出现没有意义的改动。出处信息（图号、会议名）变了的时候只改写文件头的注释。确实要重转，用 `perl tools/build.pl --only <slug前缀>` 重转指定的图，或 `--force` 全部重转。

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

### 新增一张结果图

```bash
# 1. 下载源码包和编译好的 PDF（PDF 用来核对图号，也用来裁 pgfplots 画的图）
bash tools/fetch_arxiv.sh --pdf 2407.06033

# 2. 盘点全部论文的图：图号、图题、所在章节、正文里引用它的句子 -> .cache/inventory.tsv
#    同时更新 catalog/paper_figures.tsv 和 result_figures.tsv 里“单栏 / 通栏”一列
perl tools/inventory_figs.pl

# 3. 在 catalog/figures.txt 加一行（层号写 6），在 catalog/explain.txt 写讲解，
#    在 catalog/charts.txt 标图型 / 用途 / 样式，在 catalog/result_figures.tsv 里补上 slug

# 4. 读出绘图工具和字体，重新生成统计表和文档
perl tools/fig_meta.pl --catalog
perl tools/build.pl
```

`catalog/result_figures.tsv` 和 `catalog/charts.txt` 是人工看图归类的结果；`build.pl` 每次都会调用 `tools/chart_stats.pl`，按这两份清单重新算一遍 `catalog/stats/` 里的统计表，所以第 6 层文档里的数字不用手改。

## 路线图

- [x] 第一步：SVG 图库 + 说明文档 + 画法与配色总结（本次完成）
- [x] 手机版 PDF 图册（`book/`）
- [x] A4 打印版 PDF 图册；第 1 层开头的“先认识零件”（资源总览表 + 零件小图）
- [x] 第 6 层：结果图（图型与用途统计、124 张原图、配色、样式约定、检查清单）；用编译好的论文 PDF 核对全部图号
- [ ] 第二步：做成 Visio 模具库（`.vssx`）。形状清单、两套主题色、线型和字体的方案见 [STYLE.md 第 7 节](STYLE.md#7-给-visio-库的落地建议)
- [ ] 补齐各层 README 末尾“本层还缺什么”里列出的内容：FPGA 布线结构、时钟网络、标准单元与 SRAM 位单元电路、Booth / Karatsuba / 除法 / FFT 等

## 已知不足

- **原图号以 arXiv 版为准**：图号用 arXiv 上编译好的 PDF 核对过（`tools/inventory_figs.pl` 拿图题文字到 PDF 里去对），和正式出版的版本仍可能差一两位。有 3 张 S2TA 的图，图文件在源码包里，但 arXiv 版正文没有用到（在源码里被 `\iffalse` 关掉了），出处里写的是“源码包内的图”。
- **第 6 层的归类是人工做的**：每张结果图属于什么图型、用来说明什么、用了哪些画法，是逐张看图后标注的，个别图怎么归类可以有不同看法。
- **新旧 SVG 的写法略有不同**：前五层的图是在 Windows 上用较新的 `pdftocairo` 转的，第 6 层是在 Linux 上用 poppler 22.02 转的，SVG 根元素的写法不一样（后者的宽高带 `pt`），显示效果没有区别。
- **少数图内嵌位图**：PowerPoint / Visio 导出的 PDF 有时会把阴影、图标栅格化，这些图在 SOURCES.md 里标了“含位图”。
- **个别字体被替换**：原 PDF 没有内嵌的字体（如 Symbol）在转换时用了替代字体，极少数符号可能和论文里略有出入，建议对照原文。
- **第 1、2 层偏薄**：器件 / 电路级的图多出自厂商手册和 JSSC / ISSCC，这两类来源都不是 CC 许可。

## 许可

`svg/` 下的每张图沿用其原论文的许可（见文件头注释和 [SOURCES.md](SOURCES.md)），使用时请按各自许可的要求署名。本仓库对这些图只做了格式转换；第 6 层里从论文 PDF 页面上裁出的 11 张图，多做了一步“按图的范围裁出”，只取自许可允许演绎的论文。

`parts/` 下的零件图是从 `svg/` 里的图上裁出的局部，只裁剪、不重画、不改色，属于对原图的改动，所以只取自许可允许演绎的图（CC BY、CC BY-SA、CC0），并沿用来源图的许可；每张的来源和裁剪范围写在文件头注释和 [SOURCES.md](SOURCES.md) 里。
