# 工具脚本

## build-plugin.ps1

构建 2026.3 插件，并持久化构建序号。

```powershell
pwsh -File .\tools\build-plugin.ps1
```

交付新包时使用 `-NewDelivery`：补丁号 +1，构建序号仍按当前值 +1。

```powershell
pwsh -File .\tools\build-plugin.ps1 -NewDelivery
```

- 优先使用工作区根目录的 `caches/jdk-25`，其次 `jdk-25`，最后 `JAVA_HOME`。
- 使用 `caches/gradle` 作为 `GRADLE_USER_HOME`。
- wrapper 默认使用 Gradle 9.9.2 公共地址；公共地址不可达时，临时回退到 `reference_resources/gradle-9.9.2-bin.zip`，构建后恢复公共地址。
- 每次调用都会消耗一个构建序号，构建失败也消耗；新序号写回 `gradle.properties`。
- 产物：`build/generator-fabric-1.20.1.zip`，并复制到 `apps/MCreator20263/plugins` 与 2026.3 QA 归档目录。

## smoke-test.ps1

用 2026.3 的 headless GenHarness 重新生成工作区。

```powershell
pwsh -File .\tools\smoke-test.ps1 -Workspace ..\test-workspace\testmod
```

可选参数：

- `-PluginZip`：默认 `build/generator-fabric-1.20.1.zip`。
- `-MCreatorPath`：默认工作区根目录的 `apps/MCreator20263`。
- `-MCreatorVersion`：默认 `2026.3.48716`，用于覆盖测试 classpath 中旧的 EAP 版本清单。
- `-HarnessDir` / `-AppDir`：默认 `caches/_verify/harness-2026.3`、`caches/_verify/app-2026.3`。
- `-GradleCacheJson`：默认 `caches/_verify/gradle-cache.json`。

脚本用工作区 `caches/smoke/` 隔离插件目录和 MCreator 用户目录，不写入 `%USERPROFILE%\.mcreator`。

## 测试环境说明

插件 ZIP 是自包含的；`tools/` 只负责构建和验证。headless harness、MCreator app 类、1.20.1 mapped classpath 属于测试环境，不进入插件 ZIP，也不属于插件源码。
