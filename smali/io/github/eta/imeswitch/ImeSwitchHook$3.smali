.class Lio/github/eta/imeswitch/ImeSwitchHook$3;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;


# instance fields
.field private final cl:Ljava/lang/ClassLoader;

.field private final mode:I


# direct methods
.method public constructor <init>(Ljava/lang/ClassLoader;I)V
    .registers 3
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lio/github/eta/imeswitch/ImeSwitchHook$3;->cl:Ljava/lang/ClassLoader;
    iput p2, p0, Lio/github/eta/imeswitch/ImeSwitchHook$3;->mode:I
    return-void
.end method


# virtual methods
.method public run()V
    .registers 6

    const/4 v0, 0x0
    :L_loop
    const/16 v1, 0x3c
    if-ge v0, v1, :L_done

    :try_start_0
    iget-object v2, p0, Lio/github/eta/imeswitch/ImeSwitchHook$3;->cl:Ljava/lang/ClassLoader;
    iget v3, p0, Lio/github/eta/imeswitch/ImeSwitchHook$3;->mode:I
    if-eqz v3, :L_wetype

    # mode=1: youmo
    invoke-static {v2}, Lio/github/eta/imeswitch/ImeSwitchHook;->installHooksYoumo(Ljava/lang/ClassLoader;)Z
    move-result v2
    goto :L_after

    :L_wetype
    invoke-static {v2}, Lio/github/eta/imeswitch/ImeSwitchHook;->installHooks(Ljava/lang/ClassLoader;)Z
    move-result v2

    :L_after
    if-nez v2, :L_done
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0
    goto :L_sleep
    :catchall_0
    move-exception v2
    :L_sleep
    const-wide/16 v2, 0x1f4
    :try_start_1
    invoke-static {v2, v3}, Ljava/lang/Thread;->sleep(J)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1
    :catchall_1
    add-int/lit8 v0, v0, 0x1
    goto :L_loop

    :L_done
    return-void
.end method
