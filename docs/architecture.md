# habit_fire — 架构与编码规范（国土地图）

> 本文档是项目的「国土地图」。新增功能、改目录、引依赖前请先对照这里。  
> 代码注释解释「这个文件做什么」；本文档解释「整体怎么组织、为什么这样组织」。  
> Cursor 强制摘要见 `.cursor/rules/architecture.mdc`（`alwaysApply: true`）。

---

## 1. 产品一句话

**habit_fire** 是 Upwork 作品集「门票」小 App：Email/密码登录后，习惯列表存在 Firestore；换设备同一账号还能看见。可录屏证明 **Riverpod + Firebase Auth + Firestore**。

| 能力 | Feature | 说明 |
|------|---------|------|
| 认证 | `auth` | Email/密码注册、登录、登出；`authState` 门闩 |
| 习惯 | `habits` | `users/{uid}/habits/{id}` CRUD：加、列表、勾完成、删 |

### 1.1 作品集分工

| 项目 | 角色 |
|------|------|
| **ideaLink** | 复杂本地产品 / 架构（local-first、分层、回收站、连接图、备份） |
| **habit_fire（本项目）** | Riverpod + Firebase Auth / Firestore |
| **tianQi** | REST 配菜；冻结构，不扩 |

本项目是假客户 Habit Tracker，**不是**第二款完美产品；范围冻结后只改包装 / 修 bug。

### 1.2 技术栈（已锁定）

| 层 | 选择 |
|----|------|
| 框架 | Flutter（stable）+ Dart |
| 状态 / DI | `flutter_riverpod`（Providers 即组装；不用 get_it） |
| 后端 | Firebase Auth（Email/密码）+ Cloud Firestore |
| 配置 | FlutterFire：`firebase_core` + 生成的 `firebase_options.dart` |
| 导航 | 无 go_router：`authState` 门闩切换登录页 / Home |
| 序列化 | Habit 手写 `fromMap` / `toMap`（不上 freezed / json_serializable） |
| UI 文案 | 英文（Upwork 录屏）；代码注释中文；本文档中文；README 英文 |

---

## 2. 目录结构

```
habit_fire/
├── docs/
│   └── architecture.md          # 本文件（国土地图）
├── .cursor/rules/
│   └── architecture.mdc         # AI 强制摘要 → 指向本文件
└── lib/
    ├── main.dart                # 唯一进程入口：Firebase 初始化 → ProviderScope → runApp
    ├── app.dart                 # MaterialApp + auth 门闩（未登录 → 登录页；已登录 → Home）
    ├── firebase_options.dart    # FlutterFire 生成；勿手改机密
    ├── features/
    │   ├── auth/
    │   │   ├── data/            # FirebaseAuth 薄封装（可选）
    │   │   └── presentation/    # LoginPage + auth providers
    │   └── habits/
    │       ├── domain/          # Habit 实体 + 仓库接口（无 usecase 目录）
    │       ├── data/            # Firestore 实现
    │       └── presentation/    # Home + habits StreamProvider / 写操作
    └── shared/
        └── widgets/             # loading / error 等跨 feature UI
```

**刻意无**：`core/`、完整 usecase 层、完整 Clean、`app/di`（get_it）。  
Upwork 小单看的是会不会 Auth + 听集合，不是 usecase 文件夹齐不齐。

---

## 3. 分层与依赖方向

```
presentation → domain ← data
       ↓
     shared
       ↑
  app.dart / main（组装：可依赖 presentation / data 以接线）
```

| 层 | 职责 | 禁止 |
|----|------|------|
| `domain` | 纯 Dart：实体、仓库接口 | Flutter / Firebase / Riverpod |
| `data` | Firebase 实现仓库接口 | 依赖 presentation；写 UI |
| `presentation` | 页面、Riverpod providers | 直接碰 Firestore SDK；`new` 具体仓库实现（经 provider 注入） |
| `shared` | 真正跨 feature 的轻量 UI | import `features/*`；堆业务逻辑 |
| `app.dart` / `main` | 壳与组装 | 塞业务规则 |

**Feature 边界：**

- feature 之间禁止互扒内部实现（如 `habits` 不得 import `auth/data`）。
- 跨 feature 只经公开 provider 或 auth 门闩（`app.dart` 根据 `authState` 切换根页面）。
- `shared` 不得反向依赖任何 feature。

### 3.1 auth 公开面

| 公开面 | 约定 |
|--------|------|
| `authStateProvider` | `StreamProvider` / 等价物，暴露当前 `User?` |
| 登录 / 注册 / 登出 | presentation 内 notifier 或 repository 方法；错误映射为可见文案 |
| `LoginPage` | 未登录根页面 |

### 3.2 habits 公开面

| 公开面 | 约定 |
|--------|------|
| `Habit` | `domain`：至少 `id`、`title`、`done`、`createdAt` |
| `HabitsRepository` | `watchAll(uid)`、`add`、`setDone`、`delete`（命名可微调，语义不变） |
| habits `StreamProvider` | 跟随当前 uid；uid 为空时不挂监听 / 返回空 |
| `HomePage` | 已登录根页面：列表 + 加 / 勾 / 删 |

### 3.3 Firestore 与 Rules

- 路径：`users/{uid}/habits/{id}`
- 字段最少：`title`（string）、`done`（bool）、`createdAt`（timestamp）
- Rules：**只能读写自己的 uid 路径**（`request.auth != null && request.auth.uid == userId`）
- 禁止提交 service account 私钥；demo 用 Spark 即可

---

## 4. Riverpod 约定

1. **根**：`main` 包 `ProviderScope`；`app.dart` 用 `authStateProvider` 做门闩。
2. **authState**：听 `FirebaseAuth.authStateChanges()`（可经 auth `data` 薄封装）。
3. **habits 流**：`StreamProvider`（或 `StreamProvider.family`）依赖当前 uid；**uid 变化或登出必须切流**，不得继续挂旧用户的 snapshot。
4. **写操作**：add / toggle / delete 经仓库；成功靠流刷新列表；失败在 UI 给可见反馈。
5. **Providers 即 DI**：在 presentation（或紧邻的 providers 文件）绑定 `HabitsRepository` 实现；不用 get_it。
6. **错误**：错密码、断网、权限（Rules）必须有可见反馈（SnackBar / 页内 error，经 `shared` 亦可）。

---

## 5. 命名与注释约定

| 类别 | 约定 |
|------|------|
| 文件 | `snake_case.dart` |
| 类 / 枚举 | `PascalCase` |
| 成员 / 变量 | `camelCase`；私有 `_` 前缀 |
| 仓库 | `HabitsRepository` / `HabitsRepositoryImpl`（或等价） |
| 页面 | `LoginPage`、`HomePage` |
| Provider | `authStateProvider`、`habitsProvider` 等，后缀 `Provider` |
| 注释语言 | 中文优先；文件顶 `///` 说明职责 |
| 公开 API | 写「做什么 / 为何」；避免复述代码 |
| TODO | `// TODO(owner): …` |

UI 用户可见字符串用**英文**。

---

## 6. 新增功能流程

1. **对照国土地图**：是否已有 feature 能承载？是否越界（见 §8）？
2. **落点**：新代码进对应 `features/<name>/{domain,data,presentation}`；跨 feature UI 才进 `shared`。
3. **接线**：补 provider；若新根页面，更新 `app.dart` 门闩或导航约定。
4. **反馈**：加载 / 空态 / 错误（含网络与权限）在 UI 可见。
5. **更新能力表**：改本文件 §1 能力表（若新增能力）。
6. **`flutter analyze`**：无告警再收工。

CRUD 极薄：**不**为每个操作新建 usecase 文件。

---

## 7. 刻意不做

- 社交登录、手机号、复杂统计、社交、付费
- 离线优先 / 同步冲突引擎
- 上架商店、完整 i18n、花活 CI
- 在 ideaLink 里「顺便上 Riverpod / Firebase」
- 云笔记 / Keep 克隆 / 连接图谱（范围会爆）
- 完整 Clean（usecase 目录齐套）、`core/` 基础设施层、go_router、Bloc、本地 DB
- Day 6 加推送 / Deep Link / 支付
- 等学完所有 Firebase 再动手（Auth + 一个集合即可开打）

范围冻结后：**只改包装 / 修 bug，不改产品范围。**

---

## 8. 越界改框架流程（硬门禁）

若需求会**修改或突破**下列任一边界，**先停下来**：

- 目录结构（`features` / `shared` / 层划分）或新增未规划 feature
- 依赖方向（含 domain 引入 Flutter/Firebase/Riverpod）
- 引入未锁定技术栈（go_router、Bloc、get_it、freezed、本地 DB、推送等）
- 改命名 / 注释约定，或扩大「刻意不做」中的范围

**顺序（必须）：**

1. **说明冲突**：指出与本文件哪几条冲突  
2. **询问用户**：是否同意改框架  
3. 用户明确同意后：**先改** `docs/architecture.md`（本文件）  
4. **再看** `.cursor/rules/architecture.mdc` 摘要是否要同步  
5. **最后**才改代码  

未获明确同意前：不改框架、不改代码。
