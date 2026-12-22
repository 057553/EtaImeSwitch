# EtaImeSwitch

一个很小的 LSPosed 模块：把「微信输入法」和「幽默输入法（Fcitx5 for Android）」的长按换输入法行为，改成直接切换到对方。

平时两个输入法各有一套换输入法的交互：微信输入法长按中/英键会弹自己的「英文 / 双拼 / 设置」快捷菜单，幽默输入法长按地球键会弹自己的输入法选择对话框。装了本模块后，两边都是长按一下直接切到另一个输入法，不弹任何菜单。

## 效果

| 操作 | 原行为 | 装模块后 |
| --- | --- | --- |
| 微信输入法：长按中/英键 | 弹出「英文 / 双拼 / 设置」菜单 | 直接切到幽默输入法 |
| 幽默输入法：长按中/英/地球键 | 弹出输入法选择对话框 | 直接切到微信输入法 |
| 幽默输入法：空格长按设为「选输入法」时 | 同上 | 同上 |

两个方向都验证过，切换后默认输入法立即互换，不弹原生菜单。

## 环境要求

- Android + LSPosed（本模块在 LSPosed 2.2.1 (7912)、Android 17 / HyperOS 上验证）
- 系统里**同时启用**下面两个输入法，否则「切到下一个输入法」会切到别处或没有反应
- 已测试版本：
  - 微信输入法 `com.tencent.wetype` 4.0.2（versionCode 60201）
  - 幽默输入法 `io.github.sraw.youmo` 0.7.3（versionCode 6152）

> 本模块依赖被 hook 应用的**混淆类名**，上述两个应用升级后类名/方法名可能变化，届时需要重新定位 hook 点（见下文「工作原理」）。失效时的表现是长按后仍是原生行为，不会崩溃。

## 安装

直接下载：[EtaImeSwitch-v1.0.0.apk](https://github.com/057553/EtaImeSwitch/releases/latest/download/EtaImeSwitch-v1.0.0.apk)（版本说明见 [Releases](https://github.com/057553/EtaImeSwitch/releases)）

1. 安装 `EtaImeSwitch.apk`
2. 在 LSPosed 里启用模块，作用域勾选：`com.tencent.wetype`、`io.github.sraw.youmo`
3. 强制停止两个输入法（或在 LSPosed 里重启这两个应用），让模块注入新进程
4. 打开任意输入框，长按中/英键验证

作用域只在 LSPosed 里改的话，个别情况下需要重启手机才生效。

> Release 里的 APK 用发布专用签名，和自己 `./build.sh` 构建出来的包签名不同，两者不能互相覆盖安装，切换前需先卸载。

## 构建

仓库是 apktool 工程（smali 源码），不依赖 Gradle / Android SDK。需要 `apktool`、`apksigner`、`keytool`（JDK）。

```sh
./build.sh
```

产物：`dist/EtaImeSwitch.apk`。

首次构建会自动生成 `keystore.jks`（密码 `etaimeswitch`）；已有自己的签名配置时可以这样覆盖：

```sh
KS=/path/to/my.jks KS_ALIAS=mykey KS_PASS=xxx KEY_PASS=xxx ./build.sh
```

## 工作原理

模块只有三个 hook。

**1. 拿输入法实例（两个进程通用）**

hook 框架类 `android.inputmethodservice.InputMethodService#onCreate`，把 `thisObject` 存到静态字段 `imeService`。

之所以不 hook 各输入法自己的 `Service.onCreate`：模块注入和类加载有时晚于服务创建，会漏掉实例，导致切换静默失败。框架类在 `handleLoadPackage` 里同步挂上，早于任何服务创建。

**2. 微信输入法侧**

hook `com.tencent.wetype.plugin.hld.utils.u0#g(com.tencent.wetype.plugin.hld.keyboard.selfdraw.j)`，也就是长按中/英键时生成快捷切换菜单的方法：

- 清空返回值（`Collections.emptyList()`），菜单不弹
- 调 `switchToNextInputMethod(false)` 切到下一个输入法

**3. 幽默输入法侧**

幽默输入法（Fcitx5 系）所有按键动作都汇聚到 `KeyActionListener#onKeyAction(KeyAction, Source)`，混淆后的实现类是 `org.fcitx.fcitx5.android.input.keyboard.KeyboardWindow$$ExternalSyntheticLambda8`。长按地球键、或空格长按设为「选输入法」时，发出的动作都是 `KeyAction$ShowInputMethodPickerAction`。

hook `onKeyAction`：判断 `args[0]` 的类名是否包含 `ShowInputMethodPickerAction`，命中就 `setResult(null)` 吞掉动作（不弹幽默自己的选择对话框）并切到下一个输入法。

**公共部分**：800ms 防抖（`lastSwitch`），避免长按触发多次；所有 hook 都在 try/catch 里，异常只记日志不抛给宿主。

### 两个 smali 坑（二次开发时值得注意）

1. `if-nez` 是「值 ≠ 0 就跳转」，不是「为空就跳转」。判空要写 `if-eqz v0, :ret`。写反的后果是整段逻辑每次都直接返回，表现为「模块装上了但长按完全没反应」。
2. 模块自己的 ClassLoader 解析不到被 hook 应用的类，`instance-of Lorg/fcitx/.../KeyAction$ShowInputMethodPickerAction` 会抛 `NoClassDefFoundError`，被 catch 吞掉后同样静默失效。跨应用判断类型用类名字符串比较（`getClass().getName().contains(...)`）。框架类（如 `InputMethodService`）在 boot classpath，可以正常 `instance-of`。

### 排错

模块日志走 `XposedBridge.log`，落在 LSPosed 日志里（`/data/adb/lspd/log/modules_*.log`），关键字 `io.github.eta.imeswitch`。正常时能看到：

```
common hook installed
service hooked: com.tencent.wetype.plugin.hld.WxHldService
switchIme result=true
```

`switchIme result=false` 通常说明「可切换的输入法只有一个」——检查两个输入法是否都在系统里启用。

## 已知限制

- 「切到下一个」用的是系统 `switchToNextInputMethod`，所以系统里启用第三个输入法时会按系统顺序轮换，不一定直接到目标输入法。
- 依赖混淆名，应用升级后可能失效（不崩溃，只是退回原行为）。
- 只处理「长按换输入法」这一条路径，其它手势不受影响。

## License

MIT
