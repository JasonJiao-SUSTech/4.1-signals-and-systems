from docx import Document
from docx.shared import Inches, Pt, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from pathlib import Path
D=Document(); sec=D.sections[0]; sec.top_margin=Cm(2.1); sec.bottom_margin=Cm(1.8); sec.left_margin=Cm(2.45); sec.right_margin=Cm(2.25)
# Visual language adapted to reference: monochrome, Song body, serif English/title, numbered hierarchy, centered captions/figures.
for name in ['Normal','Title','Heading 1','Heading 2','Heading 3','Caption']:
 s=D.styles[name]; s.font.name='Times New Roman'; s._element.rPr.rFonts.set(qn('w:eastAsia'),'宋体')
 if name=='Normal': s.font.size=Pt(10.5); s.paragraph_format.line_spacing=1.3; s.paragraph_format.space_after=Pt(3)
 if name=='Heading 1': s.font.name='宋体'; s._element.rPr.rFonts.set(qn('w:eastAsia'),'宋体'); s.font.size=Pt(13); s.font.bold=True; s.paragraph_format.space_before=Pt(10); s.paragraph_format.space_after=Pt(5)
 if name=='Heading 2': s.font.name='宋体'; s._element.rPr.rFonts.set(qn('w:eastAsia'),'宋体'); s.font.size=Pt(11); s.font.bold=True; s.paragraph_format.space_before=Pt(7); s.paragraph_format.space_after=Pt(3)

def para(text='',bold=False,center=False,indent=True):
 p=D.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER if center else WD_ALIGN_PARAGRAPH.JUSTIFY
 if indent and not center: p.paragraph_format.first_line_indent=Cm(.74)
 r=p.add_run(text); r.bold=bold; r.font.name='Times New Roman'; r._element.rPr.rFonts.set(qn('w:eastAsia'),'宋体'); r.font.size=Pt(10.5)
 return p
def heading(text,level=1): D.add_heading(text,level=level)
def caption(text):
 p=D.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.space_after=Pt(5); r=p.add_run(text); r.font.name='宋体';r._element.rPr.rFonts.set(qn('w:eastAsia'),'宋体');r.font.size=Pt(9.5)
def image(file,width=5.7):
 p=D.add_paragraph();p.alignment=WD_ALIGN_PARAGRAPH.CENTER;p.paragraph_format.space_before=Pt(2);p.add_run().add_picture(str(Path('figures')/file),width=Inches(width))
def table(headers,rows):
 t=D.add_table(rows=1,cols=len(headers));t.style='Table Grid';t.alignment=WD_TABLE_ALIGNMENT.CENTER
 for c,v in zip(t.rows[0].cells,headers): c.text=v
 for row in rows:
  cells=t.add_row().cells
  for c,v in zip(cells,row): c.text=v
 for row in t.rows:
  for c in row.cells:
   for p in c.paragraphs:
    p.paragraph_format.space_after=Pt(1)
    for r in p.runs:r.font.name='宋体';r._element.rPr.rFonts.set(qn('w:eastAsia'),'宋体');r.font.size=Pt(9)
 return t
# Header-like title on first page, like ref, no oversized colored cover
p=para('Project2: Modulation Classification with Deep Learning',True,True,False);p.paragraph_format.space_after=Pt(9)
p=para('姓名：____________    学号：____________    班级：____________',False,True,False)
heading('一、项目背景',1)
heading('1.1 人工神经网络的应用',2)
para('调制识别（Automatic Modulation Classification, AMC）是从接收信号中判断其调制类型的过程。军事领域可用于电子侦察、干扰与抗干扰通信；民用领域可用于无线电频谱监管、重点区域干扰源类型判断，以及动态频谱接入中的发射源感知。随着无线设备增多，自动识别可以减少对人工观察频谱图的依赖。')
image('cnn_flow.png',5.7);caption('图1 复基带信号经 CNN 完成调制识别的基本流程')
heading('1.1.1 军事领域',2);para('电子战系统需要在复杂电磁环境中发现、区分和跟踪通信信号。调制识别提供通信体制线索，能辅助后续信号分析和干扰策略选择；识别结果仍需结合频率、带宽、时序与其他情报信息综合判断。')
heading('1.1.2 民用领域',2);para('频谱监管部门可利用调制识别辅助判断无线电发射源类型，定位异常占用或干扰。认知无线电/动态频谱接入系统也可借助信号分类了解周边频谱使用情况，为信道选择与资源分配提供依据。')
heading('1.2 卷积神经网络与调制识别',1)
heading('1.2.1 调制信号表示',2);para('复基带采样可表示为 x[n]=I[n]+jQ[n]，其中 I、Q 分别为同相与正交分量。QPSK 每个符号携带 2 bit，8-PSK 携带 3 bit，64-QAM 携带 6 bit。高阶调制提高频谱效率，但星座点更密集，对噪声、相位与幅度失真更敏感。')
heading('1.2.2 CNN 基本结构',2);para('CNN 由卷积、非线性激活、池化及全连接分类层构成。卷积核在局部样本邻域内滑动并共享参数，学习 I/Q 轨迹的局部变化；ReLU 函数 f(x)=max(0,x) 提供非线性；池化压缩表示；全连接层汇总特征，Softmax 将输出转换为类别得分。网络由带标签信号训练，不需要预先手工指定全部判别特征。')
heading('1.2.3 帧与分类',2);para('预训练 CNN 不直接处理任意长度信号，而是接收固定长度帧。每帧包含 I/Q 两个通道。classify 对输入帧执行网络前向传播，输出预测标签 pred 与各类别得分 scores。得分是模型对当前帧的相对置信度，不保证任意信道条件下都正确。')
heading('二、实验任务与方法',1)
heading('2.1 实验目标',2);para('（1）使用老师提供的预训练 CNN 对 QPSK、8-PSK、64-QAM 进行识别并观察分数；（2）解释 helperModClassFrameGenerator 与 classify 的输入、输出和子流程；（3）通过 RRC 成形滤波与 FFT 绘制三种复基带信号的时域波形和频谱；（4）扩展训练时按 70%/15%/15% 划分训练、验证和测试数据，并用训练进度和混淆矩阵评估。')
heading('2.2 参数设置',2);table(['参数','本实验设置/用途'],[['调制方式','QPSK、8-PSK、64-QAM'],['每帧符号数','1024'],['每符号采样数 SPS','8'],['RRC 滚降系数 β','0.35'],['滤波器跨度','4 个符号'],['谱分析','对成形复基带 tx 进行 FFT，显示归一化频率']])
heading('2.3 复基带波形生成',2);para('先随机产生符号编号 d，再通过 pskmod 或 qammod 映射为复符号 syms。随后每个符号间插入 SPS−1 个零，经过根升余弦滤波器 h，得到 tx=filter(h,1,upsample(syms,SPS))。RRC 脉冲成形限制带宽并减小符号间干扰。FFT 使用 fft(tx,Nfft)，再用 fftshift 将零频移至中心。')
heading('三、基本任务结果与分析',1)
heading('3.1 成形波形与频谱',2);para('图2—图4展示按任务参数生成的复基带波形与 FFT 幅度谱。绘图为依据脚本相同的调制映射、RRC 参数生成的示例信号（随机种子固定）；用于说明波形和频谱形态，不代表 MATLAB 网络分类的实验得分。横轴为归一化频率（cycles/sample），时域图分别显示 I 与 Q。')
for i,n in enumerate(['QPSK','8-PSK','64-QAM'],2):
 image(f'{n}_wave_spectrum.png',5.7);caption(f'图{i} {n} 根升余弦成形基带波形及 FFT 幅度谱')
para('三种调制均经同一 RRC 滤波器，因此其主瓣宽度大体相近，主要由符号率与滚降系数决定。PSK 信号符号点幅度恒定，成形后包络仍随脉冲叠加变化；64-QAM 符号幅度多级，I/Q 时域幅度变化范围更明显。有限数据长度、窗函数及滤波器瞬态会造成频谱细节差异。')
heading('3.2 预训练网络识别结果',2);para('理论操作是将 tx 切分为 1024 点帧，转换为网络要求的 I/Q 双通道输入，再调用 [pred,scores]=classify(trainedNet,frames)，最后按 trainedNet 的类别顺序查看各类分数。任务要求观察 QPSK、8-PSK 和 64-QAM 的分数图。')
para('本次验证发现老师资料中的 trainedModulationClassificationNetwork.mat 虽声明变量为 SeriesNetwork，但在当前 MATLAB 中 load 后恢复为 uint32，无法调用 Layers 或 classify。这是输入模型文件的兼容/序列化问题，不是识别结果；因此没有编造概率或准确率。需用课程指定 MATLAB 版本打开官方 Live Script，重新训练或导出兼容的 SeriesNetwork/DAGNetwork 后再运行 Task1_Task3.m。')
table(['调制目标','预测类别','目标类得分','状态'],[['QPSK','待运行填写','待运行填写','模型文件需先修复/重导出'],['8-PSK','待运行填写','待运行填写','模型文件需先修复/重导出'],['64-QAM','待运行填写','待运行填写','模型文件需先修复/重导出']])
heading('四、函数原理与流程',1)
heading('4.1 helperModClassFrameGenerator',2);para('函数形式：y=helperModClassFrameGenerator(x,windowLength,stepSize,offset,sps)。x 为复数列向量；windowLength 为每帧采样点数；stepSize 为帧移；offset 为确定性起始偏移；sps 为每符号采样数。输出 y 是 windowLength×numFrames 的复数帧矩阵。帧数按 numFrames=floor(((numSamples−offset)−(windowLength−stepSize))/stepSize) 估算。')
image('frame_flow.png',6.0);caption('图5 helperModClassFrameGenerator 函数流程图')
para('函数先计算帧数，起点取 offset+randi([0,sps])，截取长度为 windowLength 的窗口；对窗口计算平均功率并除以其平方根进行单位功率归一化；起点每次增加 stepSize，直至输入末端。随机起点可增强模型对未知采样延迟的适应性。实际使用时应保证输入长度足够且帧功率非零。')
heading('4.2 classify 函数',2);para('调用形式：[pred,scores]=classify(trainedNet,unknownFrames)。输入 trainedNet 为已训练分类网络，unknownFrames 为尺寸、类型符合输入层要求的 I/Q 帧。输出 pred 为类别标签，scores 为每帧对所有类别的得分。')
image('classify_flow.png',6.0);caption('图6 classify 分类过程流程图')
para('分类过程首先检查输入格式，然后将 I/Q 双通道数据依次送入卷积、批归一化、ReLU、池化及全连接层，得到类别 logits。Softmax 将 logits 转换为分数，最高分所对应的类别成为预测标签。类别顺序必须与网络 Classes 属性一致。')
heading('五、扩展任务：重新训练与评估',1)
heading('5.1 数据集划分',2);para('扩展脚本 Extension_70_15_15.m 采用分层随机抽样：70% 用于更新网络权重，15% 用于训练过程中的验证和超参数监控，15% 仅用于最终测试。验证集不能参与梯度更新，测试集应保持独立，避免把最终评估信息泄漏到训练过程中。脚本使用 Adam 优化器、每批 256 帧、最多 12 个 epoch，并调用 helperModClassCNN 构造 CNN。')
heading('5.2 训练结果与混淆矩阵',2);para('由于提供的材料以官方 .mlx 实时脚本为主，需先在 MATLAB 中执行其数据生成部分并准备 rxFrames、rxLabels，再运行扩展脚本。脚本将显示训练进度图、测试集混淆矩阵，打印测试准确率并保存 trainedNet_Extension.mat。当前环境无法完成这一步数据训练，因此不以参考报告中的数字替代本次结果。运行后将 MATLAB 训练图与混淆矩阵截图插入此处，并填写测试准确率：________。')
heading('六、影响分类精度的因素',1);table(['影响因素','原因与预期影响','建议实验'],[['信噪比/衰落','噪声与多径改变星座和时频结构，低 SNR 易混淆','固定其他参数，测试多个 SNR 并绘制准确率曲线'],['频偏/相位/定时','引入 I/Q 旋转或帧偏移，导致与训练分布不一致','分别加入频偏、相位偏差和随机定时偏差'],['数据规模与均衡','样本不足或类别不均衡会使决策边界偏置','按类统计样本数，报告宏平均指标'],['帧长与帧重叠','帧过短信息不足；相邻重叠帧高度相关','对比不同帧长，并按波形/信道 realization 划分'],['优化超参数','学习率、batch size、epoch 影响收敛与过拟合','比较训练/验证曲线，避免使用测试集调参'],['数据泄漏','相邻帧跨集合可能夸大测试性能','优先按独立信号或信道实例拆分数据']])
heading('七、结论',1);para('本项目说明了从数字符号映射、I/Q 复基带生成、RRC 脉冲成形到 CNN 分类的完整思路，并通过示例波形、频谱和函数流程图说明核心步骤。QPSK、8-PSK 与 64-QAM 在符号相位/幅度结构上不同，CNN 可从 I/Q 帧学习相应特征。实验得分与准确率必须以可用的兼容网络和实际测试数据为依据；当前老师提供的网络文件无法恢复为网络对象，需要重导出后才能完成概率图与最终混淆矩阵。')
heading('参考文献',1);para('[1] MathWorks. Modulation Classification with Deep Learning Example（课程提供示例及辅助函数）.',indent=False);para("[2] O'Shea, T. J., Corgan, J., Clancy, T. C. Convolutional Radio Modulation Recognition Networks, 2016.",indent=False);para('[3] Project 2: Modulation Classification with Deep Learning，课程任务说明与参考报告。',indent=False)
# centered page number footer
for s in D.sections:
 f=s.footer.paragraphs[0];f.alignment=WD_ALIGN_PARAGRAPH.CENTER
 fld=OxmlElement('w:fldSimple');fld.set(qn('w:instr'),'PAGE');f._p.append(fld)
D.save('Project2_实验报告.docx')
print('saved',len(D.paragraphs),'paras',len(D.tables),'tables')
