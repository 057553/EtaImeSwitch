.class Lio/github/eta/imeswitch/ImeSwitchHook$8;
.super Lde/robv/android/xposed/XC_MethodHook;


# direct methods
.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V
    return-void
.end method


# virtual methods
.method protected beforeHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 12
    .param p1, "param"    # Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;

    :try_start_0
    # 方法名: 只有 g 才处理 (长按中英键时调用)
    iget-object v0, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->method:Ljava/lang/reflect/Member;
    invoke-interface {v0}, Ljava/lang/reflect/Member;->getName()Ljava/lang/String;
    move-result-object v0

    const-string v1, "g"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :L_ret

    # 防抖 800ms
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v2
    sget-wide v4, Lio/github/eta/imeswitch/ImeSwitchHook;->lastSwitch:J
    sub-long v4, v2, v4
    const-wide/16 v6, 0x320
    cmp-long v1, v4, v6
    if-ltz v1, :L_ret
    sput-wide v2, Lio/github/eta/imeswitch/ImeSwitchHook;->lastSwitch:J

    const-string v1, "EtaImeSwitch"
    const-string v2, "u0.g longpress -> switch IME"
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    # 清空菜单列表，避免弹出 WeType 的快速切换菜单
    invoke-static {}, Ljava/util/Collections;->emptyList()Ljava/util/List;
    move-result-object v1
    invoke-virtual {p1, v1}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->setResult(Ljava/lang/Object;)V

    # 切输入法
    invoke-static {}, Lio/github/eta/imeswitch/ImeSwitchHook;->switchIme()V

    :L_ret
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0
    return-void

    :catchall_0
    move-exception v0
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "u0.g ERR: "
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/Throwable;->toString()Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    const-string v2, "EtaImeSwitch"
    invoke-static {v2, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    return-void
.end method
