# [大四上] 信号与系统 / Signals and Systems

南方科技大学大四上 **信号与系统（Signals and Systems）** 全课程完整归档仓库。包含两个课程项目（包络线索语音合成 Project 1、基于深度学习的调制识别 Project 2）、五次实验作业与代码、理论课作业与参考答案、考试公式表以及全部实验/理论课件。

> **English Overview**  
> Complete Year 4 Semester 1 **Signals and Systems** archive at SUSTech, covering two course projects (speech synthesis with envelope cues and deep-learning modulation classification), five lab assignments, lecture homework and solutions, exam formula sheets, and course slides.  
> **Note**: Commercial textbook PDFs and other groups' reference reports are excluded.

## 目录结构 / Repository Structure

```text
signals-and-systems/
├── projects/
│   ├── project1-envelope-speech/             # Project 1：包络线索语音合成与 STOI 评估
│   │   ├── docs/                             # 实验报告、任务书与滤波器预备材料
│   │   ├── matlab/                           # 完整 MATLAB 工程、音频与输出结果（开箱可跑）
│   │   └── references/                       # 课程参考文献与原理演示视频
│   └── project2-dl-modulation-classification/# Project 2：基于深度学习的调制识别
│       ├── docs/                             # 实验报告、汇报 PPT 与任务书
│       ├── src/                              # MATLAB 与 Python 实验/绘图/报告生成脚本
│       ├── matlab-helpers/                   # 官方辅助脚本与示例音频
│       ├── figures/                          # 波形频谱、流程图与 QA 检查图
│       └── references/                       # 参考文献论文
├── labs/
│   ├── docs/                                 # 实验报告格式说明
│   └── lab01/ ~ lab05/                       # 五次实验课代码、数据、图表与报告
├── homework/
│   ├── assignments/                          # 理论课作业题目
│   ├── solutions/                            # 理论课作业参考答案
│   └── formula-sheets/                       # 期中与期末考试公式表
└── slides/
    ├── lab-slides/                           # 实验课课件
    └── lecture-slides/                       # 理论课课件
```

## 项目运行说明 / Quick Start

- **Project 1**：在 MATLAB（需 Signal Processing Toolbox）中切换工作目录至 `projects/project1-envelope-speech/matlab/`，运行 `Project1_Main`（或单独运行 `Task1` ~ `Task4`、`Extension`）。原始相对目录结构已完整保留。
- **Project 2**：查看 `projects/project2-dl-modulation-classification/src/` 下的 `Task1_Task3.m` 与 `Extension_70_15_15.m`（需配合 `matlab-helpers/` 加入 MATLAB 路径）。

## 说明 / Notes

- 为避免版权与冗余问题，本仓库未包含商业出版教材 `Signals and Systems 2nd.pdf`、往届其他小组参考报告以及已解压的重复 `.zip` 压缩包。
- 所有目录与文件名均已规范化为英文路径。
