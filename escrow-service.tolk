const MY_WORKCHAIN = BASECHAIN;
const OP_LOCK = stringCrc32("lock");     // 7ad2b413
const OP_RELEASE = stringCrc32("release"); // 91be7ea0

var lockedAmount: int = 0;

fun lockFunds(amount: int) {
    lockedAmount += amount;
}

fun releaseFunds(amount: int) {
    assert(lockedAmount >= amount) throw 1007;
    lockedAmount -= amount;
}

fun routeInternal(`ctx::sender`: slice, `ctx::value`: int, `ctx::fwd_fee`: int, `ctx::body`: slice) {
    var (op: int, _) = `ctx::body`.loadOpAndQueryId();

    if (op == OP_LOCK) {
        lockFunds(20);
        return;
    }

    if (op == OP_RELEASE) {
        releaseFunds(10);
        return;
    }

    throw 0xffff;
}

fun main(`ctx::value`: int, inMsgFull: cell, `ctx::body`: slice) {
    var s = inMsgFull.beginParse();
    var flags = s.loadMsgFlags();
    if (isBounced(flags)) { return; }

    var (`ctx::sender`: slice, `ctx::fwd_fee`: int) = s.retrieveCtx(MY_WORKCHAIN);
    routeInternal(`ctx::sender`, `ctx::value`, `ctx::fwd_fee`, `ctx::body`);
}
