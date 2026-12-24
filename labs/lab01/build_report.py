# -*- coding: utf-8 -*-
import os
from docx import Document
from docx.shared import Pt, Inches, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn

BASE = r"E:\大四上\信号和系统\作业\实验课作业\lab 1"
FIG = os.path.join(BASE, "figs")

doc = Document()

# ---- base font: Times New Roman + 宋体 ----
normal = doc.styles['Normal']
normal.font.name = 'Times New Roman'
normal.font.size = Pt(11)
normal.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

def set_cn(run, size=11, bold=False, mono=False, color=None):
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.name = 'Consolas' if mono else 'Times New Roman'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体' if not mono else 'Consolas')
    if color:
        run.font.color.rgb = RGBColor(*color)

def para(text="", size=11, bold=False, align=None, space_after=6, mono=False):
    p = doc.add_paragraph()
    if align is not None:
        p.alignment = align
    p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.space_before = Pt(0)
    if text:
        r = p.add_run(text)
        set_cn(r, size=size, bold=bold, mono=mono)
    return p

def heading(text, size=12):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(10)
    p.paragraph_format.space_after = Pt(4)
    r = p.add_run(text)
    set_cn(r, size=size, bold=True)
    return p

def code(lines):
    for ln in lines:
        p = doc.add_paragraph()
        p.paragraph_format.space_after = Pt(0)
        p.paragraph_format.space_before = Pt(0)
        p.paragraph_format.left_indent = Inches(0.2)
        r = p.add_run(ln if ln else " ")
        set_cn(r, size=9.5, mono=True)

def fig(fname, caption, width=6.0):
    path = os.path.join(FIG, fname)
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(4)
    p.paragraph_format.space_after = Pt(2)
    run = p.add_run()
    run.add_picture(path, width=Inches(width))
    cp = doc.add_paragraph()
    cp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    cp.paragraph_format.space_after = Pt(8)
    r = cp.add_run(caption)
    set_cn(r, size=10, bold=True)

# ===================== Title =====================
t = doc.add_paragraph()
t.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = t.add_run("Lab 1: MATLAB Programming — 2.10 Echo Cancellation via Inverse Filtering")
set_cn(r, size=15, bold=True)

info = doc.add_paragraph()
info.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = info.add_run("姓名1：焦正铖        学号1：12311306        姓名2：        学号2：")
set_cn(r, size=11)

# ===================== Introduction =====================
heading("实验目标概括：", 13)
para("本次实验作业以 MATLAB 为工具，围绕“语音信号中的回声消除”这一实际问题展开，以计算机练习 2.10（Echo Cancellation via Inverse Filtering）为载体，具体目标如下：")
para("（1）掌握用卷积描述离散时间 LTI 系统、求系统冲激响应的方法；")
para("（2）掌握一阶长延迟差分方程的 MATLAB 实现（filter），并据此设计回声系统的逆系统；")
para("（3）理解两个系统级联后总冲激响应的构成，以及有限截断对冲激响应近似的影响；")
para("（4）掌握自相关 R_yy[n] = y[n] * y[-n] 的计算方法，并在回声延迟 N、幅度 α 未知时，利用自相关的峰位置与峰幅值比反演这两个模型参数。")

# ===================== 2.10(a) =====================
heading("2.10(a)　题目")
para("回声系统模型为 y[n] = x[n] + α x[n-N]（式 2.21），其中 x[n] 是未失真的语音，α = 0.5，回声延迟 N = 1000 个采样点（采样率 8192 Hz）。求该系统的冲激响应 he[n]，在 0 ≤ n ≤ 1000 上存成向量并画出。")

heading("2.10(a)　题目解析")
para("系统算子为 y[n] = x[n] + α x[n-N]，是一个 FIR 系统。令输入为单位冲激 x[n] = δ[n]，输出即为冲激响应：")
para("        he[n] = δ[n] + α δ[n-N]。", mono=True)
para("因此在 0 ≤ n ≤ 1000 范围内，he 只有两个非零点：he[0] = 1（直达声），he[N] = he[1000] = α = 0.5（衰减后的回声），其余样点全为 0。MATLAB 里先开一个 1001 长的零向量，再把第 1 个和第 N+1 个位置填上 1 和 α 即可。注意 MATLAB 下标从 1 开始，数学上的 n=0、n=1000 对应向量下标 1 和 1001。")

heading("2.10(a)　程序和结果图")
para("程序片段：")
code([
    "N = 1000; alpha = 0.5;  load lineup.mat;",
    "he = zeros(N+1,1);",
    "he(1)   = 1;      % delta[n]",
    "he(N+1) = alpha;  % alpha*delta[n-N]",
    "stem(0:N, he); grid on;",
])
fig("p210a_he.png", "图 2.10(a)-1　回声系统冲激响应 he[n] = δ[n] + αδ[n-N]")

heading("2.10(a)　对结果的分析和解释")
para("① 图中只有两根茎：n=0 处高度为 1，n=1000 处高度为 0.5，中间全为 0，与理论 he[n] = δ[n] + 0.5δ[n-1000] 完全一致。")
para("② n=0 的 1 对应直达麦克风的语音；n=1000 的 0.5 对应绕墙反射回来、走了更远路程、被墙面吸收衰减后的回声，0.5 正是题目给定的 α。")
para("③ 1000 个采样点在 8192 Hz 采样率下约为 1000/8192 ≈ 0.122 秒，即直达声与回声之间的时间差。")

# ===================== 2.10(b) =====================
heading("2.10(b)　题目")
para("去回声系统由差分方程 z[n] + α z[n-N] = y[n]（式 2.22）描述，y[n] 是含回声的输入，z[n] 是去回声后的输出。把 y[n] = x[n] + α x[n-N] 代入式 (2.22)，推导联系 z[n] 与 x[n] 的总方程，并判断 z[n] = x[n] 是否为其解。")

heading("2.10(b)　题目解析")
para("把含回声信号代入式 (2.22)：")
para("        z[n] + α z[n-N] = x[n] + α x[n-N]。", mono=True)
para("直接检验 z[n] = x[n]：左边 = x[n] + α x[n-N]，右边 = x[n] + α x[n-N]，两边恒等。所以 z[n] = x[n] 是解，即去回声系统能把原语音原样恢复出来，式 (2.22) 确为式 (2.21) 的逆系统。")
para("把式 (2.22) 改写得更清楚：z[n] = y[n] − α z[n-N]。它要用“上一时刻的输出”来算“当前输出”，是递归（IIR）系统，冲激响应无限长——这一点在 (c) 中直接可见。物理上每出现一次新回声，就用过去的输出减去一个 α 倍的延迟副本去对消它。")

# ===================== 2.10(c) =====================
heading("2.10(c)　题目")
para("去回声系统式 (2.22) 的冲激响应无限长。设 N=1000、α=0.5，用 filter 函数、以输入 d = [1 zeros(1,4000)]（即单位冲激）激励，取 4001 个样点的近似冲激响应，存成 her。")

heading("2.10(c)　题目解析")
para("式 (2.22)：z[n] + α z[n-N] = y[n]。写成 filter(b,a,x) 的标准形式，应有 b = [1]，a = [1, 0,…,0, α]（α 放在第 N+1 位）。理论上逆系统冲激响应为")
para("        her[n] = Σ_{k≥0} (−α)^k δ[n − kN]，", mono=True)
para("即在 n = 0, N, 2N, 3N, 4N, … 处取值 1, −α, α², −α³, α⁴, …。代入 α=0.5 就是 1, −0.5, 0.25, −0.125, 0.0625，按等比级数衰减、符号交替。")

heading("2.10(c)　程序和结果图")
code([
    "d = [1 zeros(1,4000)];",
    "a_coef = [1 zeros(1,N-1) alpha];",
    "her = filter(1, a_coef, d);   % 4001 samples",
    "stem(0:4000, her); grid on;",
])
para("命令行输出非零点：n=0:1.0000，n=1000:−0.5000，n=2000:0.2500，n=3000:−0.1250，n=4000:0.0625。")
fig("p210c_her.png", "图 2.10(c)-1　去回声系统的 4001 点冲激响应 her[n]")

heading("2.10(c)　对结果的分析和解释")
para("① 图中可见五根茎，分别落在 n = 0, 1000, 2000, 3000, 4000，高度依次为 1, −0.5, 0.25, −0.125, 0.0625，与解析公式 (−α)^k 完全吻合。")
para("② 符号交替：第一个非零点是 −α = −0.5，因为 z[n] = y[n] − αz[n-N] 中是减号，反馈带负号。")
para("③ 幅度按 0.5 的幂次快速衰减，故冲激响应虽理论上无限长，但前几项之后能量已很小，截到 4001 点（5 根茎）已是不错的近似。")

# ===================== 2.10(d) =====================
heading("2.10(d)　题目")
para("用 z = filter(1, a, y)（a 为由式 2.22 导出的系数向量）对含回声语音 y[n] 去回声，用 plot 画出输出 z[n]，并用 sound 播放（应听不到回声）。")

heading("2.10(d)　题目解析")
para("把 (c) 中得到的系数向量 a_coef = [1 zeros(1,999) 0.5] 直接套在真实信号 y 上：z = filter(1, a_coef, y)。由 (b) 已证明该滤波器是回声系统的逆，输出 z 就应近似等于干净语音 x。")

heading("2.10(d)　程序和结果图")
code([
    "z = filter(1, a_coef, y);",
    "plot(0:length(y)-1, y);",
    "plot(0:length(z)-1, z);",
])
fig("p210d_y.png", "图 2.10(d)-1　含回声的语音 y[n]")
fig("p210d_z.png", "图 2.10(d)-2　去回声后的输出 z[n]")
fig("p210d_zoom.png", "图 2.10(d)-3　局部放大对比（2000 < n < 4000）")

heading("2.10(d)　对结果的分析和解释")
para("① 图 2.10(d)-1 是含回声语音，图 2.10(d)-2 是处理后的输出，二者长度均为 7000 点，整体包络一致。")
para("② 局部放大图显示去回声后不再有“延迟副本”叠加上去造成的拖尾，主音节更干净。按题目应用 sound(z,8192) 播放应听不到回声（本环境为无显示批处理，无法实际发声，以上为依据波形与 (b)(e) 理论的预期效果）。")
para("③ 该逆滤波器因果、可实时实现：z[n] = y[n] − 0.5·z[n−1000]，每来一个新样点，只需减去 1000 个采样之前那个输出的一半。")

# ===================== 2.10(e) =====================
heading("2.10(e)　题目")
para("把回声系统 (2.21) 与去回声系统 (2.22) 级联，用卷积 hoa = conv(he, her) 求总冲激响应并画出。它应近似为单位冲激，但实际并非严格如此，解释原因。")

heading("2.10(e)　题目解析")
para("级联系统的总冲激响应是两个子系统冲激响应的卷积 hoa = he * her。理论上由于 (2.22) 是 (2.21) 的逆，级联应是恒等系统，总冲激响应应等于 δ[n]。")

heading("2.10(e)　程序和结果图")
code([
    "hoa = conv(he, her);",
    "stem(0:length(hoa)-1, hoa); grid on;",
])
para("命令行输出：hoa(1) = 1.0000；n = 1000, 2000, 3000, 4000 处均为 0.0000；最末端 n = 5000 处残留 0.0312。")
fig("p210e_hoa.png", "图 2.10(e)-1　级联总冲激响应 hoa[n] = he[n] * her[n]")

heading("2.10(e)　对结果的分析和解释")
para("① 图中 hoa[0] = 1，而在 n = 1000, 2000, 3000, 4000 这些本该出现交叉项的位置全部抵消为 0，说明前四段对消都成功了。")
para("② 但在最末端 n = 5000 处留下一个约 0.0312 的小茎，并不是严格的单位冲激。")
para("③ 原因：逆系统真正的冲激响应是无限长的（…, (−α)^5δ[n−5N], …），而 (c) 中 her 被截断到 4001 点，只取到 n = 4000 的那一项 0.0625。卷积到末尾时，he 中 n=1000 的 0.5 与 her 末端的 0.0625 相乘得到 0.5×0.0625 = 0.03125，本来应由 her[5000] = −0.03125 来对消，但这一项被截断丢掉了，于是在尾巴上残留下来。这就是“已经求出 her 是逆系统，hoa 却不是单位冲激”的原因——不是逆错了，而是逆系统冲激响应被截断、近似不够长。")

# ===================== 2.10(f) =====================
heading("2.10(f)　题目（按要求改用 lineup_n.mat 的 y_n）")
para("若只拿到含回声的 y[n] 而不知道 N 与 α，能否由 y 本身估计这两个参数？提示：把 y[n] 看成 x[n] * (δ[n] + αδ[n−N])，考察自相关 R_yy[n] = y[n] * y[−n]。本次不再使用题目中的 y2、y3，而是对 lineup_n.mat 中的 y_n 估计其对应的模型参数 N 与 α。")

heading("2.10(f)　题目解析")
para("把自相关展开。设 R_xx[n] = x[n] * x[−n] 为干净语音的自相关，则")
para("   R_yy[n] = y[n]*y[−n]", mono=True)
para("          = R_xx[n] * (δ[n]+αδ[n−N]) * (δ[n]+αδ[n+N])", mono=True)
para("          = R_xx[n] * [ (1+α²)δ[n] + αδ[n−N] + αδ[n+N] ]。", mono=True)
para("即含回声信号的自相关，等于干净语音自相关分别在滞后 0、±N 处叠加三份：lag=0 处主峰 R_yy[0] ≈ (1+α²)R_xx[0]；lag=±N 处回声峰 R_yy[±N] ≈ α R_xx[0]。语音的 R_xx 在滞后增大时迅速衰减，所以 R_yy 上除原点主峰外，还会在 ±N 处出现一对对称次峰。于是：(1) 次峰对应的滞后就是回声延迟 N；(2) 记 r = R_yy[N]/R_yy[0] ≈ α/(1+α²)，反解较小根 α = (1 − √(1−4r²))/(2r)。为验证方法，先用已知参数的 y（N=1000, α=0.5）跑一遍，再用于未知的 y_n。")

heading("2.10(f)　程序和结果图")
code([
    "Ryy = conv(y, flipud(y));                 % 自相关 y[n]*y[-n]",
    "lag = -(length(y)-1):(length(y)-1);",
    "% 跳过 lag≈0 附近的基音区，在正滞后找次峰最大值",
    "[~,idx] = max(Ryy(lag>=200 & lag<=3000));",
    "N_est = lag(...) ;  r = Ryy(c+N_est)/Ryy(c);",
    "alpha_est = (1-sqrt(1-4*r^2))/(2*r);",
])
para("已知 y 的验证：R_yy[0] ≈ 9967，次峰落在 lag = 1000，R_yy[1000] ≈ 3957，r ≈ 0.397，反解 α ≈ 0.494，与真值 0.5 高度吻合，方法可靠。")
para("对 y_n：R_yy[0] ≈ 11530，次峰落在 lag = 1250，R_yy[1250] ≈ 5271，r ≈ 0.457，反解 α ≈ 0.651。")
fig("p210f_Ryy_known.png", "图 2.10(f)-1　已知 y 的自相关（次峰在 ±1000，验证方法）")
fig("p210f_Ryy_new.png", "图 2.10(f)-2　y_n 的自相关（次峰在 ±1250）")
fig("p210f_Ryy_new_zoom.png", "图 2.10(f)-3　y_n 自相关在 lag = 1250 附近的放大")

heading("2.10(f)　对结果的分析和解释")
para("① 图 2.10(f)-1 中，已知 y 的自相关在 lag=0 处是最高主峰，在 lag=±1000 处出现一对对称次峰，正好对应 N=1000，验证了“次峰位置即回声延迟”；由峰高比反解出 α ≈ 0.494 ≈ 0.5，也与题目给定值一致。")
para("② 图 2.10(f)-2、-3 是 y_n 的自相关：主峰在 lag=0，一对次峰清晰地出现在 lag=±1250，放大图显示峰尖正好落在 1250。")
para("③ 由 r = 0.4572 代入 α = (1−√(1−4r²))/(2r) 得 α ≈ 0.65。因此估计 y_n 对应的模型参数为 N = 1250 个采样点、α ≈ 0.65。")
para("④ 物理意义：回声延迟 1250/8192 ≈ 0.153 秒，回声幅度约为直达声的 0.65 倍（比 lineup 的 0.5 更强）。自相关法之所以有效，是因为回声相当于给原信号多复制了一个固定延迟副本，这个固定间隔会在自相关里“相干叠加”出一对峰，而语音本身的随机起伏只形成较矮的背景纹波。")

# ===================== Experience =====================
heading("经验总结：", 13)
para("1、MATLAB 下标从 1 开始：数学上的 n=0 对应向量第 1 个元素，延迟 N 个采样点要写到第 N+1 个位置（he(N+1)）；一开始写成 he(N) 导致次峰偏了一拍。（焦正铖）")
para("2、filter(b,a,x) 中反馈系数 a 的位置很关键：z[n]+αz[n−N]=y[n] 要写成 a = [1 zeros(1,N−1) alpha]，α 必须落在第 N+1 位；位置差一位，逆系统就完全失效。（焦正铖）")
para("3、自相关用 conv(y, flipud(y))（列向量用 flipud 而非 fliplr）；滞后轴中心在第 L 个元素，找次峰时要跳过 lag≈0 附近由语音基音造成的起伏区，否则会把基音周期误当成回声延迟。（焦正铖）")
para("4、在无显示的批处理（matlab -batch）环境里默认是深色主题，导出的图为黑底、坐标轴文字偏灰；报告用图需要把图窗和坐标轴文字颜色显式设为黑白。另外 sound 无法在此环境播放，去回声效果只能靠波形图与级联分析判断。（焦正铖）")
para("报告贡献：焦正铖 100%。")

heading("自我评分", 13)
para("焦正铖：100")

out = os.path.join(BASE, "Lab1_2.10_EchoCancellation_焦正铖.docx")
doc.save(out)
print("SAVED:", out)
