# CVAT on MacBook Pro M1 Pro (ARM64): Reproducible Setup Guide

## 1) Goal / 目标

### 中文
本仓库包含针对 MacBook Pro M1 Pro (ARM64) 的 CVAT + Serverless (Nuclio) 兼容性修复。  
目标是让任何没有上下文的开发者，按本文步骤完成：
- CVAT 正常启动
- SAM / TransT / IOG 等 Lambda 模型可部署并可用
- 常见 ARM64 构建与运行问题可复现并规避

### English
This repository includes CVAT + Serverless (Nuclio) compatibility fixes for MacBook Pro M1 Pro (ARM64).  
The goal is to let anyone, with zero prior context, reproduce an environment where:
- CVAT starts correctly
- SAM / TransT / IOG lambda models can be deployed and used
- common ARM64 build/runtime issues are handled

---

## 2) Tested Environment / 已验证环境

### 中文
- Hardware: MacBook Pro M1 Pro (ARM64)
- OS: macOS (Darwin arm64)
- Docker Desktop: 已安装并可运行
- Git + Bash + Python3
- Nuclio CLI: nuctl `1.15.19` (推荐与 dashboard 对齐)

### English
- Hardware: MacBook Pro M1 Pro (ARM64)
- OS: macOS (Darwin arm64)
- Docker Desktop installed and running
- Git + Bash + Python3
- Nuclio CLI: nuctl `1.15.19` (recommended to match dashboard)

---

## 3) Repository Changes Included / 本仓库包含的关键改动

### 中文
以下改动已在代码中实现：
- `components/serverless/docker-compose.serverless.yml`  
  - Nuclio 镜像改为可配置版本与架构：`NUCLIO_VERSION` + `NUCLIO_ARCH`
- `serverless/deploy_cpu.sh`, `serverless/deploy_gpu.sh`  
  - 修复 macOS 不兼容写法（`realpath --relative-to` / `globstar`）
  - 增强重复执行稳定性（项目重复创建时不失败）
- `cvat/apps/lambda_manager/views.py`  
  - 增加对缺失 metadata/annotations 的健壮处理，避免 500
- `serverless/pytorch/facebookresearch/sam/nuclio/*`  
  - 默认改为 `vit_b` 权重，降低 ARM 机器压力
  - 增加 `msgpack` 预下载，规避 Nuclio builder 离线依赖问题
- `serverless/pytorch/dschoerk/transt/nuclio/function.yaml`  
  - 更新 ARM 可用依赖
  - 修复 torchvision 兼容问题
  - 预下载 resnet50 权重，减少首次调用超时
  - 提升 `eventTimeout` 至 `180s`
- `serverless/pytorch/shiyinzhang/iog/nuclio/function.yaml`  
  - 增加 `msgpack` 预下载兼容处理
- `cvat-ui/src/utils/opencv-wrapper/annotations-actions/tracker-mil.ts`  
  - 提供更清晰错误提示
- `cvat-ui/src/components/annotation-page/standard-workspace/controls-side-bar/tools-control.tsx`  
  - 新增 `Auto track to frame` 小功能（自动逐帧推进）
- 新增脚本：`start.sh`, `stop.sh`

### English
The following fixes are included:
- `components/serverless/docker-compose.serverless.yml`  
  - Nuclio image made configurable via `NUCLIO_VERSION` + `NUCLIO_ARCH`
- `serverless/deploy_cpu.sh`, `serverless/deploy_gpu.sh`  
  - macOS compatibility fixes (`realpath --relative-to` / `globstar`)
  - idempotent behavior for repeated runs
- `cvat/apps/lambda_manager/views.py`  
  - robust handling for missing metadata/annotations to avoid 500s
- `serverless/pytorch/facebookresearch/sam/nuclio/*`  
  - switched to `vit_b` checkpoint for lower ARM resource pressure
  - `msgpack` wheel pre-download workaround for Nuclio builder
- `serverless/pytorch/dschoerk/transt/nuclio/function.yaml`  
  - ARM-compatible dependency updates
  - torchvision compatibility patch
  - pre-download of resnet50 weights to reduce cold-start timeout
  - increased `eventTimeout` to `180s`
- `serverless/pytorch/shiyinzhang/iog/nuclio/function.yaml`  
  - `msgpack` pre-download workaround
- `cvat-ui/src/utils/opencv-wrapper/annotations-actions/tracker-mil.ts`  
  - clearer error messages
- `cvat-ui/src/components/annotation-page/standard-workspace/controls-side-bar/tools-control.tsx`  
  - added `Auto track to frame` UX feature
- New helper scripts: `start.sh`, `stop.sh`

---

## 4) Prerequisites / 前置条件

### 中文
1. Docker Desktop 启动成功（`docker ps` 可执行）
2. 清理不可用 registry mirrors（若你之前配置过镜像加速）
   - 文件通常在 `~/.docker/daemon.json`
   - 删除不可达镜像地址后重启 Docker Desktop
3. 在仓库根目录执行所有命令

### English
1. Docker Desktop must be running (`docker ps` works)
2. Remove broken registry mirrors (if configured)
   - usually in `~/.docker/daemon.json`
   - restart Docker Desktop after cleanup
3. Run all commands from repository root

---

## 5) Install nuctl (ARM64) / 安装 nuctl (ARM64)

### 中文
```bash
curl -L "https://github.com/nuclio/nuclio/releases/download/1.15.19/nuctl-1.15.19-darwin-arm64" -o nuctl
chmod +x nuctl
./nuctl version
```

### English
```bash
curl -L "https://github.com/nuclio/nuclio/releases/download/1.15.19/nuctl-1.15.19-darwin-arm64" -o nuctl
chmod +x nuctl
./nuctl version
```

---

## 6) Start / Stop CVAT + Serverless / 启停命令

### 中文
启动：
```bash
./start.sh
```

停止：
```bash
./stop.sh
```

### English
Start:
```bash
./start.sh
```

Stop:
```bash
./stop.sh
```

---

## 7) Deploy Lambda Functions / 部署 Lambda 模型

### 中文
部署 SAM:
```bash
PATH="$PWD:$PATH" ./serverless/deploy_cpu.sh serverless/pytorch/facebookresearch/sam/nuclio
```

部署 TransT:
```bash
PATH="$PWD:$PATH" ./serverless/deploy_cpu.sh serverless/pytorch/dschoerk/transt/nuclio
```

部署 IOG:
```bash
PATH="$PWD:$PATH" ./serverless/deploy_cpu.sh serverless/pytorch/shiyinzhang/iog/nuclio
```

查看状态：
```bash
PATH="$PWD:$PATH" ./nuctl get function --platform local -o wide
```
目标是以上函数 `STATE=ready`。

### English
Deploy SAM:
```bash
PATH="$PWD:$PATH" ./serverless/deploy_cpu.sh serverless/pytorch/facebookresearch/sam/nuclio
```

Deploy TransT:
```bash
PATH="$PWD:$PATH" ./serverless/deploy_cpu.sh serverless/pytorch/dschoerk/transt/nuclio
```

Deploy IOG:
```bash
PATH="$PWD:$PATH" ./serverless/deploy_cpu.sh serverless/pytorch/shiyinzhang/iog/nuclio
```

Check status:
```bash
PATH="$PWD:$PATH" ./nuctl get function --platform local -o wide
```
Expected: all target functions are `STATE=ready`.

---

## 8) Build Frontend with New Tracking UX / 构建包含自动追踪按钮的前端

### 中文
如果你修改了 UI（例如 `Auto track to frame`），使用以下命令重建：
```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml -f components/serverless/docker-compose.serverless.yml build cvat_ui
docker compose -f docker-compose.yml -f docker-compose.dev.yml -f components/serverless/docker-compose.serverless.yml up -d cvat_ui
```
然后浏览器强刷：`Cmd+Shift+R`。

### English
If UI code changed (e.g. `Auto track to frame`), rebuild UI:
```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml -f components/serverless/docker-compose.serverless.yml build cvat_ui
docker compose -f docker-compose.yml -f docker-compose.dev.yml -f components/serverless/docker-compose.serverless.yml up -d cvat_ui
```
Then force-refresh browser: `Cmd+Shift+R`.

---

## 9) Functional Verification / 功能验收

### 中文
1. 在 CVAT 模型列表中可见：
   - Segment Anything (SAM)
   - TransT
   - IOG
2. 追踪流程验证：
   - 先点击 `Track` 给目标框启用追踪
   - 再点击 `Auto track` 自动推进到目标帧
3. 若 TransT 首次慢：
   - 已通过预下载权重和 `eventTimeout=180s` 缓解

### English
1. In model tools, ensure:
   - Segment Anything (SAM)
   - TransT
   - IOG
2. Tracking flow:
   - click `Track` first to mark object trackable
   - then use `Auto track` to run to target frame
3. If first TransT run is slow:
   - mitigated by preloaded weights and `eventTimeout=180s`

---

## 10) Common Issues / 常见问题

### 中文
- `500 Server Error` on tracker init  
  通常是函数容器内部错误或超时。检查：
  ```bash
  docker logs --tail 200 nuclio-nuclio-pth-dschoerk-transt
  ```
- `msgpack` not found during build  
  本仓库已在函数构建阶段预下载 `msgpack`，请确认使用了本仓库版本。
- UI 看不到新按钮  
  需要按第 8 节重建 `cvat_ui`，并强刷浏览器。

### English
- `500 Server Error` during tracker init  
  Usually function runtime error or timeout. Check:
  ```bash
  docker logs --tail 200 nuclio-nuclio-pth-dschoerk-transt
  ```
- `msgpack` not found during function build  
  This repo includes pre-download workaround; ensure you are using this version.
- New UI button not visible  
  Rebuild `cvat_ui` (Section 8) and force-refresh browser.

---

## 11) Notes / 说明

### 中文
- 本方案聚焦 M1 Pro ARM64 的可用性和稳定性。
- `TrackerMIL` 本身是 OpenCV 前端工具，能力与 Serverless TransT 不同。
- 若要做“原生 ellipse tracker”，建议后续单独实现 ellipse-aware tracker Lambda。

### English
- This setup focuses on practical ARM64 stability for M1 Pro.
- `TrackerMIL` is a frontend OpenCV tool and differs from serverless TransT.
- A native ellipse-aware tracker should be implemented as a dedicated lambda in future work.
