---
name: pivotDev
description: "从 PRD 文档出发，自动分析项目结构并生成前后端代码，包含单元测试和代码审查。Use when the user mentions PRD、需求文档、生成代码、前后端开发手册、执行 PRD、按需求生成代码、pivotDev、code review、单元测试。Triggers on: 根据 PRD 生成代码、执行这个 PRD、生成前后端开发手册、从需求文档生成代码、pivotDev、按需求文档开发、继续上次任务、code review、单元测试。"
---

# pivotDev

从 Markdown PRD 文档出发，自动检测技术栈，拆分 User Story，生成前后端开发手册，然后通过两个并行 Agent 同时生成前后端代码，由监测脚本持续监控并在失败时重试。

所有生成的文件统一保存到 `pivotDev/<PRD名称>/` 目录中。

---

## 核心流程

1. **扫描已有任务** — 扫描 `pivotDev/` 目录，检查每个子目录的 `progress.txt`，展示未完成的任务
2. **选择任务** — 询问用户继续上次任务还是开始新任务
3. **读取/定位 PRD** — 新任务则询问 PRD 文件路径；继续任务则读取已有 PRD 信息
4. **扫描项目结构** — 询问用户前端和后端项目文件夹名称，自动检测技术栈
5. **生成开发手册** — 结合 PRD 和项目结构生成前后端开发手册，跳过已完成的 Story
6. **确认执行** — 展示开发手册概要，询问用户是否执行
7. **并行生成代码** — 两个后台 Agent 同时生成前端和后端代码（含单元测试）
8. **单元测试** — 运行项目测试框架，验证生成的代码
9. **代码审查** — 对生成的代码进行质量审查
10. **监测重试** — 监测脚本持续监控生成和测试结果，失败则自动重试
11. **更新进度** — 测试和审查通过后更新 `progress.txt`，避免重复开发

---

## 输出目录结构

```
pivotDev/
├── <PRD名称>/
│   ├── prd-source.md                     # PRD 源文件副本
│   ├── <PRD名称>-前端开发手册.md
│   ├── <PRD名称>-后端开发手册.md
│   ├── progress.txt                      # 执行进度记录
│   ├── dev-progress.json                 # 开发进度跟踪（JSON格式）
│   ├── test-reports/                     # 测试报告
│   │   ├── frontend-test-report.md       # 前端测试报告
│   │   └── backend-test-report.md        # 后端测试报告
│   ├── code-review/                      # 代码审查报告
│   │   ├── frontend-review.md            # 前端审查报告
│   │   └── backend-review.md             # 后端审查报告
│   ├── logs/
│   │   ├── frontend.log                  # 前端生成日志
│   │   ├── backend.log                   # 后端生成日志
│   │   ├── test_frontend.log             # 前端测试日志
│   │   ├── test_backend.log              # 后端测试日志
│   │   ├── retry_frontend.log            # 前端重试日志
│   │   ├── retry_backend.log             # 后端重试日志
│   │   ├── monitor.log                   # 监测总日志
│   │   ├── done_frontend                 # 前端完成信号文件
│   │   └── done_backend                  # 后端完成信号文件
│   └── outputs/                          # 生成的代码暂存区
└── ...
```

---

## Step 1: 扫描已有任务

列出 `pivotDev/` 目录下所有子目录，逐个检查 `progress.txt`：

```bash
ls pivotDev/
```

对每个子目录，读取 `progress.txt`，解析已完成的 Story ID，展示：

> 发现以下项目：
> 1. `<PRD名称>` - 已完成: US-001, US-002 | 未完成: US-003, US-004
> 2. `<PRD名称2>` - 已完成: US-001 | 未完成: US-002, US-003
>
> 是否继续以上某个项目？还是开始新任务？

如果没有 `pivotDev/` 目录或没有子目录，直接进入新任务流程。

---

## Step 2: 选择任务

根据 Step 1 的结果询问用户：

**如果有未完成的任务：**
> 是否继续某个未完成的开发任务？输入项目编号选择，或输入"新任务"开始新的开发。

**如果没有已有任务：**
> 请输入 PRD 文件路径，开始新的开发任务。

---

## Step 3: 读取/定位 PRD

### 继续已有任务

如果用户选择继续已有任务：
- 读取 `pivotDev/<PRD名称>/prd-source.md` 获取 PRD 内容
- 读取 `pivotDev/<PRD名称>/progress.txt` 获取已完成和未完成的 Story
- 读取已有的开发手册，了解当前进度
- 跳过已完成的 Story，仅针对未完成的 Story 进行后续处理

### 开始新任务

如果用户选择新任务：
- 询问 PRD 文件路径
- 读取 PRD 文件，解析：
  - 枚举值定义
  - 状态值
  - 数据结构
- 从标题提取模块名，转换为 kebab-case 作为 `<PRD名称>`
- 将 PRD 文件副本保存到 `pivotDev/<PRD名称>/prd-source.md`

---

## Step 4: 初始化输出目录

```bash
mkdir -p "pivotDev/<PRD名称>/logs" "pivotDev/<PRD名称>/outputs"
```

创建或读取 `pivotDev/<PRD名称>/progress.txt`。

---

## Step 5: 扫描项目结构

询问用户前端和后端项目文件夹名称，自动检测技术栈：

**前端：** `package.json` 依赖 → React/Vue/Angular，配置文件 → Next.js/Nuxt/Vite，样式 → Tailwind/Less/Sass

**后端：** `pom.xml`/`build.gradle` → Spring Boot/MyBatis，`package.json` → Express/NestJS，`requirements.txt` → Flask/Django/FastAPI

---

## Step 6: 生成/更新开发手册

### PRD 拆分

拆分为 User Story，按依赖排序：数据库/模型 → 后端 API → 前端组件 → 页面集成。每个 Story 单一职责、可验证。

### 进度跟踪

**关键：对比 progress.txt 中的已完成 Story，仅针对未完成的 Story 生成开发手册内容。**

每个 Story 在开发手册中标注状态：
- `[已完成]` — progress.txt 中已有记录
- `[待开发]` — progress.txt 中无记录

如果用户是继续已有任务，开发手册中已完成的 Story 保留但标注为 `[已完成]`，仅详细展开 `[待开发]` 的 Story。

### 开发手册内容

**前端开发手册：** 技术栈和目录结构、文件列表（按 Story）、组件设计规范、API 调用规范、枚举/状态定义（与后端一致）、实现步骤

**后端开发手册：** 技术栈和目录结构、文件列表（按 Story）、数据库模型定义、API 接口设计、枚举/状态定义、实现步骤

**关键约束：前后端枚举值、状态码、数据结构必须完全一致。** 手册需包含专门的"枚举与状态定义"章节。

保存到 `pivotDev/<PRD名称>/`，命名：`<PRD名称>-前端开发手册.md`、`<PRD名称>-后端开发手册.md`

---

## Step 7: 确认执行

展示开发手册概要：

> 已生成以下文件到 `pivotDev/<PRD名称>/`：
> - `<PRD名称>-前端开发手册.md`
> - `<PRD名称>-后端开发手册.md`
>
> 包含 N 个 User Story，按优先级排序：
> 1. US-001: ... [已完成]
> 2. US-002: ... [已完成]
> 3. US-003: ... [待开发]
> 4. US-004: ... [待开发]
>
> 将执行以下 Story：US-003, US-004
> 是否开始执行？输入"是"或"执行"开始，也可以告诉我优先执行哪个 Story。

用户确认后进入 Step 8。

---

## Step 8: 并行生成代码

使用两个后台 Agent 同时生成代码，每个 Agent 需同时生成业务代码和对应的单元测试。

### 前端 Agent

```
Task: 按照 pivotDev/<PRD名称>/<PRD名称>-前端开发手册.md 生成代码和单元测试，仅实现标记为 [待开发] 的 Story
Project: <前端项目路径>
Log: pivotDev/<PRD名称>/logs/frontend.log
完成后创建信号文件: pivotDev/<PRD名称>/logs/done_frontend
```

### 后端 Agent

```
Task: 按照 pivotDev/<PRD名称>/<PRD名称>-后端开发手册.md 生成代码和单元测试，仅实现标记为 [待开发] 的 Story
Project: <后端项目路径>
Log: pivotDev/<PRD名称>/logs/backend.log
完成后创建信号文件: pivotDev/<PRD名称>/logs/done_backend
```

### 单元测试生成要求

每个 Agent 在生成业务代码的同时，为新增或修改的代码生成对应的单元测试：

**前端测试：** 组件渲染测试、交互逻辑测试、API 调用 mock 测试、边界条件测试
- 使用项目已有的测试框架（如 Jest、Vitest、Testing Library）
- 测试文件与业务代码放在同级目录或项目约定的测试目录

**后端测试：** 接口测试、业务逻辑测试、数据库操作测试、异常处理测试
- 使用项目已有的测试框架（如 JUnit、Spring Test、pytest、supertest）
- 测试文件与业务代码放在同级目录或项目约定的测试目录

---

## Step 9: 运行单元测试

代码生成完成后，运行项目的测试框架，执行所有测试（包括新生成的和已有的）。

### 前端测试

检测项目使用的测试框架，执行对应命令：

```bash
# Jest/Vitest
npm test -- --coverage --reporters=default 2>&1 | tee "pivotDev/<PRD名称>/logs/test_frontend.log"

# 或根据项目实际配置
```

生成测试报告到 `pivotDev/<PRD名称>/test-reports/frontend-test-report.md`。

### 后端测试

```bash
# Java (Maven)
mvn test -DtestReportDirectory="pivotDev/<PRD名称>/test-reports" 2>&1 | tee "pivotDev/<PRD名称>/logs/test_backend.log"

# Java (Gradle)
gradle test 2>&1 | tee "pivotDev/<PRD名称>/logs/test_backend.log"

# Node.js (Express/NestJS)
npm test -- --coverage 2>&1 | tee "pivotDev/<PRD名称>/logs/test_backend.log"

# Python (pytest)
pytest --cov --junit-xml="pivotDev/<PRD名称>/test-reports/backend-test.xml" 2>&1 | tee "pivotDev/<PRD名称>/logs/test_backend.log"
```

生成测试报告到 `pivotDev/<PRD名称>/test-reports/backend-test-report.md`。

### 测试判定

- 所有测试通过 → 进入 Step 10
- 有测试失败 → 记录失败用例，通知对应 Agent 修复代码后重新测试，持续重试直到通过

---

## Step 10: 代码审查

单元测试全部通过后，对生成的代码进行自动化代码审查。

### 前端代码审查

审查项包括：
- 代码规范：命名规范、缩进、行长度、未使用的变量/导入
- 组件质量：单一职责、props 类型定义、状态管理
- 安全性：XSS 防护、敏感信息泄露
- 性能：不必要的重渲染、内存泄漏、未清理的副作用
- 类型安全：TypeScript 类型完整性（如适用）
- 枚举和状态值是否与后端开发手册中定义的一致

生成审查报告到 `pivotDev/<PRD名称>/code-review/frontend-review.md`。

### 后端代码审查

审查项包括：
- 代码规范：命名规范、缩进、代码格式
- 架构质量：分层是否清晰、循环依赖、过度耦合
- 安全性：SQL 注入、参数校验、权限控制、敏感数据保护
- 性能：N+1 查询、缺失索引、不必要的全表扫描、缓存使用
- 异常处理：异常捕获是否合理、错误信息是否暴露内部细节
- 枚举和状态值是否与前端开发手册中定义的一致
- 数据库操作：事务管理、连接池使用

生成审查报告到 `pivotDev/<PRD名称>/code-review/backend-review.md`。

### 审查结果处理

- 严重问题（安全漏洞、编译/类型错误） → 必须修复后重新测试和审查
- 建议问题（命名优化、代码简化） → 自动修复或记录到进度供后续改进
- 通过所有审查 → 进入 Step 11

---

## Step 11: 监测与重试

启动监测脚本，持续监控代码生成、测试和审查的状态，发现错误自动重试直到成功。

监测脚本位于 skill 的 `scripts/` 目录中，根据平台选择：

### macOS/Linux

```bash
bash "<skill-dir>/scripts/monitor.sh" \
  "pivotDev/<PRD名称>/logs/frontend.log" \
  "pivotDev/<PRD名称>/logs/backend.log" \
  "pivotDev/<PRD名称>"
```

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File "<skill-dir>/scripts/monitor.ps1" \
  -FrontendLog "pivotDev\<PRD名称>\logs\frontend.log" \
  -BackendLog "pivotDev\<PRD名称>\logs\backend.log" \
  -PivotDevDir "pivotDev\<PRD名称>"
```

### 监测脚本行为

- **输入参数：** 前端日志路径、后端日志路径、pivotDev 输出目录
- **检测周期：** 每 5 秒检查一次日志文件
- **错误判定：** 日志中出现 `error`、`fail`、`exception`、`crash` 等关键字视为失败
- **重试机制：** 失败时创建 `logs/retry_signal_*` 信号文件，通知 orchestrator 重试对应任务；持续监测直到成功
- **完成判定：** 检测到 `logs/done_*` 信号文件表示该任务完成
- **输出结果：** 重试记录写入 `logs/retry_*.log`，最终状态写入 `logs/monitor.log`

---

## Step 12: 更新执行记录

代码生成、测试和审查全部成功后，更新 `pivotDev/<PRD名称>/progress.txt`：

```
## [Date/Time] - [Story ID] - [前端/后端]
- What was implemented
- Files changed
- Test results: [passed/failed count]
- Code review: [passed/issues found]
- **Learnings for future iterations:**
  - Patterns discovered
  - Gotchas encountered
---
```

可复用模式更新到文件顶部的 `## Codebase Patterns` 章节。

同时更新开发手册和 `dev-progress.json` 中对应 Story 的状态为 `[已完成]`，确保下次继续任务时不会重复开发。

---
