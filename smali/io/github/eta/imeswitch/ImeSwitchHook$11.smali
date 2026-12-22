.class public Lio/github/eta/imeswitch/ImeSwitchHook$11;
.super Lde/robv/android/xposed/XC_MethodHook;


# direct methods
.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V
    return-void
.end method


# virtual methods
.method protected beforeHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 10
    .param p1, "param"

    :try_start_0
    iget-object v0, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->args:[Ljava/lang/Object;
    const/4 v1, 0x0
    aget-object v0, v0, v1
    if-eqz v0, :L_ret

    # 动作类名里带 ShowInputMethodPickerAction 才处理
    # （用字符串判断，模块类加载器解析不到幽默输入法的类，instance-of 会抛 NoClassDefFoundError）
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v1
    invoke-virtual {v1}, Ljava/lang/Class;->getName()Ljava/lang/String;
    move-result-object v1

    const-string v2, "ShowInputMethodPickerAction"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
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

    const-string v1, "youmo ime-picker longpress -> switch IME"
    invoke-static {v1}, Lio/github/eta/imeswitch/ImeSwitchHook;->log(Ljava/lang/String;)V

    # 吞掉这个动作（不弹幽默自己的选择器），直接切到下一个输入法
    const/4 v1, 0x0
    invoke-virtual {p1, v1}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->setResult(Ljava/lang/Object;)V

    invoke-static {}, Lio/github/eta/imeswitch/ImeSwitchHook;->switchIme()V

    :L_ret
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0
    return-void

    :catchall_0
    move-exception v0
    return-void
.end method
