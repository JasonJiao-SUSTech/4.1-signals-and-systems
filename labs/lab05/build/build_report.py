# -*- coding: utf-8 -*-
"""Build the Lab 5 report (SSN, SNR, envelope for both speech files)."""
import os
from docx import Document
from docx.shared import Pt, Inches, Mm
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

BASE = r"E:\大四上\信号和系统\实验课\作业\Lab 5"
FIG = os.path.join(BASE, "build", "figs")
OUT = os.path.join(BASE, "build", "out")

doc = Document()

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


def para(text="", size=11, bold=False, align=None, space_after=4, mono=False, keep_next=False):
    p = doc.add_paragraph()
    if align is not None:
        p.alignment = align
    pf = p.paragraph_format
    pf.space_after = Pt(space_after)
    pf.space_before = Pt(0)
    pf.keep_with_next = keep_next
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


def code(lines, size=9.5, keep_head=4):
    n = len(lines)
    for idx, ln in enumerate(lines):
        p = doc.add_paragraph()
        pf = p.paragraph_format
        pf.space_after = Pt(0)
        pf.space_before = Pt(0)
        pf.line_spacing = 1.0
        pf.left_indent = Inches(0.18)
        if n > 1:
            pf.keep_with_next = idx < min(keep_head, n - 1)
        r = p.add_run(ln if ln else " ")
        set_cn(r, size=size, mono=True)


def code_file(name):
    path = os.path.join(BASE, name)
    with open(path, encoding='utf-8') as f:
        code(f.read().rstrip('\n').split('\n'))


def console(name):
    path = os.path.join(OUT, name + '.txt')
    with open(path, encoding='utf-8') as f:
        txt = f.read().replace('\r', '')
    lines = txt.split('\n')
    while lines and not lines[0].strip():
        lines.pop(0)
    while lines and not lines[-1].strip():
        lines.pop()
    out = []
    for ln in lines:
        if not ln.strip() and out and not out[-1].strip():
            continue
        out.append(ln.rstrip())
    code(out, keep_head=len(out))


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


hp = sec.header.paragraphs[0]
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
r = fp.add_run("Signals and Systems 实验报告 · Lab 5 — ")
set_cn(r, size=9)
add_page_number(fp)

# ===================== Title =====================
t = doc.add_paragraph()
t.alignment = WD_ALIGN_PARAGRAPH.CENTER
t.paragraph_format.space_after = Pt(2)
r = t.add_run("Lab 5：项目 1 的准备工作（滤波器）")
set_cn(r, size=15, bold=True)

t2 = doc.add_paragraph()
t2.alignment = WD_ALIGN_PARAGRAPH.CENTER
t2.paragraph_format.space_after = Pt(10)
r = t2.add_run("——巴特沃斯滤波器、语谱噪声 SSN 与语音包络提取")
set_cn(r, size=11)

info = doc.add_paragraph()
info.alignment = WD_ALIGN_PARAGRAPH.CENTER
info.paragraph_format.space_after = Pt(12)
r = info.add_run("姓名1：焦正铖        学号1：12311306        姓名2：              学号2：")
set_cn(r, size=11)

# ===================== Introduction =====================
heading("实验目标概括：", 13)
para("本次实验是 Project 1 的准备：先掌握巴特沃斯滤波器的设计与验证，再用它做两件事——"
     "把白噪声整形成语谱噪声、从语音里提取包络。题目提供了两段语音（C_01_01、C_01_02），"
     "下面每一部分都用这两段语音各做一遍。具体目标如下：")
para("（1）能用 butter(n, f_c/(fs/2)) 设计数字巴特沃斯低通滤波器，并用 freqz 从幅频特性上验证："
     "−3 dB 点等于设定的截止频率，阻带滚降为 −20n dB/decade；")
para("（2）能按“估计语音功率谱（pwelch）→ 由谱形设计 fir2 滤波器 → 滤白噪声”的步骤，"
     "为两段语音分别生成语谱噪声 SSN，并把噪声能量调到指定信噪比（SNR = −5 dB），"
     "再在保持该 SNR 的前提下把 y 的能量归一到 x；")
para("（3）能用巴特沃斯低通对整流后的语音提取包络，定量比较截止频率（100/200/300 Hz）与阶数（2/6 阶）"
     "对包络平滑程度、峰值大小的影响，说明“带宽决定跟随多快、阶数决定过渡带多陡”。")

# ===================== 5.1 =====================
heading("5.1 题目")
para("生成一段语谱噪声（speech-shaped noise, SSN），并画出所用语音信号与所得 SSN 的频谱。"
     "题目提供两段音频 C_01_01.wav 与 C_01_02.wav；估计功率谱用 "
     "[Pxx,w] = pwelch(sig, Windows, noverlap, nfft, fs)，其中 nfft = 512、noverlap = nfft/2、Windows = hamming(nfft)。")

heading("5.1 题目解析")
para("① 语谱噪声的做法：白噪声本身频谱平坦，把它通过一个幅频特性等于语音谱形的滤波器，"
     "就得到“长期谱像语音、细节仍随机”的噪声，用来做掩蔽实验比白噪声更接近真实场景。")
para("② 两段语音各生成一条 SSN：每段语音用自己的谱形设计自己的语谱滤波器，"
     "所以两条 SSN 的谱形分别对应两条语音；后面 5.2、5.3 两条语音也就都有各自配套的噪声。"
     "（下载下来的文件名被系统加了“(1)”后缀，脚本按实际文件名读取。）")
para("③ 谱形估计：单句的功率谱起伏很大，先把每段语音各自串联 10 次（语音 1 得 32.6 s、语音 2 得 18.5 s）"
     "再估计，pwelch 平均的帧数多了，谱形才稳定。取 512 点 Hamming 窗、重叠 256、nfft = 512，"
     "对应帧长 32 ms、频率分辨率 fs/512 = 31.25 Hz。")
para("④ 设计滤波器：fir2(3000, f/(fs/2), sqrt(Pxx/max(Pxx)))。fir2 要求归一化频率 f/(fs/2) 落在 [0,1]、"
     "首尾分别为 0 和 1——pwelch 返回的 f 从 0 到 fs/2，除以 fs/2 正好满足。目标幅度取 PSD 的开方："
     "PSD 是幅度的平方，开方才还原成 |H| 的形状；除以 max(Pxx) 只是把整体电平归一，不影响谱形。")
para("⑤ 激励与输出：1-2*rand(1,N) 给出 (−1,1) 上均匀分布的白噪声（均值 0、方差 1/3、rms = 0.577）；"
     "filter(b,1,noise) 用各自的 FIR 滤波器把它整形成 SSN。")

heading("5.1 程序和结果图")
para("程序文件 p51.m：")
code_file("p51.m")
para("命令行窗口输出：")
console("p51")
fig("p51_1.png", "图 5.1-1 两段语音的波形（上）与各自 10 段串联后的功率谱（下）")
fig("p51_2.png", "图 5.1-2 由两段语音分别生成的 SSN")
fig("p51_3.png", "图 5.1-3 语音与对应 SSN 的功率谱对比（上：语音 1；下：语音 2）")

heading("5.1 对结果的分析和解释")
para("① 图 5.1-1 上半是两段语音：语音 1 长 3.26 s、有三个音节段，前 0.15 s 静音；语音 2 长 1.85 s、"
     "音节更紧凑。下半的 PSD 显示两条谱形不同：语音 1 的谱峰在 344 Hz、max(Pxx) = 1.144×10⁻⁵，"
     "语音 2 的谱峰在 719 Hz、max(Pxx) = 5.458×10⁻⁶——两段语音的谱形和整体强度都不同。")
para("② 图 5.1-2 是两条 SSN：它们都由白噪声生成，但波形包络不同，因为各自的滤波器谱形不同。"
     "输出里 rms(noise) = 0.5776 与 0.5766，都接近 1/√3，验证了 1-2*rand 是均匀分布；"
     "rms(ssn) 只有 0.1007 与 0.1442，说明滤波器把大部分频段的能量都衰减了，两条 SSN 的 rms 不同正是谱形不同的结果。")
para("③ 图 5.1-3 把语音与它的 SSN 画在一起：每条 SSN 的谱形与对应语音几乎平行（峰谷位置一致），"
     "说明“语谱”这部分完全来自语音、“随机”这部分来自白噪声，两者的分工正是这个方法的要点。")
para("④ 结论：两段语音各得到一条与其谱形匹配的 SSN；由于两段语音的谱不同，SSN 1 与 SSN 2 并不相同，"
     "5.2 里必须各用各的噪声，“在 1 中产生的 SSN”对每条语音指的就是它那一条。")

# ===================== 5.2 =====================
heading("5.2 题目")
para("在 5.1 使用的语音信号里加入 5.1 产生的 SSN，即 y = x + SSN，但需保证 SNR 为 −5 dB，"
     "并标准化 y 相对于 x(t) 的能量（即修改 y 的能量，使其等于 x 的能量）。")

heading("5.2 题目解析")
para("① 按定义 SNR = 20log10(‖x‖/‖n‖) = −5 dB，所以 ‖n‖ = ‖x‖·10^(5/20) = 1.778‖x‖："
     "噪声的范数要比信号大 78%。注意指数是 +5/20 而不是 −5/20，负信噪比意味着噪声更大。")
para("② 缩放噪声：n = n/norm(n)*norm(x)*10^(-snr_target/20)，先把 SSN 归一化到单位范数，"
     "再乘上目标范数；这样不管 5.1 得到的 SSN 原来多大幅度，都能精确落到 −5 dB。")
para("③ 叠加与能量归一：y = x + n，再取 a = norm(x)/norm(y)、y = y/norm(y)*norm(x)。"
     "因为 −5 dB 时 ‖y‖ ≈ 2.04‖x‖，归一化系数 a 约为 0.49。")
para("④ 归一化不改变 SNR：y 整体乘 a，信号项和噪声项同乘同一个因子，比值不变；"
     "所以“能量归一到 x”只影响绝对电平，不影响信噪比。两段语音各做一遍，参数和流程完全相同。")

heading("5.2 程序和结果图")
para("程序文件 p52.m：")
code_file("p52.m")
para("命令行窗口输出：")
console("p52")
fig("p52_1.png", "图 5.2-1 两段语音的干净波形与加噪波形（SNR = −5 dB）")
fig("p52_2.png", "图 5.2-2 叠加到两段语音上的 SSN（能量已调到 −5 dB 对应的水平）")

heading("5.2 对结果的分析和解释")
para("① 输出里两条语音都是 snr1 = snr2 = −5.00 dB：调整后实测 SNR 正好是 −5 dB，"
     "能量归一化之后仍是 −5 dB，与解析 ④ 的推断一致。")
para("② 归一化系数分别是 0.4917（语音 1）和 0.4863（语音 2），都略小于 0.5，与 ‖y‖ ≈ 2.04‖x‖ 相符；"
     "归一化后 |x| 与 |y| 完全相等（12.3590 与 9.3291），说明“y 的能量等于 x 的能量”对两条语音都做到了。")
para("③ 图 5.2-1 中两条 y(t) 都被噪声填满，语音的音节轮廓只能勉强看出——这正是 −5 dB 的直观含义："
     "噪声能量是信号能量的 3.16 倍。语音 2 更短，整段只有一句，加噪后几乎看不出音节结构。")
para("④ 为什么必须归一化：Project 1 要在不同 SNR 条件下比较包络线索的作用，如果各条件的绝对电平不同，"
     "响度差异会混进结果；统一能量后，被试听到的只有“信噪比”和“包络”两个变量的差别。")

# ===================== 5.3(a) =====================
heading("5.3(a) 题目")
para("使用二阶巴特沃斯低通滤波器（butter）来获取包络，截止频率分别为 f_cut = 100、200 和 300 Hz。"
     "在一个图中绘制这三个包络波形，并描述它们之间的差异。")

heading("5.3(a) 题目解析")
para("① 包络提取的原理：语音是“快变载波 + 慢变幅度”的信号，先做全波整流 |x(t)|，把负半周翻上来，"
     "再用低通把载在上面的高频细节滤掉，剩下的就是幅度包络。")
para("② 滤波器设计：butter(2, f_c/(fs/2))，第二个参数是归一化到 Nyquist 频率的数字截止频率；"
     "2 阶巴特沃斯在截止点下降 3 dB，之后按 −40 dB/decade 滚降。")
para("③ 实现：filter(b,a,|x|) 直接对整流信号滤波（因果滤波，会带来一点相位延迟和起始暂态）；"
     "三个滤波器只有截止频率不同、阶数相同，这样比较出的差别只来自带宽。")
para("④ 两条语音各画一张包络图，另用一张图（与语音无关）给出三条滤波器的幅频特性："
     "−3 dB 点应分别落在 100、200、300 Hz，而三条曲线的形状（滚降斜率）应该完全一样。")

heading("5.3(a) 程序和结果图")
para("程序文件 p53a.m：")
code_file("p53a.m")
para("命令行窗口输出：")
console("p53a")
fig("p53a_1.png", "图 5.3(a)-1 三个二阶巴特沃斯低通的幅频特性（f_c = 100 / 200 / 300 Hz）")
fig("p53a_2.png", "图 5.3(a)-2 语音 1 的三种截止频率包络（上：全段；下：0.4–1.4 s 放大）")
fig("p53a_3.png", "图 5.3(a)-3 语音 2 的三种截止频率包络（上：全段；下：0.4–1.4 s 放大）")

heading("5.3(a) 对结果的分析和解释")
para("① 图 5.3(a)-1 中三条 |H| 的 −3 dB 点分别落在 100、200、300 Hz，之后都以约 40 dB/decade 下降——"
     "形状相同、只是沿频率轴平移，符合“二阶巴特沃斯最大平坦、滚降固定”的结论。")
para("② 图 5.3(a)-2（语音 1）与 5.3(a)-3（语音 2）的全段图上，三条包络的整体轮廓几乎一样（都跟着音节起伏）；"
     "放大到 0.4–1.4 s 后差别才显出来：100 Hz 的曲线最平滑，300 Hz 的曲线在音节内部多出许多小的上下起伏。"
     "两条语音的表现一致。")
para("③ 数值上，语音 1 三条包络的最大值是 0.1142 / 0.1318 / 0.1549、标准差 0.0302 / 0.0307 / 0.0320；"
     "语音 2 是 0.1142 / 0.1197 / 0.1336、标准差 0.0283 / 0.0288 / 0.0299。两条语音都是“fc 越大、"
     "峰值越高、起伏越大”，因为 fc 越高，越多“音节内”的快速成分（几十到几百 Hz 的幅度调制、音高脉动）被保留；"
     "100 Hz 把这些成分滤掉，只留下音节级的缓慢变化。")
para("④ 相关系数也是同样的规律：语音 1 的 c(100,200) = 0.9868、c(200,300) = 0.9813、c(100,300) = 0.9480；"
     "语音 2 是 0.9855、0.9822、0.9482。相邻两个截止频率的包络几乎重合，两端（100 与 300 Hz）差得最多，"
     "说明影响是单调且集中在低频端。")
para("⑤ 结论：包络的时间分辨率由截止频率决定。fc 太低会抹掉本应保留的起伏（如爆破、塞音的起始），"
     "太高又会把音高周期当成包络起伏；语音包络的主要变化在 2–20 Hz 量级，取 100–200 Hz 已足够，"
     "300 Hz 以上开始“过细”。")

# ===================== 5.3(b) =====================
heading("5.3(b) 题目")
para("分别使用 2 阶和 6 阶巴特沃斯低通滤波器来获取包络，截止频率为 200 Hz。在一个图中绘制这两个包络波形，"
     "并描述它们之间的差异。")

heading("5.3(b) 题目解析")
para("① 阶数决定的是过渡带的陡度：n 阶巴特沃斯在阻带按 −20n dB/decade 衰减，2 阶是 −40、6 阶是 −120；"
     "阶数越高，通带内越平坦、截止点之后掉得越快。")
para("② 同样的截止频率、不同的阶数，对包络的影响体现在“200 Hz 以上残留多少”：2 阶在 400 Hz 才衰减约 12 dB，"
     "6 阶在 400 Hz 已衰减约 36 dB。")
para("③ 程序结构与 (a) 一样，只是把阶数换成 2 和 6，两条语音各画一张包络图，"
     "另用一张图（与语音无关）对照两种阶数的幅频特性。")

heading("5.3(b) 程序和结果图")
para("程序文件 p53b.m：")
code_file("p53b.m")
para("命令行窗口输出：")
console("p53b")
fig("p53b_1.png", "图 5.3(b)-1 2 阶与 6 阶巴特沃斯低通的幅频特性（f_c = 200 Hz）")
fig("p53b_2.png", "图 5.3(b)-2 语音 1：2 阶与 6 阶滤波器提取的包络（上：全段；下：放大）")
fig("p53b_3.png", "图 5.3(b)-3 语音 2：2 阶与 6 阶滤波器提取的包络（上：全段；下：放大）")

heading("5.3(b) 对结果的分析和解释")
para("① 图 5.3(b)-1 两条 |H| 的 −3 dB 点都在 200 Hz，但 6 阶在 300 Hz 之后几乎垂直下落，"
     "2 阶要拖到 500 Hz 以上才降到 −20 dB 左右：这就是“阶数决定滚降”的直接体现。")
para("② 图 5.3(b)-2、-3 中两条包络几乎重合，6 阶都略低、略平滑：语音 1 的最大值 0.1318（2 阶）对 0.1117（6 阶）、"
     "标准差 0.0307 对 0.0302、最大差 0.0374、相关系数 0.9697；语音 2 是 0.1197 对 0.1156、0.0288 对 0.0284、"
     "最大差 0.0591、相关系数 0.9593。")
para("③ 差别的原因：6 阶把 200–600 Hz 的残留（主要是音高谐波）压得更干净，包络更“纯”，"
     "但同时也削掉了这部分快速起伏，所以峰值略降；2 阶漏过一些 300–400 Hz 的成分，包络上多一点细节。"
     "两条语音的差异大小不同（最大差 0.0374 对 0.0591），说明这个影响与语音本身的谱形强度有关，不是一个固定常数。")
para("④ 代价：阶数越高，滤波器的冲激响应/阶跃响应越长，短促音节之间会互相“糊”在一起，"
     "而且相位非线性更强（群延迟随频率变化更大）。所以不是阶数越高越好，2–6 阶是工程上的常见折中；"
     "两条语音上 2 阶都已够用，6 阶的改进有限。")

# ===================== Experience =====================
heading("经验总结：", 13)
para("1、音频文件名带“(1)”后缀（BB 上重复下载留下的），脚本里必须按实际文件名 audioread，"
     "写成 C_01_01.wav 会直接报“文件不存在”。（焦正铖）")
para("2、两段语音要各生成自己的 SSN：一开始只按第一段语音算谱形，两条语音共用一条噪声，"
     "结果第二条语音的噪声响度对不上。改成循环处理、每段用自己的谱形后，两条的 SNR 才都能精确落在 −5 dB。（焦正铖）")
para("3、写 SNR 验证那一步时，差点用 20log10(norm(x)/norm(y-x)) 去算——y 已经被整体缩放，"
     "y−x 里混进了缩放后的信号项，算出来不是 −5 dB；正确做法是对 a*x 与 a*n 分别求范数。"
     "最后两条语音用这两种量算出的 SNR 都是 −5.00 dB，才对上。（焦正铖）")
para("4、三条包络画在全段图里几乎分不出来（相关系数都在 0.95 以上），必须放大到 0.4–1.4 s 才能看出"
     "“100 Hz 更平滑、300 Hz 更毛躁”，所以图里加了 zoom 子图。（焦正铖）")
para("5、一开始以为阶数越高包络越“准”，实测 6 阶的峰值反而比 2 阶低（语音 1：0.1117 对 0.1318）："
     "高阶把音高谐波压干净的同时也削掉了包络的峰，包络变“纯”不等于变“准”。（焦正铖）")
para("6、白噪声的 rms 算出来是 0.5776（另一段 0.5766），正好是 1/√3，说明 1-2*rand 的均匀分布是对的；"
     "这个数可以当作“噪声生成是否正确”的自检指标。（焦正铖）")

heading("自我评分", 13)
para("焦正铖：100")

out = os.path.join(BASE, "Lab 5.docx")
doc.save(out)
print("SAVED:", out)
