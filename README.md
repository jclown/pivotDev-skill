# pivotDev

一个从 PRD（产品需求文档）出发，自动生成前后端代码的 Claude Code 技能（Skill）。

## 功能

- **需求分析** — 读取 Markdown PRD 文件，自动拆分为独立可验证的 User Story
- **技术栈检测** — 自动识别前端（React/Vue/Angular/Next.js 等）和后端（Spring Boot/Express/FastAPI 等）技术栈
- **开发手册生成** — 生成前后端开发手册，确保枚举值、状态码、数据结构一致
- **并行代码生成** — 两个后台 Agent 同时生成前端和后端代码及单元测试
- **自动测试** — 运行项目测试框架验证生成的代码
- **代码审查** — 对生成代码进行自动化质量审查（安全性、性能、规范等）
- **监测重试** — 持续监控生成和测试过程，失败自动重试

## 项目结构

```
pivotDev-skill/
├── SKILL.md          # 技能定义文件（核心）
└── scripts/
    ├── monitor.sh    # Linux/macOS 监测重试脚本
    └── monitor.ps1   # Windows 监测重试脚本
```

## 输出目录

执行后生成的文件保存在 `pivotDev/<PRD名称>/` 目录：

```
pivotDev/<PRD名称>/
├── prd-source.md                           # PRD 源文件副本
├── <PRD名称>-前端开发手册.md
├── <PRD名称>-后端开发手册.md
├── progress.txt                            # 执行进度记录
├── dev-progress.json                       # 开发进度跟踪（JSON）
├── test-reports/                           # 测试报告
├── code-review/                            # 代码审查报告
├── logs/                                   # 运行日志
└── outputs/                                # 生成的代码暂存区
```

## 工作流程

| 步骤 | 说明 |
|------|------|
| 1. 扫描已有任务 | 检查 `pivotDev/` 目录中未完成的进度 |
| 2. 选择任务 | 继续已有任务或开始新任务 |
| 3. 读取 PRD | 解析需求文档中的数据结构、枚举值、状态 |
| 4. 初始化目录 | 创建输出目录结构 |
| 5. 扫描项目结构 | 检测前后端技术栈 |
| 6. 生成开发手册 | 按 User Story 拆分，生成前后端开发手册 |
| 7. 确认执行 | 展示概要，用户确认后开始 |
| 8. 并行生成代码 | 前后端 Agent 同时生成代码 + 单元测试 |
| 9. 运行单元测试 | 验证生成的代码 |
| 10. 代码审查 | 安全性、性能、规范审查 |
| 11. 监测与重试 | 失败自动重试直至成功 |
| 12. 更新执行记录 | 记录进度和经验模式 |

![工作流程](img/Snipaste_2026-05-25_10-02-44.png)

![执行效果](img/Snipaste_2026-05-25_10-03-26.png)

## 安装

### 方式一：通过 GitHub 安装

直接从 GitHub 安装技能：

```bash
npx skills add jclown/pivotDev-skill
```

### 方式二：手动拷贝

将 `pivotDev-skill/` 目录拷贝到项目的 `.claude/skills/` 目录：

```bash
cp -r pivotDev-skill .claude/skills/
```

## 使用方式

在 Claude Code 对话中触发：

```
/pivotDev
```

或直接在对话中描述需求，如：

- "根据 PRD 生成代码"
- "执行这个 PRD"
- "按需求文档开发"

## 技术特性

- **跨平台** — 支持 Windows（PowerShell）、Linux/macOS（Bash）监测脚本
- **增量开发** — 通过 `progress.txt` 记录进度，支持断点续做
- **一致性保证** — 前后端枚举值、状态码、数据结构强制一致
- **质量闭环** — 代码生成 → 测试 → 审查 → 修复 → 通过的完整流程
