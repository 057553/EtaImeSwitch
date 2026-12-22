.class public Lio/github/eta/imeswitch/ImeSwitchHook;
.super Ljava/lang/Object;
.implements Lde/robv/android/xposed/IXposedHookLoadPackage;


# static fields
.field public static volatile imeService:Landroid/inputmethodservice/InputMethodService;

.field public static lastSwitch:J

.field public static lastDownTime:J

.field public static lastDownId:Ljava/lang/Object;

.field public static volatile started:Z


# direct methods
.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static log(Ljava/lang/String;)V
    .registers 3
    const-string v0, "EtaImeSwitch"
    invoke-static {v0, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_start_0
    invoke-static {p0}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0
    :catchall_0
    return-void
.end method

.method public static switchIme()V
    .registers 6
    :try_start_0
    sget-object v0, Lio/github/eta/imeswitch/ImeSwitchHook;->imeService:Landroid/inputmethodservice/InputMethodService;
    if-nez v0, :L0
    const-string v1, "switchIme: imeService is NULL"
    invoke-static {v1}, Lio/github/eta/imeswitch/ImeSwitchHook;->log(Ljava/lang/String;)V
    return-void
    :L0
    const/4 v1, 0x0
    invoke-virtual {v0, v1}, Landroid/inputmethodservice/InputMethodService;->switchToNextInputMethod(Z)Z
    move-result v2
    new-instance v3, Ljava/lang/StringBuilder;
    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V
    const-string v4, "switchIme result="
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;
    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v3
    invoke-static {v3}, Lio/github/eta/imeswitch/ImeSwitchHook;->log(Ljava/lang/String;)V
    return-void
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0
    :catchall_0
    move-exception v0
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "switchIme ERR: "
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/Throwable;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lio/github/eta/imeswitch/ImeSwitchHook;->log(Ljava/lang/String;)V
    return-void
.end method

# 框架级钩子：InputMethodService.onCreate -> 在任意输入法进程里都拿到服务实例
.method public static installCommon(Ljava/lang/ClassLoader;)V
    .registers 6
    .param p0, "cl"    # Ljava/lang/ClassLoader;
    :try_start_0
    const-string v0, "android.inputmethodservice.InputMethodService"
    const-string v2, "onCreate"
    const/4 v3, 0x1
    new-array v3, v3, [Ljava/lang/Object;
    const/4 v4, 0x0
    new-instance v1, Lio/github/eta/imeswitch/ImeSwitchHook$1;
    invoke-direct {v1}, Lio/github/eta/imeswitch/ImeSwitchHook$1;-><init>()V
    aput-object v1, v3, v4
    invoke-static {v0, p0, v2, v3}, Lde/robv/android/xposed/XposedHelpers;->findAndHookMethod(Ljava/lang/String;Ljava/lang/ClassLoader;Ljava/lang/String;[Ljava/lang/Object;)Lde/robv/android/xposed/XC_MethodHook$Unhook;
    const-string v0, "common hook installed"
    invoke-static {v0}, Lio/github/eta/imeswitch/ImeSwitchHook;->log(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0
    return-void
    :catchall_0
    move-exception v0
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "common hook ERR: "
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/Throwable;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lio/github/eta/imeswitch/ImeSwitchHook;->log(Ljava/lang/String;)V
    return-void
.end method

.method public static installHooks(Ljava/lang/ClassLoader;)Z
    .registers 8
    .param p0, "cl"    # Ljava/lang/ClassLoader;

    # 微信输入法：QuickSwitchKeyboardUtil.g(j) -> 长按中英键时切换输入法
    :try_start_1
    const-string v0, "com.tencent.wetype.plugin.hld.utils.u0"
    const-string v2, "g"
    const/4 v3, 0x2
    new-array v3, v3, [Ljava/lang/Object;
    const/4 v4, 0x0
    const-string v5, "com.tencent.wetype.plugin.hld.keyboard.selfdraw.j"
    aput-object v5, v3, v4
    const/4 v4, 0x1
    new-instance v5, Lio/github/eta/imeswitch/ImeSwitchHook$8;
    invoke-direct {v5}, Lio/github/eta/imeswitch/ImeSwitchHook$8;-><init>()V
    aput-object v5, v3, v4
    invoke-static {v0, p0, v2, v3}, Lde/robv/android/xposed/XposedHelpers;->findAndHookMethod(Ljava/lang/String;Ljava/lang/ClassLoader;Ljava/lang/String;[Ljava/lang/Object;)Lde/robv/android/xposed/XC_MethodHook$Unhook;
    move-result-object v6
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1
    const/4 v0, 0x1
    return v0

    :catchall_1
    move-exception v0
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "wetype hook ERR: "
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/Throwable;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lio/github/eta/imeswitch/ImeSwitchHook;->log(Ljava/lang/String;)V
    const/4 v0, 0x0
    return v0
.end method

.method public static installHooksYoumo(Ljava/lang/ClassLoader;)Z
    .registers 10
    .param p0, "cl"    # Ljava/lang/ClassLoader;

    # KeyboardWindow 的 KeyActionListener.onKeyAction -> 长按动作 ShowInputMethodPickerAction 直接切输入法
    :try_start_1
    const-string v0, "org.fcitx.fcitx5.android.input.keyboard.KeyboardWindow$$ExternalSyntheticLambda8"
    const-string v2, "onKeyAction"
    const/4 v3, 0x3
    new-array v3, v3, [Ljava/lang/Object;
    const/4 v4, 0x0
    const-string v5, "org.fcitx.fcitx5.android.input.keyboard.KeyAction"
    aput-object v5, v3, v4
    const/4 v4, 0x1
    const-string v5, "org.fcitx.fcitx5.android.input.keyboard.KeyActionListener$Source"
    aput-object v5, v3, v4
    const/4 v4, 0x2
    new-instance v5, Lio/github/eta/imeswitch/ImeSwitchHook$11;
    invoke-direct {v5}, Lio/github/eta/imeswitch/ImeSwitchHook$11;-><init>()V
    aput-object v5, v3, v4
    invoke-static {v0, p0, v2, v3}, Lde/robv/android/xposed/XposedHelpers;->findAndHookMethod(Ljava/lang/String;Ljava/lang/ClassLoader;Ljava/lang/String;[Ljava/lang/Object;)Lde/robv/android/xposed/XC_MethodHook$Unhook;
    move-result-object v6
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1
    const-string v0, "youmo installHooks done"
    invoke-static {v0}, Lio/github/eta/imeswitch/ImeSwitchHook;->log(Ljava/lang/String;)V
    const/4 v0, 0x1
    return v0

    :catchall_1
    move-exception v0
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "youmo hook ERR: "
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/Throwable;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lio/github/eta/imeswitch/ImeSwitchHook;->log(Ljava/lang/String;)V
    const/4 v0, 0x0
    return v0
.end method

# virtual methods
.method public handleLoadPackage(Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;)V
    .registers 8
    .param p1, "lp"    # Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;

    sget-boolean v0, Lio/github/eta/imeswitch/ImeSwitchHook;->started:Z
    if-nez v0, :L0
    const/4 v0, 0x1
    sput-boolean v0, Lio/github/eta/imeswitch/ImeSwitchHook;->started:Z

    # mode: 0=wetype(com.tencent.wetype), 1=youmo(io.github.sraw.youmo)
    const/4 v2, 0x0
    iget-object v1, p1, Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;->packageName:Ljava/lang/String;
    const-string v0, "io.github.sraw.youmo"
    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :L_mode
    const/4 v2, 0x1
    :L_mode
    invoke-static {v1}, Lio/github/eta/imeswitch/ImeSwitchHook;->log(Ljava/lang/String;)V
    iget-object v1, p1, Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;->classLoader:Ljava/lang/ClassLoader;

    # 先同步挂框架钩子，保证在任何服务实例创建前就位
    invoke-static {v1}, Lio/github/eta/imeswitch/ImeSwitchHook;->installCommon(Ljava/lang/ClassLoader;)V

    new-instance v3, Lio/github/eta/imeswitch/ImeSwitchHook$3;
    invoke-direct {v3, v1, v2}, Lio/github/eta/imeswitch/ImeSwitchHook$3;-><init>(Ljava/lang/ClassLoader;I)V
    new-instance v4, Ljava/lang/Thread;
    invoke-direct {v4, v3}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v4}, Ljava/lang/Thread;->start()V
    :L0
    return-void
.end method
