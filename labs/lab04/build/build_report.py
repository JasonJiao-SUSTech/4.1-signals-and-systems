# -*- coding: utf-8 -*-
"""Build Lab 4 report (4.2 & 4.6) as .docx from the actual .m files / captured
console output / MATLAB figures, then convert to PDF."""
import os
import re
from docx import Document
from docx.shared import Pt, Inches, Mm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.section import WD_SECTION
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

BASE = r"E:\大四上\信号和系统\实验课\作业\Lab 4"
FIG = os.path.join(BASE, "build", "figs")
OUT = os.path.join(BASE, "build", "out")

doc = Document()

# ---------- page setup: A4, 15/17/18 mm ----------
sec = doc.sections[0]
sec.page_width = Mm(210)
sec.page_height = Mm(297)
sec.top_margin = Mm(15)
sec.bottom_margin = Mm(17)
sec.left_margin = Mm(18)
sec.right_margin = Mm(18)

normal = doc.styles['Normal']
normal.font.name = 'Times New Roman'
normal.font.size = Pt(11)
normal.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
normal.paragraph_format.line_spacing = 1.15


def set_cn(run, size=11, bold=False, mono=False):
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.name = 'Consolas' if mono else 'Times New Roman'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体' if not mono else 'Consolas')


def para(text="", size=11, bold=False, align=None, space_after=4,
         mono=False, indent=0.0, first_line=None, keep_next=False):
    p = doc.add_paragraph()
    if align is not None:
        p.alignment = align
    pf = p.paragraph_format
    pf.space_after = Pt(space_after)
    pf.space_before = Pt(0)
    pf.keep_with_next = keep_next
    if indent:
        pf.left_indent = Inches(indent)
    if first_line is not None:
        pf.first_line_indent = Inches(first_line)
    if text:
        r = p.add_run(text)
        set_cn(r, size=size, bold=bold, mono=mono)
    return p


def heading(text, size=12, before=10, after=4):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(before)
    p.paragraph_format.space_after = Pt(after)
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    set_cn(r, size=size, bold=True)
    return p


def code(lines, size=9.5, keep_head=4, keep_all=False):
    n = len(lines)
    for idx, ln in enumerate(lines):
        p = doc.add_paragraph()
        pf = p.paragraph_format
        pf.space_after = Pt(0)
        pf.space_before = Pt(0)
        pf.line_spacing = 1.0
        pf.left_indent = Inches(0.18)
        if n > 1:
            if keep_all:
                pf.keep_with_next = idx < n - 1
            else:
                pf.keep_with_next = idx < min(keep_head, n - 1)
        r = p.add_run(ln if ln else " ")
        set_cn(r, size=size, mono=True)


def code_file(name):
    path = os.path.join(BASE, name)
    with open(path, encoding='utf-8') as f:
        lines = f.read().rstrip('\n').split('\n')
    code(lines)


def console(name):
    path = os.path.join(OUT, name + '.txt')
    with open(path, encoding='utf-8') as f:
        txt = f.read().replace('\r', '')
    lines = txt.split('\n')
    # drop leading/trailing blank lines, collapse runs of blank lines to one
    while lines and not lines[0].strip():
        lines.pop(0)
    while lines and not lines[-1].strip():
        lines.pop()
    out = []
    for ln in lines:
        if not ln.strip() and out and not out[-1].strip():
            continue
        out.append(ln.rstrip())
    code(out, keep_all=True)


def fig(name, caption, width=6.25):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(6)
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.keep_with_next = True
    p.add_run().add_picture(os.path.join(FIG, name), width=Inches(width))
    cp = doc.add_paragraph()
    cp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    cp.paragraph_format.space_after = Pt(8)
    r = cp.add_run(caption)
    set_cn(r, size=10, bold=True)


# ---------- header / footer ----------
hp = sec.header.paragraphs[0]
hp.alignment = WD_ALIGN_PARAGRAPH.LEFT
r = hp.add_run("Signals and Systems")
set_cn(r, size=9)


def add_page_number(par):
    run = par.add_run()
    f1 = OxmlElement('w:fldChar'); f1.set(qn('w:fldCharType'), 'begin')
    it = OxmlElement('w:instrText'); it.set(qn('xml:space'), 'preserve'); it.text = ' PAGE '
    f2 = OxmlElement('w:fldChar'); f2.set(qn('w:fldCharType'), 'end')
    run._r.append(f1); run._r.append(it); run._r.append(f2)


fp = sec.footer.paragraphs[0]
fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = fp.add_run("Signals and Systems 实验报告 · Lab 4 — ")
set_cn(r, size=9)
add_page_number(fp)

# ===================== Title =====================
t = doc.add_paragraph()
t.alignment = WD_ALIGN_PARAGRAPH.CENTER
t.paragraph_format.space_after = Pt(2)
r = t.add_run("Lab 4：连续时间傅里叶变换（The Continuous-Time Fourier Transform）")
set_cn(r, size=15, bold=True)

t2 = doc.add_paragraph()
t2.alignment = WD_ALIGN_PARAGRAPH.CENTER
t2.paragraph_format.space_after = Pt(10)
r = t2.add_run("——4.2 数值近似 CTFT，4.6 幅度调制与连续时间傅里叶变换")
set_cn(r, size=11)

info = doc.add_paragraph()
info.alignment = WD_ALIGN_PARAGRAPH.CENTER
info.paragraph_format.space_after = Pt(12)
r = info.add_run("姓名1：焦正铖        学号1：12311306        姓名2：              学号2：")
set_cn(r, size=11)

# ===================== Introduction =====================
heading("实验目标概括：", 13)
para("本实验以计算机练习 4.2、4.6 为载体，前半部分把连续时间傅里叶变换（CTFT）的积分用 fft 数值算出，"
     "后半部分用 CTFT 的相乘性质做莫尔斯码的幅度调制与解调。具体目标如下：")
para("（1）能由“时域离散化 ⇒ 频谱以 2π/τ 为周期重复、时域截断 ⇒ 频谱被 1/T 平滑”这对关系，把 CTFT 积分改成 τ 乘求和，"
     "用 fft/fftshift 算出 X(jω) 的采样并把频率轴 w 对上；")
para("（2）能独立求出常见信号的 CTFT 解析式（如 e^{−2|t|} ⇔ 4/(4+ω²)），并用时移性质从被平移的数值频谱 Y 还原出 X = Y·e^{j5ω}，"
     "解释幅度谱不变、相位差 −5ω 的由来；")
para("（3）能由微分方程的分子/分母多项式写出连续时间系统的频率响应 H(jω)、判断低通滤波器的通带与阻带，"
     "并用相乘性质把 x(t) 的三路调幅信号分别解调出 m₁、m₂、m₃，按 Morse 码读出 007 的遗言。")

# ===================== 4.2(a) =====================
heading("4.2(a) 题目")
para("求 x(t) = e^{−2|t|} 的 CTFT 解析式。提示：把 x(t) 看成 g(t) + g(−t)，其中 g(t) = e^{−2t}u(t)。")

heading("4.2(a) 题目解析")
para("由基本变换对 e^{−at}u(t) ⇔ 1/(jω + a)（Re{a} > 0），取 a = 2 得")
para("G(jω) = 1/(jω + 2)。", mono=True)
para("x(t) 在 t < 0 一侧是 g(−t)，时间反转对应 G(−jω)：")
para("g(−t) ⇔ G(−jω) = 1/(−jω + 2)。", mono=True)
para("两段相接得到")
para("X(jω) = 1/(jω + 2) + 1/(−jω + 2) = (2 − jω + 2 + jω)/(4 + ω²) = 4/(4 + ω²)。", mono=True)
para("所以 X(jω) 是实、偶、恒正的函数，没有虚部也没有相位。")

heading("4.2(a) 程序和结果图")
para("本题是推导题，不需要写程序，也没有图形结果。")

heading("4.2(a) 对结果的分析和解释")
para("① X(jω) = 4/(4 + ω²) 为实数且只与 |ω| 有关，这与 x(t) 是实、偶信号一致：偶实信号的频谱必为实偶函数，"
     "所以后面 (f) 里算出的 ∠X 在低频段恒为 0 是必然结果，不是巧合。")
para("② ω = 0 时 X(0) = 4/4 = 1，恰好等于 x(t) 曲线下的面积 ∫e^{−2|t|}dt = 2×(1/2) = 1，这正是 CTFT 的直流分量含义。")
para("③ ω → ∞ 时 X ∼ 4/ω²，按 1/ω² 衰减。x(t) 本身连续但在 t = 0 处有一个“折点”（一阶导数从 +2 跳到 −2），"
     "折点使频谱只能按 1/ω² 而不能按 1/ω³ 衰减，这解释了高频端衰减速度的来源。")
para("④ 令 4/(4 + ω²) = 1/√2 得 ω ≈ 1.53 rad/s，即这个信号的 −3 dB 带宽只有约 0.24 Hz，属于很“窄带”的慢变信号——"
     "这也说明 (b) 用 τ = 0.01 s（fs = 100 Hz）采样是远远够用的。")

# ===================== 4.2(b) =====================
heading("4.2(b) 题目")
para("令 y(t) = x(t − 5)，取 τ = 0.01、T = 10，在 t = [0:τ:T−τ] 上采样，N = T/τ，构造长度为 N 的向量 y。")
para("（原题即：Create a vector containing samples of y(t) = x(t − 5) for τ = 0.01 and T = 10 over the range t = [0:tau:T−tau]。）")

heading("4.2(b) 题目解析")
para("① 时域离散化：以间隔 τ 采样，采样后信号的频谱是原频谱以 2π/τ = 628.3 rad/s（100 Hz）为周期的重复叠加；"
     "只要原频谱在 |ω| ≥ π/τ 处已经很小，重复的副本就不会明显重叠，这就是用求和近似积分的依据。")
para("② 时域截断：只保留 0 ≤ t ≤ 10，相当于乘一个宽 T 的矩形窗，频域上被 sinc 函数卷积（平滑、泄漏）。"
     "x(t) = e^{−2|t|} 在 |t| > 5 之后已经小于 e^{−10} = 4.54×10⁻⁵，所以截到 [0, 10] 引入的误差可以忽略。")
para("③ 平移：y(t) = x(t − 5) = e^{−2|t−5|}，峰值 1 出现在 t = 5，两端 t = 0、t = 10 处为 4.54×10⁻⁵。")
para("④ 点数：0:0.01:9.99 的上限写成 T−τ 而不是 T，正好得到 1000 个点，与 N = T/τ = 1000 一致；"
     "若写成 0:tau:T 会多出一个点（1001 个），后面 fft 与频率轴就对不上了。")

heading("4.2(b) 程序和结果图")
para("程序文件 p42b.m：")
code_file("p42b.m")
para("命令行窗口输出：")
console("p42b")
fig("p42b_1.png", "图 4.2(b)-1 y(t) = x(t−5) 在 0 ≤ t ≤ 10 上的 1000 点采样")

heading("4.2(b) 对结果的分析和解释")
para("① 图 4.2(b)-1 是一条单峰曲线：t = 5 处高度为 1，向两侧按 e^{−2|t−5|} 衰减，t = 0 与 t ≈ 10 处降到 4.5×10⁻⁵ 量级，"
     "与解析式 y(t) = e^{−2|t−5|} 完全一致。")
para("② 命令行输出 length(t) = 1000 说明点数正好是 N = T/τ = 1000，没有多出边界点；max(y) = 1 与峰值的理论值一致。")
para("③ 曲线关于 t = 5 严格对称，说明“时移”只改变波形的位置、不改变形状。这一点是后面 (e)(g) 的出发点："
     "平移在频域里只贡献一个线性相位 e^{−j5ω}，幅度谱一个点都不会变。")
para("④ 横轴从 0 到 10 s、共 1000 点，意味着相邻点的间隔就是 τ = 0.01 s，这正是 (c) 里乘 τ 的依据。")

# ===================== 4.2(c) =====================
heading("4.2(c) 题目")
para("用 Y = fftshift(tau*fft(y)) 计算 Y(jω_k) 的采样，即离散频率点上的频谱值。")

heading("4.2(c) 题目解析")
para("MATLAB 的 fft 算的是 X[k] = Σ_{n=0}^{N−1} y[n]e^{−j2πkn/N}，而 CTFT 的近似是")
para("Y(jω_k) ≈ τ·Σ_{n=0}^{N−1} y(nτ)e^{−jω_k nτ}，ω_k = 2πk/(Nτ)。", mono=True)
para("把 ω_k 代进去可见指数 e^{−jω_k nτ} = e^{−j2πkn/N} 与 fft 的核完全相同，两者只差一个因子 τ，所以 τ*fft(y) 就是 Y(jω) 在 ω_k 上的采样。")
para("fft 的输出顺序是 k = 0, 1, …, N−1，对应 ω = 0 到接近 2π/τ；用 fftshift 把后一半搬到前面，零频就落到第 N/2 + 1 = 501 个位置，"
     "顺序变成 −π/τ … 0 … +π/τ，与 (d) 的频率轴一致。")

heading("4.2(c) 程序和结果图")
para("程序文件 p42c.m：")
code_file("p42c.m")
para("命令行窗口输出：")
console("p42c")
para("本题只输出数值，没有图形结果。")

heading("4.2(c) 对结果的分析和解释")
para("① 输出 abs(Y(501)) = 1.0000、max(abs(Y)) = 1.0000：零频在第 501 个位置，幅值 1 与 4.2(a) 的 X(0) = 1 相同——"
     "时移不改变幅度谱，所以 Y 的峰值和 X 的峰值一样。")
para("② size(Y) = 1×1000 与 N = T/τ 一致，说明 fft 和 fftshift 都没有改变点数，频率轴只需要按同样顺序排 1000 个值。")
para("③ 此时得到的还只是“平移 5 s 之后”的频谱 Y(jω) = X(jω)e^{−j5ω}：幅度对得上，相位里却多了一条斜率为 −5 的直线，"
     "这一步在 (e) 里补掉。")
para("④ τ 的因子不能漏：若写成 fft(y)，幅度会大 100 倍（1/τ），(e) 里再和 4/(4+ω²) 对照时就对不上了。")

# ===================== 4.2(d) =====================
heading("4.2(d) 题目")
para("按 w = −(pi/tau) + (0:N−1)*(2*pi/(N*tau)) 构造与 (c) 中 Y 的存储顺序一一对应的频率采样向量 w。")

heading("4.2(d) 题目解析")
para("原题 (4.10) 式给出的 ω_k 是分段的：k ≤ N/2 时 ω_k = 2πk/(Nτ)，k > N/2 时 ω_k = 2πk/(Nτ) − 2π/τ。"
     "把这两段合成一条式子就是")
para("ω_k = −π/τ + 2πk/(Nτ)，k = 0, 1, …, N−1，", mono=True)
para("因为当 k ≤ N/2 时它等价于 2πk/(Nτ)（k = N/2 时正好为 0），当 k > N/2 时自动落到负频率上。")
para("验证三个端点：k = 0 给出 −π/τ = −314.16；k = 500 给出 0；k = 999 给出 π/τ − 2π/(Nτ) = 313.53。"
     "步长 Δω = 2π/(Nτ) = 2π/T = 0.6283 rad/s，即 0.1 Hz。")

heading("4.2(d) 程序和结果图")
para("程序文件 p42d.m：")
code_file("p42d.m")
para("命令行窗口输出：")
console("p42d")
para("本题只输出数值，没有图形结果。")

heading("4.2(d) 对结果的分析和解释")
para("① 输出 [w(1) w(501) w(end)] = [−314.1593, 0, 313.5309]：频率轴以 0 为中心，左右各 500 点，"
     "右端比左端少一个步长（313.53 = 314.16 − 0.6283），这是 fft 只取 N 个点、区间半开造成的。")
para("② 步长 Δω = 0.6283 rad/s ⇔ Δf = 1/T = 0.1 Hz：频率分辨率由总时长 T 决定，T 越长分辨率越高，与采样间隔 τ 无关。")
para("③ 最高频率 π/τ = 314.16 rad/s ⇔ 50 Hz = fs/2：覆盖范围由采样间隔决定，τ 越小覆盖越宽，与 T 无关。")
para("④ 这两个公式（Δf = 1/T，f_max = 1/(2τ)）正是 fft 近似 CTFT 的两条经验规则，也解释了 (f) 中为什么高频端精度会变差："
     "采样带来的副本以 2π/τ 为周期，越接近奈奎斯特（Nyquist）频率，副本重叠得越厉害。")

# ===================== 4.2(e) =====================
heading("4.2(e) 题目")
para("用频率向量 w 和时间移位性质，由 Y 直接算出 X(jω) 的采样，存成向量 X。")

heading("4.2(e) 题目解析")
para("时移性质：若 y(t) = x(t − 5)，则 Y(jω) = X(jω)e^{−j5ω}。两边乘 e^{j5ω} 得")
para("X(jω) = Y(jω)·e^{j5ω}。", mono=True)
para("在 MATLAB 里 w 是向量、X 和 Y 也是向量，乘法必须用逐元素乘 X = Y.*exp(1j*w*5)；写成 Y*exp(...) 会变成矩阵乘，直接报维度错误。")

heading("4.2(e) 程序和结果图")
para("程序文件 p42e.m：")
code_file("p42e.m")
para("命令行窗口输出：")
console("p42e")
para("本题只输出数值，没有图形结果。")

heading("4.2(e) 对结果的分析和解释")
para("① abs(X(501)) = 1.0000、max(abs(X)) = 1.0000：补偿之后零频仍是 1，峰值仍是 1，与 4/(4 + ω²) 在 ω = 0 处取值 1 一致。")
para("② max(abs(imag(X))) = 1.4548e−13：X 的虚部只有 10⁻¹³ 量级，是浮点舍入误差（τ、复指数、求和三处误差累积），"
     "在物理上就是 0。这既说明 X 是实函数，也反过来说明 (c) 里的 τ 因子取得对——若少乘 τ，实部会是 100 而不是 1。")
para("③ 若不做这一步而直接把 Y 当成 X，幅度谱的每一张图都会和解析式长得一模一样，只有相位差一条 −5ω 的直线，"
     "这正是 (g) 要展示的对照。")

# ===================== 4.2(f) =====================
heading("4.2(f) 题目")
para("用 abs、angle 在 w 上画出 X 的幅度与相位，并把 (a) 中解析式 X(jω) = 4/(4 + ω²) 的幅度、相位画在同一批频率上作对照；"
     "再用 semilogy 观察高频段的偏差，并解释为什么高频端近似变差。")

heading("4.2(f) 题目解析")
para("① 对照对象：解析幅度 Xa = 4/(4 + w.^2)，解析相位恒为 0（因为 X 是实、正函数）。")
para("② 数值频谱的真实含义：对采样后的 y 做 DFT，得到的不是单独的 X(jω)，而是各周期副本之和")
para("Σ_k X(j(ω − 2πk/τ))。", mono=True)
para("在 |ω| 远小于 π/τ 时，k ≠ 0 的副本都在很远处且幅值极小，所以和解析式几乎重合；当 ω 接近 ±π/τ = ±314 时，"
     "来自 ω − 2π/τ ≈ ∓314 的副本也有 4/(4 + 314²) ≈ 4.05×10⁻⁵ 的贡献，与真实值同量级，叠加后数值曲线会比解析曲线高出一倍左右。")
para("③ 相位：|X| 在大部分频段接近 1，angle 主要由 10⁻¹³ 的虚部决定，本来应该是 0；但在 |X| 掉到 10⁻⁵ 的地方，"
     "同样的绝对误差被放大成可观的相对误差，angle 会在 ±π 之间乱跳。所以相位图只能看低频段，高频段没有物理意义。")

heading("4.2(f) 程序和结果图")
para("程序文件 p42f.m：")
code_file("p42f.m")
para("命令行窗口输出：")
console("p42f")
fig("p42f_1.png", "图 4.2(f)-1 |X(jω)|：fft 近似（蓝实线）与解析式 4/(4+ω²)（红虚线）")
fig("p42f_2.png", "图 4.2(f)-2 X(jω) 的相位 ∠X")
fig("p42f_3.png", "图 4.2(f)-3 |X(jω)| 的 semilogy 对照：高频段偏差一眼可见")

heading("4.2(f) 对结果的分析和解释")
para("① 图 4.2(f)-1 中两条曲线在 |ω| < 150 肉眼看不出差别，峰值都落在 ω = 0 处、高度都是 1；"
     "输出里的最大偏差 max(|X| − Xa) = 7.4656×10⁻⁵ 出现在频率轴的两端，而不是中间。")
para("② 图 4.2(f)-3 的对数坐标把差别放大：解析曲线一路按 ω⁻² 往下掉，数值曲线在 |ω| > 150 之后明显抬高，"
     "到 ω = ±π/τ 处数值是 9.9992×10⁻⁵、解析只有 4.0527×10⁻⁵，相差 2.5 倍，差值 7.4656×10⁻⁵——与上面“副本叠加”的估算完全一致。")
para("③ 图 4.2(f)-2 的相位在 |ω| < 200 内贴着 0，与解析相位 0 相符；在两端幅度掉到 10⁻⁵ 以下时开始乱跳。"
     "这不是信号真的有相位，而是 Im/Re 的相对误差被放大，属于数值噪声。")
para("④ 结论：τ = 0.01 s（fs = 100 Hz）对 e^{−2|t|} 这种带宽很窄的信号已经足够，低频段误差在 10⁻⁵ 量级；"
     "高频端受混叠限制，误差是系统性的、靠加大 N 也消不掉，只能减小 τ（提高采样率）。反过来，若要提高频率分辨率 Δf，"
     "则要靠增大 T。这两条要求（τ 小、T 大）在多付出采样点的意义上互相制约，这就是 fft 近似 CTFT 的固有折衷。")

# ===================== 4.2(g) =====================
heading("4.2(g) 题目")
para("用 abs、angle 画出 Y 的幅度与相位，与 X 对照，并回答：这个差别能不能事先预料？")

heading("4.2(g) 题目解析")
para("由 (e) 的 Y(jω) = X(jω)e^{−j5ω} 直接可得")
para("|Y| = |X|，∠Y = ∠X − 5ω（模 2π）。", mono=True)
para("也就是：幅度完全相同，相位差一条斜率 −5 的直线。5 s 的延迟对应的相位在 ω 走 2π/5 = 1.257 rad 时就折回一次，"
     "在整个 ±314 rad/s 的频带上要折回大约 500 次，所以直接画 angle(Y) 只能看到密集的锯齿；有意义的画法是先 unwrap 再画。")

heading("4.2(g) 程序和结果图")
para("程序文件 p42g.m：")
code_file("p42g.m")
para("命令行窗口输出：")
console("p42g")
fig("p42g_1.png", "图 4.2(g)-1 |Y(jω)| 与 |X(jω)|：两条曲线完全重合")
fig("p42g_2.png", "图 4.2(g)-2 unwrap 后的 ∠Y、∠X 以及直线 −5ω")

heading("4.2(g) 对结果的分析和解释")
para("① 图 4.2(g)-1 里 |Y| 与 |X| 完全重合，输出 max(|Y| − |X|) = 0：不是“差不多”，而是逐点相同的浮点数。"
     "时移只改变相位、不改变幅度谱，这是 LTI 系统（纯延迟）最基本的性质。")
para("② 图 4.2(g)-2 中 unwrap 之后的 ∠Y 与直线 −5ω 严格重合，而 ∠X 基本贴着 0，两者相差的正是 −5ω："
     "斜率的大小就是延迟的秒数，斜率的符号说明 y 比 x 晚 5 s。")
para("③ 这个差别完全可以事先预料（题目也这样问）：只要知道 y(t) 是 x(t) 的平移，"
     "就知道 |Y| = |X|、∠Y − ∠X = −5ω，根本不需要算。真正需要算的是“数值上对不对”，而 (e) 里用 e^{j5ω} 补偿后 X 与解析式吻合，"
     "正好验证了这点。")
para("④ 反过来看，这也解释了为什么 (c) 里 Y 的峰值 1 和 X 的峰值 1 相同——幅度谱一样；"
     "若两路信号只差一个延迟，用幅度谱是分辨不出来的，必须看相位（或直接看时域波形）。")

# ===================== 4.6(a) =====================
heading("4.6(a) 题目")
para("用信号 dot 与 dash 构造与字母 Z 对应的 Morse 信号 z(t)，并对 t 作图。以字母 C 为例：c = [dash dot dash dot]。")

heading("4.6(a) 题目解析")
para("字母 Z 的 Morse 码是 “−−··”（dash dash dot dot），所以按顺序把两段 dash、两段 dot 首尾相接即可。"
     "数据文件中 dot、dash 各 2000 个样点，采样率 4000 Hz，故每个元素 0.5 s；四段拼起来长 8000 点，正好覆盖 t 的 0~2 s。")

heading("4.6(a) 程序和结果图")
para("程序文件 p46a.m：")
code_file("p46a.m")
para("命令行窗口输出：")
console("p46a")
fig("p46a_1.png", "图 4.6(a)-1 字母 Z 的 Morse 信号 z(t) = [dash dash dot dot]")

heading("4.6(a) 对结果的分析和解释")
para("① 图 4.6(a)-1 上 t 的四个 0.5 s 区间各含一个脉冲，依次对应 dash、dash、dot、dot，与 “−−··” 一一对应。")
para("② 数据文件里 dash 与 dot 的波形恰为一对相反数（dash = −dot），所以图上表现为前两段向下、后两段向上；"
     "这只是数据文件对两种波形的定义，至于哪一个对应 Morse 码里的“·”、哪一个对应“−”，要等解调后拼出字母表才能定（见 (g)）。")
para("③ 输出 length(z) = 8000 与 4×2000 相符，max(abs(z)) = 27.4946 与单个元素的峰值相同，"
     "说明四段之间没有重叠、也没有相加，拼接是干净的。")
para("④ 这一点很关键：正因为元素之间互不重叠，x(t) 里三路消息才能被分开——每一路在时间上都是一串这样的脉冲包，"
     "频率上则分别落在各自的载波附近。")

# ===================== 4.6(b) =====================
heading("4.6(b) 题目")
para("用 freqs(bf, af) 画出这个低通滤波器的频率响应。")

heading("4.6(b) 题目解析")
para("由微分方程与频率响应的关系，H(jω) = (bf(1)(jω)⁵ + … + bf(6))/(af(1)(jω)⁵ + … + af(6))。"
     "程序里直接调用 freqs(bf, af, w) 求这个多项式之比在 w 处的值，这是对 H(jω) 的精确计算。")
para("频率轴取 1 Hz 到 1 kHz 的对数网格（w = 2πf，单位 rad/s），画 20log10|H|；再用 freqs 在 [2πf₁, 2πf₂] "
     "上取一次值得到两个载波处的增益，并扫描出 −3 dB 截止频率。")

heading("4.6(b) 程序和结果图")
para("程序文件 p46b.m：")
code_file("p46b.m")
para("命令行窗口输出：")
console("p46b")
fig("p46b_1.png", "图 4.6(b)-1 低通滤波器的幅频特性（dB，横轴为对数频率）")

heading("4.6(b) 对结果的分析和解释")
para("① 图 4.6(b)-1 的曲线在 0~10 Hz 内几乎水平（|H(0)| = 1），到 −3 dB 点之后按 −100 dB/decade 下降——"
     "这正是 5 阶低通滤波器的特征；输出的 fc = 11.9267 Hz 就是这个 −3 dB 点。")
para("② 两个载波频率处的增益：f1 = 200 Hz 处 |H| = 7.573×10⁻⁷（−122.4 dB），f2 = 400 Hz 处 |H| = 2.37×10⁻⁸（−152.5 dB）。"
     "载波几乎被完全阻断，这正是 (d) 中直接滤波什么也得不到的原因。")
para("③ 反过来说，只要先把已调信号乘回同频载波，基带分量就被搬到 0 Hz 附近（那里 |H| = 1），"
     "而 2ω₁ = 400 Hz、ω₂ ± ω₁ = 200/600 Hz 这些产物仍留在阻带里被滤掉——这就是 (f)、(g) 解调方案能成立的频域依据。")
para("④ 设计上一个值得注意的细节：滤波器通带（≈12 Hz）与两个载波（200、400 Hz）之间留了十几倍的频率间隙，"
     "所以解调时对滤波器阶数、截止频率并不敏感，方案很“鲁棒”。")

# ===================== 4.6(c) =====================
heading("4.6(c) 题目")
para("dot 与 dash 都由低频分量构成，其频谱大致落在低通滤波器的通带内。用 ydot = lsim(bf, af, dot, t(1:length(dot))) 与 "
     "ydash = lsim(bf, af, dash, t(1:length(dash))) 分别滤波，画出输出与原信号的对照图。")

heading("4.6(c) 题目解析")
para("直接调用 lsim(bf, af, u, t)：bf、af 给出连续系统的分子/分母系数，u 是输入样点，t 是对应时刻，"
     "初始状态默认为零。lsim 对 H(s) 做数值积分（相邻时刻之间按线性插值近似输入），输出的就是该连续系统的时域响应。")
para("采样间隔 τ = 0.25 ms，远小于滤波器的时间常数 1/(2π·11.93) ≈ 13 ms，数值积分误差可以忽略；"
     "滤波器的直流增益 bf(6)/af(6) = 1，所以低频分量会原样通过。")

heading("4.6(c) 程序和结果图")
para("程序文件 p46c.m：")
code_file("p46c.m")
para("命令行窗口输出：")
console("p46c")
fig("p46c_1.png", "图 4.6(c)-1 dash(t) 与滤波后的 ydash(t)")
fig("p46c_2.png", "图 4.6(c)-2 dot(t) 与滤波后的 ydot(t)")

heading("4.6(c) 对结果的分析和解释")
para("① 图 4.6(c)-1、-2 中输出是原波形的平滑版：峰值从 27.49 降到 23.27，前后沿被拉缓，但极性、位置、"
     "以及曲线下的面积（直流分量）都保持不变。")
para("② 输出 [max(abs(ydash)) max(abs(ydot))] = [23.2748 23.2748] 两个数相同，与 dot、dash 互为相反数一致——"
     "线性系统对相反数的输入给出相反数的输出，绝对值自然一样。")
para("③ 峰值只衰减到 0.85 倍，说明 dot、dash 的频谱确实“大致落在通带内”（题目原话）："
     "被削掉的是 3 Hz 以上的小部分，反映为前沿变缓，主要能量一点没丢。")
para("④ 面积不变这一点最关键：解调要恢复的是 m(t) 的信息（哪些元素、顺序如何），而不是脉冲的高频细节；"
     "低通把细节抹平，恰恰是想要的“只留下包络”。")

# ===================== 4.6(d) =====================
heading("4.6(d) 题目")
para("把 dash 与 cos(2πf₁t) 相乘得到 y(t) = dash(t)cos(2πf₁t)，再送入 (b) 的低通滤波器，画出 y(t) 与输出 yo(t)，"
     "并说明结果是否在意料之中。")

heading("4.6(d) 题目解析")
para("由相乘性质，y(t) = dash(t)cos(2πf₁t) 的频谱是")
para("Y(jω) = ½[D(j(ω − ω₁)) + D(j(ω + ω₁))]，", mono=True)
para("即把 dash 的频谱整体搬到 ±200 Hz 两处、幅度减半。原本在 0 Hz 附近的能量全部离开了通带，"
     "再经过 11.93 Hz 的低通，按 (b) 的 −122 dB 计算，输出只剩 10⁻⁵ 量级的残余。")

heading("4.6(d) 程序和结果图")
para("程序文件 p46d.m：")
code_file("p46d.m")
para("命令行窗口输出：")
console("p46d")
fig("p46d_1.png", "图 4.6(d)-1 y(t) = dash(t)cos(2πf₁t)")
fig("p46d_2.png", "图 4.6(d)-2 yo(t)：直接低通后的输出")

heading("4.6(d) 对结果的分析和解释")
para("① 图 4.6(d)-1 里 y(t) 在一个脉冲之内振荡了约 74 次（0.37 s × 200 Hz），峰包络仍是 ±27 左右，"
     "但能量已经全部集中在 200 Hz。")
para("② 图 4.6(d)-2 的 yo(t) 几乎是一条零线，输出 [max(abs(y)) max(abs(yo))] = [27.4573 0.0000] 中的 0.0000 是短格式显示的结果，"
     "实测 max|yo| = 2.57×10⁻⁵。按峰值乘上载波处的增益估算：27.5 × |H(200 Hz)| = 27.5 × 7.573×10⁻⁷ ≈ 2.1×10⁻⁵，"
     "与实际值同一量级，二者相差约 25% 是脉冲本身占了 ±10 Hz 带宽、滤波器在这段区间里仍有可观变化所致。")
para("③ 这个结果是意料之中的：调制把信号“搬出”了通带，滤波器再“好”也只能滤掉它。"
     "要取回消息，接收端必须先把 y(t) 乘回 cos(2πf₁t)（同步解调），把频谱搬回 0 Hz 附近，再由同一个低通取出基带。")
para("④ 这也说明“调制—传输—解调”是一对相反的频谱搬移：调制用 ×cos 把基带搬到载波，解调用 ×cos 再搬回来，"
     "然后才低通。少了最后这一步乘法，(f) 里的 m₁(t) 就出不来。")

# ===================== 4.6(e) =====================
heading("4.6(e) 题目")
para("解析地求出下列三个信号（用 M(jω) 表示 m(t) 的频谱）的傅里叶变换："
     "m(t)cos(2πf₁t)cos(2πf₁t)，m(t)cos(2πf₁t)sin(2πf₁t)，m(t)cos(2πf₁t)cos(2πf₂t)。")

heading("4.6(e) 题目解析")
para("统一用两条积化和差公式：cosA cosB = ½[cos(A−B) + cos(A+B)]，cosA sinB = ½[sin(A+B) + sin(B−A)]，"
     "再配合频移性质 m(t)cos(ω₀t) ⇔ ½[M(j(ω−ω₀)) + M(j(ω+ω₀))]、m(t)sin(ω₀t) ⇔ (1/2j)[M(j(ω−ω₀)) − M(j(ω+ω₀))]。")
para("① m(t)cos(ω₁t)cos(ω₁t) = ½m(t) + ½m(t)cos(2ω₁t)：")
para("⇔ ½M(jω) + ¼M(j(ω−2ω₁)) + ¼M(j(ω+2ω₁))。", mono=True)
para("② m(t)cos(ω₁t)sin(ω₁t) = ½m(t)sin(2ω₁t)：")
para("⇔ (1/2j)[M(j(ω−2ω₁)) − M(j(ω+2ω₁))]。", mono=True)
para("③ m(t)cos(ω₁t)cos(ω₂t) = ½m(t)[cos((ω₂−ω₁)t) + cos((ω₂+ω₁)t)]：")
para("⇔ ½[M(j(ω−(ω₂−ω₁))) + M(j(ω+(ω₂−ω₁)))] + ½[M(j(ω−(ω₂+ω₁))) + M(j(ω+(ω₂+ω₁)))]。", mono=True)
para("注意 ① 的第一项 ½M(jω) 落在零频附近，(d) 里被低通保留下来的正是这一项，其余各项都在 2ω₁、ω₂ ± ω₁ 上。")

heading("4.6(e) 程序和结果图")
para("本题是推导题，不需要写程序，也没有图形结果。")

heading("4.6(e) 对结果的分析和解释")
para("① 第 ① 式说明：把已调信号再乘一次同频（同相）载波，频谱中会出现一个 ½M(jω) 的“基带副本”，"
     "这就是同步解调能恢复 m(t) 的根本原因；另外两项在 ±2ω₁ 上，被低通滤掉。")
para("② ② 式说明：若本地载波与发射载波正交（一个 cos 一个 sin），得到的是原频谱的正、负频移之差，"
     "没有基带副本，过低通后为 0——这正是 m₁ 与 m₃ 能同频共存的原理，也提醒我们本地载波的相位必须对。")
para("③ ③ 式说明：两个不同频率的载波相乘，基带项出现在 ω₂ − ω₁ 和 ω₂ + ω₁ 上；"
     "本题 f₂ − f₁ = 400 − 200 = 200 Hz ≠ 0，所以 m₁ 与 m₂ 之间不会出现基带串扰，两路消息在频域上是分开的。")
para("④ 由 ①②③ 可以直接写出 (f)、(g) 的解调方案：x(t) 乘 cos(ω₁t) 后过低通得 ½m₁；乘 sin(ω₁t) 后过低通得 ½m₃；"
     "乘 sin(ω₂t) 后过低通得 ½m₂（x(t) 中 m₂ 调制在 sin(ω₂t) 上，用 sin 解调）。")

# ===================== 4.6(f) =====================
heading("4.6(f) 题目")
para("利用 (e) 的结果和 (b) 的频率响应，设计从 x(t) 中提取 m₁(t) 的方案，画出 m₁(t)，并判断它代表 Morse 码里的哪个字母。")

heading("4.6(f) 题目解析")
para("x(t) = m₁cos(ω₁t) + m₂sin(ω₂t) + m₃sin(ω₁t)，f₁ = 200 Hz、f₂ = 400 Hz。按 (e) 的方案，把 x(t) 乘上 cos(ω₁t)：")
para("x(t)cos(ω₁t) = ½m₁ + ½m₁cos(2ω₁t) + ½m₃sin(2ω₁t) + m₂sin(ω₂t)cos(ω₁t)，", mono=True)
para("其中第二、三项在 400 Hz，第四项在 200 Hz 与 600 Hz——全部落在 (b) 那个 11.93 Hz 低通的阻带之外。"
     "所以过一遍 (bf, af)，输出就是 ½m₁，再乘 2 得到 m₁。")
para("为了读码，把 2 s 分成四个 0.5 s 的区间（每个区间正好是一个 Morse 元素），在每个区间里找最大值、最小值，"
     "按“正峰 = dash、负峰 = dot”读出符号（极性约定见 (g) 的分析）。")

heading("4.6(f) 程序和结果图")
para("程序文件 p46f.m：")
code_file("p46f.m")
para("命令行窗口输出：")
console("p46f")
fig("p46f_1.png", "图 4.6(f)-1 从 x(t) 中解调出的 m₁(t)")

heading("4.6(f) 对结果的分析和解释")
para("① 图 4.6(f)-1 上有三个明显的脉冲包，峰值分别出现在 t ≈ 0.35、0.85、1.35，间隔 0.5 s，正好是一个 Morse 元素的位置；"
     "第四个区间里只有一个 1.43 的拖尾，是第三个脉冲经低通后的余波，不是新的元素。")
para("② 命令行输出给出三个元素的峰值：+23.27、−23.28、−23.27（对应时间 0.348、0.848、1.348）。"
     "幅度 23.27 正好等于 (c) 里的 |ydash|，说明解调出来的确实是同一个低通对原始元素的作用结果，没有额外的增益误差。")
para("③ 按“正峰记为 −、负峰记为 ·”的约定（理由见 (g)），m₁ 的符号序列是“−··”，查 Morse 表即字母 D。")
para("④ 值得注意的是，m₂ 与 m₃ 对 m₁ 的“污染”确实被压到可以忽略：图中三个脉冲之间是干净的零，"
     "没有 200/400 Hz 拍频留下的毛刺，说明 (b) 的滤波器阶数（5 阶）和截止频率（11.93 Hz）选得是够的。")

# ===================== 4.6(g) =====================
heading("4.6(g) 题目")
para("对 m₂、m₃ 重复 (f) 的做法，判断它们代表的字母，并回答：Agent 008，未来在哪里？")

heading("4.6(g) 题目解析")
para("与 (f) 完全相同，只换本地载波：x(t) 中 m₂ 调制在 sin(ω₂t) 上，所以乘 sin(ω₂t) 再低通，取出 ½m₂；"
     "m₃ 调制在 sin(ω₁t) 上，乘 sin(ω₁t) 再低通，取出 ½m₃。")
para("这里最容易出错的是 m₁ 与 m₃：两者用的是同一个频率 f₁，只是一个在 cos 上、一个在 sin 上。"
     "本地载波必须一个用 cos、一个用 sin，否则两路会互相串（用 cos 解调 m₃ 得到 0，用 sin 解调 m₁ 也得到 0）。")
para("三条消息的符号序列用同一套判据读出后，查 Morse 表拼成单词。")

heading("4.6(g) 程序和结果图")
para("程序文件 p46g.m：")
code_file("p46g.m")
para("命令行窗口输出：")
console("p46g")
fig("p46g_1.png", "图 4.6(g)-1 解调出的 m₂(t)")
fig("p46g_2.png", "图 4.6(g)-2 解调出的 m₃(t)")

heading("4.6(g) 对结果的分析和解释")
para("① 图 4.6(g)-1 的 m₂ 是三个连续的负峰，符号序列 “···”，查表是字母 S；"
     "图 4.6(g)-2 的 m₃ 是“负、正、正、负”四个元素，符号序列 “·−−·”，查表是字母 P。")
para("② 把三条消息合起来：m₁ = D、m₂ = S、m₃ = P，即 “DSP”。007 的遗言是：The future of technology lies in DSP"
     "——未来在于数字信号处理，这正是一门信号与系统课的“标准答案”。")
para("③ 关于极性：数据文件里 dot 是正向脉冲、dash 是它的负向副本（dash = −dot），若直接按“正向 = dot = ·”去读，"
     "三条消息会变成 “.--”“---”“-..-”，即 W、O、X，不成词；换成“负峰 = ·、正峰 = −”的读法，三条消息是 “-..”“...”“.--.”，"
     "即 D、S、P。这说明数据生成时 Morse 码的“·”用的是负向那一段波形（等价地说，载波相位取了 π）；两种读法给出的波形完全一样，"
     "只差一个整体符号，而只有 DSP 能拼成一个词，所以解调结果照此定标。")
para("④ 三路消息能在同一段 x(t) 里共存，靠的是两个手段：m₂ 与另外两路频率不同（400 Hz 对 200 Hz），"
     "m₁ 与 m₃ 频率相同但载波正交（cos 对 sin）。前者是频分复用，后者是正交复用，(e) 的 ①②③ 已经把这两种“不串”的条件写清楚了。")

# ===================== Experience =====================
heading("经验总结：", 13)
para("1、4.6 要用 ctftmod.mat，可工作区里没有这个文件（课件只写了“需要下载”），MATLAB 直接报 load 找不到文件。"
     "最后从 Computer Explorations 工具箱的公开副本里取到（buck/ctftmod.mat，MAT v4 格式的老文件），"
     "放进 Lab 4 目录后 load 一切正常。以后再遇到“题目引用了某个 .mat”，先确认数据文件在不在，再谈写代码。（焦正铖）")
para("2、freqs(bf,af,w) 的第三个参数给标量时会被当成点数 N，直接报“N 应为整数值”；要算单个频点必须传一个长度 ≥ 2 的向量。"
     "我一开始写 freqs(bf,af,2*pi*f1) 就卡在这里，改成 freqs(bf,af,2*pi*[f1 f2]) 才一次拿到两个载波处的增益。（焦正铖）")
para("3、4.2 的频率轴一开始按 k=0..N−1 直接写 2πk/(Nτ)，画出来零频在图的左端、后半段频率为负，"
     "和 fftshift 之后的 Y 完全对不上。改用 ω_k = −π/τ + 2πk/(Nτ) 之后，零频落在第 501 个点，两条曲线才重合。（焦正铖）")
para("4、4.6(f) 里第一版直接对 x(t) 做 fft 找谱峰，能看到 200 Hz 和 400 Hz 两根线，但根本分不清哪根对应哪一路消息；"
     "改成“乘本地载波 + 低通”之后三路才分开。也正因为 f₂ − f₁ 正好等于 f₁，本地载波不能一律用 cos，"
     "m₁ 与 m₃ 必须一个 cos 一个 sin，否则两路会互相抵消为 0。（焦正铖）")
para("5、解调出来的符号一开始和 Morse 表对不上：按文件里 dot 为正向波形去读，得到的是 WOX，不成词。"
     "后来发现 dot 与 dash 在数据里互为相反数，整体符号只是载波相位 π 的约定问题，"
     "按“能拼出有意义的单词”定标才读出 DSP。（焦正铖）")

heading("自我评分", 13)
para("焦正铖：100")

for p in doc.paragraphs:
    t = p.text
    if t.startswith('程序文件') or t.startswith('命令行窗口输出') or t.startswith('辅助函数'):
        p.paragraph_format.keep_with_next = True

out = os.path.join(BASE, "Lab 4.docx")
doc.save(out)
print("SAVED:", out)
